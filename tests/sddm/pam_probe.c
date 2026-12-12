#include <security/pam_appl.h>
#include <pwd.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static int conversation(int count, const struct pam_message **messages,
                        struct pam_response **responses, void *data) {
    (void)data;
    struct pam_response *reply = calloc((size_t)count, sizeof(*reply));
    if (!reply) return PAM_BUF_ERR;
    for (int i = 0; i < count; ++i) {
        if (messages[i]->msg_style == PAM_PROMPT_ECHO_OFF ||
            messages[i]->msg_style == PAM_PROMPT_ECHO_ON)
            reply[i].resp = strdup("fixture-only");
    }
    *responses = reply;
    return PAM_SUCCESS;
}
int main(int argc, char **argv) {
    if (argc != 3) return 2;
    struct passwd *user = getpwuid(getuid());
    if (!user || getuid() == 0) return 2;
    struct pam_conv conv = { conversation, NULL };
    pam_handle_t *handle = NULL;
    int result = pam_start_confdir(argv[2], user->pw_name, &conv, argv[1], &handle);
    if (result == PAM_SUCCESS) result = pam_authenticate(handle, 0);
    printf("PAM result: %d\n", result);
    if (handle) pam_end(handle, result);
    return result == PAM_SUCCESS ? 0 : 1;
}
