/* What job control needs of a POSIX host that sysl.process and sysl.tty do not offer: a wait that
 * reports a stopped or continued child, and a terminal's whole mode saved and put back. Each
 * answers zero or more for success and an errno negated for a failure. See FINDINGS.md. */

#include <errno.h>
#include <string.h>
#include <sys/wait.h>
#include <termios.h>
#include <unistd.h>

/* How a waited-for child changed, as `how` reports it. */
enum { vsh_exited = 0, vsh_signalled = 1, vsh_stopped = 2, vsh_continued = 3 };

/* Waits for a change in `pid` (a process, or the group `-pid` when negative). `block` 0 answers 0
 * at once when nothing has changed; `untraced` 1 also reports stops and continues. Answers the pid
 * that changed, with how and the code or signal in `how` and `value`. */
int vsh_wait(int pid, int block, int untraced, int *how, int *value) {
    int options = (block ? 0 : WNOHANG) | (untraced ? WUNTRACED | WCONTINUED : 0);
    int status = 0;
    pid_t got;

    do got = waitpid((pid_t) pid, &status, options); while (got < 0 && errno == EINTR);

    if (got < 0) return -errno;
    if (got == 0) return 0;

    if (WIFSTOPPED(status)) {
        *how = vsh_stopped;
        *value = WSTOPSIG(status);
    } else if (WIFCONTINUED(status)) {
        *how = vsh_continued;
        *value = 0;
    } else if (WIFSIGNALED(status)) {
        *how = vsh_signalled;
        *value = WTERMSIG(status);
    } else {
        *how = vsh_exited;
        *value = WEXITSTATUS(status);
    }
    return (int) got;
}

/* The whole mode of the terminal on standard input copied into `into`, which holds `capacity`
 * bytes; `-ERANGE` where the platform's mode does not fit. */
int vsh_terminal_save(unsigned char *into, size_t capacity) {
    struct termios modes;

    if (sizeof modes > capacity) return -ERANGE;
    if (tcgetattr(STDIN_FILENO, &modes) != 0) return -errno;

    memcpy(into, &modes, sizeof modes);
    return 0;
}

/* The terminal on standard input put back into a mode `vsh_terminal_save` copied out, at once:
 * waiting for output to drain would stall the shell behind a slow reader of the terminal. */
int vsh_terminal_restore(const unsigned char *from) {
    struct termios modes;

    memcpy(&modes, from, sizeof modes);
    return tcsetattr(STDIN_FILENO, TCSANOW, &modes) != 0 ? -errno : 0;
}
