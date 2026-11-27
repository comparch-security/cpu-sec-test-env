/*
 * lpprobe.c - the LP-readiness probe payload (lane riscv64-cfi-zicfilp only).
 *
 * Measures whether the pinned guest kernel's forward-edge (landing-pad, LP)
 * user-CFI prctl works on a platform that advertises ZICFILP ONLY.  The
 * bench successor's LP-enabled corpus class is gated on this fact.
 *
 * Interface source of truth: the pinned kernel tree's
 * include/uapi/linux/prctl.h (PR_GET_CFI=80, PR_SET_CFI=81,
 * PR_CFI_BRANCH_LANDING_PADS=0, plus the PR_CFI_ENABLE/DISABLE/LOCK bits) and
 * its implementation in kernel/sys.c and arch/riscv/kernel/usercfi.c.  The
 * GCC 16 sysroot's linux/prctl.h predates these symbols, so the #ifndef
 * fallbacks below restate them verbatim.
 *
 * Execution shape (revised after the 2026-11-27 D0 boot): arming LP in an
 * UNINSTRUMENTED process makes that process die at its next indirect call
 * (FCFI SIGSEGV) - stdio's own vtable dispatch is such a call, so a single
 * process that arms and then printf()s loses its whole buffered rc chain.
 * Therefore the probe is fork-isolated and its armed path is stdio-free:
 *
 *   - The parent is READ-ONLY: it does GET(pre) only and never arms.  A
 *     failing GET(pre) means the platform does not expose LP at all (Zicfilp
 *     not advertised) -> verdict NO-GO(ADVERT), exit 0.  The parent's own
 *     output is unbuffered stdio (setvbuf _IONBF first thing).
 *   - The parent forks.  The CHILD runs the armed chain - SET(ENABLE|LOCK),
 *     the canary SET(DISABLE), GET(post) - printing exclusively through raw
 *     write(2) (no stdio: its indirect calls die under freshly-armed LP), and
 *     mirroring each step as a fixed-size record down a pipe so the parent
 *     keeps the fact even if the child dies mid-chain.  The child then exits
 *     via raw syscall(SYS_exit_group, 0) - no libc exit machinery, whose
 *     atexit/flush path also indirect-calls under armed LP.
 *   - The parent waitpids and verdicts from the child's outcome.  A SIGSEGV
 *     death is the arming proof: CPERR (kernel code 0xa) is unreachable in an
 *     unarmed process, and the armed child dies at its own first indirect call
 *     before its SET record can reach the pipe - a missing record therefore
 *     does NOT weaken the verdict:
 *       child died on SIGSEGV, no record or SET rc=0           -> GO(FCFI)
 *         (the kernel accepted and armed LP; the uninstrumented child died on
 *          its own first indirect call - expected for this build, and the
 *          enforcement proof; the successor's lpad-instrumented class arms
 *          without dying)
 *       child SET rc=0 and the child survived to the raw exit  -> GO(CLEAN)
 *       child SET rc!=0 and the child survived to the raw exit -> NO-GO(SET-FAIL)
 *       child SET rc!=0 and the child died on SIGSEGV          -> NO-GO(STATE)
 *         (an unarmed child that segfaults is a real platform/probe fault,
 *          never a GO)
 *       anything else                                          -> NO-GO(STATE)
 *
 * Both GETs print the rc and, for failures, the errno, and for successes the
 * dereferenced status, so a reader can tell EINVAL-before-any-SET (Zicfilp not
 * advertised) from EINVAL-on-the-canary (lock-by-state, expected): rc alone
 * cannot, since both failures print rc=-1.  Every SET prints its rc and, on
 * failure, its errno.  The process always exits 0 - the printed chain and the
 * verdict line are the fact, never the exit status.
 *
 * Build contract: the deploy compiles this with the GCC 16 pin and NO CFI
 * flags (-O2 -static), so the binary measures the platform, not an
 * instrumentation choice.
 */
#include <errno.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include <sys/prctl.h>
#include <sys/syscall.h>
#include <sys/wait.h>
#include <unistd.h>

/* Restated from the pinned kernel's include/uapi/linux/prctl.h (absent from
 * the GCC 16 sysroot's older linux/prctl.h). */
#ifndef PR_GET_CFI
#define PR_GET_CFI 80
#endif
#ifndef PR_SET_CFI
#define PR_SET_CFI 81
#endif
#ifndef PR_CFI_BRANCH_LANDING_PADS
#define PR_CFI_BRANCH_LANDING_PADS 0
#endif
#ifndef PR_CFI_ENABLE
#define PR_CFI_ENABLE 1UL
#endif
#ifndef PR_CFI_DISABLE
#define PR_CFI_DISABLE (1UL << 1)
#endif
#ifndef PR_CFI_LOCK
#define PR_CFI_LOCK (1UL << 2)
#endif

/* The child mirrors each armed-chain step down the pipe as one of these, so
 * the parent keeps the rc/errno/status even if the child dies mid-chain. */
enum { ST_SET = 0, ST_CANARY = 1, ST_GETPOST = 2 };

struct rec {
	int stage;
	long rc;
	int err;
	unsigned long status;
};

/* ---- raw, stdio-free output helpers (safe in the armed child) ------------ */

static size_t xstrlen(const char *s)
{
	size_t n = 0;
	while (s[n] != '\0')
		n++;
	return n;
}

static void wr(int fd, const void *p, size_t n)
{
	ssize_t r = write(fd, p, n);
	(void)r;
}

static void wstr(int fd, const char *s)
{
	if (s != NULL && *s != '\0')
		wr(fd, s, xstrlen(s));
}

static void wnum(int fd, long v)
{
	char buf[24];
	char tmp[24];
	size_t n = 0;
	size_t i;
	unsigned long u;

	if (v < 0) {
		char m = '-';
		wr(fd, &m, 1);
		u = (unsigned long)(-(v + 1)) + 1UL;
	} else {
		u = (unsigned long)v;
	}
	if (u == 0) {
		char z = '0';
		wr(fd, &z, 1);
		return;
	}
	while (u != 0) {
		tmp[n++] = (char)('0' + (u % 10));
		u /= 10;
	}
	for (i = 0; i < n; i++)
		buf[i] = tmp[n - 1 - i];
	wr(fd, buf, n);
}

static void whex(int fd, unsigned long v)
{
	static const char hexd[] = "0123456789abcdef";
	char buf[16];
	size_t n = 0;
	size_t i;
	char tmp[16];

	if (v == 0) {
		char z = '0';
		wr(fd, &z, 1);
		return;
	}
	while (v != 0) {
		tmp[n++] = hexd[v & 0xfUL];
		v >>= 4;
	}
	for (i = 0; i < n; i++)
		buf[i] = tmp[n - 1 - i];
	wr(fd, buf, n);
}

/* ---- parent-side (unarmed) printing -------------------------------------- */

static void print_get(const char *label, long rc, int err, unsigned long status)
{
	if (rc == 0)
		printf("%s: rc=0 status=0x%lx (enable=%s lock=%s)\n", label, status,
		       (status & PR_CFI_ENABLE) ? "yes" : "no",
		       (status & PR_CFI_LOCK) ? "yes" : "no");
	else
		printf("%s: rc=%ld errno=%d (%s)\n", label, rc, err,
		       strerror(err));
}

/* ---- child-side (armed) chain: raw write(2) + pipe records only ---------- */

static void rec_emit(int pfd, struct rec *r)
{
	/* Binary record first (most robust), then the human-readable mirror. */
	wr(pfd, r, sizeof(*r));
}

static void child_set_line(int pfd, int is_canary, long rc, int err)
{
	struct rec r;

	if (is_canary) {
		wstr(1, "SET(canary DISABLE): rc=");
	} else {
		wstr(1, "SET(ENABLE|LOCK): rc=");
	}
	wnum(1, rc);
	if (rc != 0) {
		wstr(1, " errno=");
		wnum(1, err);
	}
	wstr(1, "\n");

	r.stage = is_canary ? ST_CANARY : ST_SET;
	r.rc = rc;
	r.err = err;
	r.status = 0;
	rec_emit(pfd, &r);
}

static void child_getpost_line(int pfd, long rc, int err, unsigned long status)
{
	struct rec r;

	wstr(1, "GET(post): rc=");
	wnum(1, rc);
	if (rc == 0) {
		wstr(1, " status=0x");
		whex(1, status);
		wstr(1, "\n");
	} else {
		wstr(1, " errno=");
		wnum(1, err);
		wstr(1, "\n");
	}

	r.stage = ST_GETPOST;
	r.rc = rc;
	r.err = err;
	r.status = status;
	rec_emit(pfd, &r);
}

/* Runs in the armed child; never returns.  stdio-free: no printf/strerror. */
static void run_armed_chain(int pfd)
{
	unsigned long status = 0;
	long rc;

	errno = 0;
	rc = prctl(PR_SET_CFI, PR_CFI_BRANCH_LANDING_PADS,
		   (unsigned long)(PR_CFI_ENABLE | PR_CFI_LOCK), 0UL, 0UL);
	child_set_line(pfd, 0, rc, errno);

	errno = 0;
	rc = prctl(PR_SET_CFI, PR_CFI_BRANCH_LANDING_PADS,
		   (unsigned long)PR_CFI_DISABLE, 0UL, 0UL);
	child_set_line(pfd, 1, rc, errno);

	errno = 0;
	rc = prctl(PR_GET_CFI, PR_CFI_BRANCH_LANDING_PADS, &status, 0UL, 0UL);
	child_getpost_line(pfd, rc, errno, status);

	/* Raw exit: libc's exit path (atexit / unbuffer flush) indirect-calls
	 * under armed LP. */
	syscall(SYS_exit_group, 0);
	for (;;)
		; /* not reached */
}

int main(void)
{
	unsigned long status = 0;
	long rc;
	int pre_ok;
	int fds[2];
	pid_t pid;
	int wstatus;
	union {
		struct rec r[8];
		char b[sizeof(struct rec) * 8];
	} ub;
	size_t total = 0;
	ssize_t k;
	int nrec;
	int i;
	int set_seen = 0;
	long set_rc = 0;
	int set_err = 0;

	/* The parent prints through unbuffered stdio from the very first line,
	 * so a mid-chain death never loses the chain prefix. */
	setvbuf(stdout, NULL, _IONBF, 0);

	printf("lpprobe: PR_GET_CFI=%d PR_SET_CFI=%d PR_CFI_BRANCH_LANDING_PADS=%d\n",
	       PR_GET_CFI, PR_SET_CFI, PR_CFI_BRANCH_LANDING_PADS);

	/* Parent READ-ONLY preflight: GET(pre) only, never arms. */
	errno = 0;
	rc = prctl(PR_GET_CFI, PR_CFI_BRANCH_LANDING_PADS, &status, 0UL, 0UL);
	pre_ok = (rc == 0);
	print_get("GET(pre)", rc, errno, status);

	if (!pre_ok) {
		printf("lpprobe-verdict: NO-GO(ADVERT) - the pre-SET GET failed: the kernel does not expose LP on this platform (Zicfilp not advertised)\n");
		return 0;
	}

	if (pipe(fds) != 0) {
		printf("lpprobe-verdict: NO-GO(STATE) - pipe failed errno=%d (%s)\n",
		       errno, strerror(errno));
		return 0;
	}

	pid = fork();
	if (pid < 0) {
		printf("lpprobe-verdict: NO-GO(STATE) - fork failed errno=%d (%s)\n",
		       errno, strerror(errno));
		return 0;
	}
	if (pid == 0) {
		/* Child: the armed chain, stdio-free, raw exit. */
		close(fds[0]);
		run_armed_chain(fds[1]);
		syscall(SYS_exit_group, 0);
		for (;;)
			;
	}

	/* Parent: collect the child's records, then reap it. */
	close(fds[1]);
	while (total < sizeof(ub.b) &&
	       (k = read(fds[0], ub.b + total, sizeof(ub.b) - total)) > 0)
		total += (size_t)k;
	close(fds[0]);

	if (waitpid(pid, &wstatus, 0) < 0) {
		printf("lpprobe-verdict: NO-GO(STATE) - waitpid failed errno=%d (%s)\n",
		       errno, strerror(errno));
		return 0;
	}

	/* Authoritative chain from the pipe: printed even if the child died
	 * before its own mirror line reached stdout. */
	nrec = (int)(total / sizeof(struct rec));
	for (i = 0; i < nrec; i++) {
		struct rec *r = &ub.r[i];
		switch (r->stage) {
		case ST_SET:
			set_seen = 1;
			set_rc = r->rc;
			set_err = r->err;
			if (r->rc == 0)
				printf("child-record: SET(ENABLE|LOCK): rc=0\n");
			else
				printf("child-record: SET(ENABLE|LOCK): rc=%ld errno=%d (%s)\n",
				       r->rc, r->err, strerror(r->err));
			break;
		case ST_CANARY:
			if (r->rc == 0)
				printf("child-record: SET(canary DISABLE): rc=0 (unexpected - the lock did not hold)\n");
			else
				printf("child-record: SET(canary DISABLE): rc=%ld errno=%d (%s) (expected EINVAL refused-by-state)\n",
				       r->rc, r->err, strerror(r->err));
			break;
		case ST_GETPOST:
			print_get("child-record: GET(post)", r->rc, r->err,
				  r->status);
			break;
		default:
			printf("child-record: unknown stage=%d\n", r->stage);
			break;
		}
	}

	if (WIFEXITED(wstatus))
		printf("child-outcome: exited status=%d\n", WEXITSTATUS(wstatus));
	else if (WIFSIGNALED(wstatus))
		printf("child-outcome: killed by signal %d\n", WTERMSIG(wstatus));
	else
		printf("child-outcome: unexpected wait status=0x%x\n", wstatus);

	/* Verdict.  A SIGSEGV death of the child is the arming proof: the armed
	 * (uninstrumented) child dies at its own first indirect call, and that
	 * death can come before its SET record reaches the pipe, so a missing
	 * record never weakens the SIGSEGV verdict.  The one exception is a
	 * SIGSEGV WITH a record carrying a failed SET: that child was never
	 * armed, so its fault is a real platform/probe fault, recorded as
	 * NO-GO(STATE), never a GO.  The child always exits 0 on the SET-fail
	 * path, so its exit status alone cannot carry SET success. */
	if (WIFSIGNALED(wstatus) && WTERMSIG(wstatus) == SIGSEGV) {
		if (set_seen && set_rc != 0)
			printf("lpprobe-verdict: NO-GO(STATE) - the child died on SIGSEGV after SET(ENABLE|LOCK) failed rc=%ld errno=%d (%s): it was never armed, so this is a real fault, not the enforcement proof\n",
			       set_rc, set_err, strerror(set_err));
		else
			printf("lpprobe-verdict: GO(FCFI) - the child died on SIGSEGV having armed LP (SET rc=0, or no SET record reached the pipe): CPERR is unreachable in an unarmed process, so the kernel accepted and armed LP; the uninstrumented child died on its own first indirect call - the enforcement proof, expected for this build\n");
	} else if (set_seen && set_rc != 0) {
		printf("lpprobe-verdict: NO-GO(SET-FAIL) - SET(ENABLE|LOCK) failed rc=%ld errno=%d (%s)\n",
		       set_rc, set_err, strerror(set_err));
	} else if (set_seen && set_rc == 0 && WIFEXITED(wstatus) &&
		   WEXITSTATUS(wstatus) == 0) {
		printf("lpprobe-verdict: GO(CLEAN) - SET(ENABLE|LOCK) succeeded and the armed child survived to the raw exit\n");
	} else {
		printf("lpprobe-verdict: NO-GO(STATE) - unexpected shape (set_seen=%d set_rc=%ld exited=%d signaled=%d)\n",
		       set_seen, set_rc, WIFEXITED(wstatus),
		       WIFSIGNALED(wstatus));
	}

	return 0;
}
