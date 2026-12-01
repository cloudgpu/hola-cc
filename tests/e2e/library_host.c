#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

void hl_lib_init(void);
int hl_lib_try(void (*fn)(void *), void *userdata);
const char *hl_lib_last_error(void);
void hl_lib_set_log_fd(int fd);
void hl_lib_set_root(const char *path);
const char *hl_fn_run_job(const char *job);
int64_t hl_fn_add(int64_t a, int64_t b);

typedef struct { const char *job; const char *result; } call_t;

static void call_run_job(void *ud) {
    call_t *c = ud;
    c->result = hl_fn_run_job(c->job);
}

int main(int argc, char **argv) {
    if (argc < 3) return 2;
    hl_lib_init();
    hl_lib_set_root(argv[1]);
    int fds[2];
    if (pipe(fds) != 0) return 2;
    hl_lib_set_log_fd(fds[1]);
    printf("add %lld\n", (long long)hl_fn_add(40, 2));
    call_t c = { "save a note", NULL };
    int rc = hl_lib_try(call_run_job, &c);
    printf("%s %s\n", rc == 0 ? "result" : "error", rc == 0 ? c.result : hl_lib_last_error());
    hl_lib_set_log_fd(-1);
    close(fds[1]);
    char buf[4096];
    ssize_t n = read(fds[0], buf, sizeof(buf) - 1);
    buf[n > 0 ? n : 0] = '\0';
    printf("log %s\n", strstr(buf, "[Worker] running") ? "yes" : "no");
    if (strcmp(argv[2], "fail") == 0) {
        call_t again = { "save it again", NULL };
        rc = hl_lib_try(call_run_job, &again);
        printf("%s %s\n", rc == 0 ? "result" : "error", rc == 0 ? again.result : hl_lib_last_error());
    }
    printf("host still running\n");
    return 0;
}
