#define _GNU_SOURCE
#include <systemd/sd-bus.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

#ifndef VICINAE_FALLBACK_BIN
#define VICINAE_FALLBACK_BIN "/usr/bin/vicinae"
#endif

static const char *COMP_ID = "vicinae-hotkey";
static const char *ACTION_ID = "toggle";
static const char *COMP_FRIENDLY = "Vicinae Spotlight";
static const char *ACTION_FRIENDLY = "Toggle Spotlight";
static const int META_SPACE = 268435488; /* Qt::META | Qt::Key_Space */

static void spawn_vicinae_toggle(void) {
    pid_t pid = fork();
    if (pid == 0) {
        pid_t pid2 = fork();
        if (pid2 == 0) {
            execlp("vicinae", "vicinae", "toggle", (char *)NULL);
            execl(VICINAE_FALLBACK_BIN, "vicinae", "toggle", (char *)NULL);
            _exit(127);
        }
        _exit(0);
    } else if (pid > 0) {
        waitpid(pid, NULL, 0);
    }
}

static int on_shortcut_pressed(sd_bus_message *m, void *userdata, sd_bus_error *ret_error) {
    (void)userdata;
    (void)ret_error;
    const char *comp = NULL;
    const char *act = NULL;
    int64_t ts = 0;
    if (sd_bus_message_read(m, "ssx", &comp, &act, &ts) >= 0) {
        if (comp && act && strcmp(comp, COMP_ID) == 0 && strcmp(act, ACTION_ID) == 0) {
            spawn_vicinae_toggle();
        }
    }
    return 0;
}

int main(void) {
    sd_bus *bus = NULL;
    sd_bus_error err = SD_BUS_ERROR_NULL;
    sd_bus_message *reply = NULL;
    int r;

    signal(SIGCHLD, SIG_IGN);

    r = sd_bus_open_user(&bus);
    if (r < 0) {
        fprintf(stderr, "Failed to open user bus: %s\n", strerror(-r));
        return 1;
    }

    r = sd_bus_call_method(
        bus, "org.kde.kglobalaccel", "/kglobalaccel", "org.kde.KGlobalAccel", "doRegister",
        &err, &reply, "as", 4, COMP_ID, ACTION_ID, COMP_FRIENDLY, ACTION_FRIENDLY);
    if (r < 0) {
        fprintf(stderr, "doRegister failed: %s\n", err.message ? err.message : strerror(-r));
        sd_bus_error_free(&err);
        return 1;
    }
    sd_bus_message_unref(reply);
    reply = NULL;

    /* setShortcutKeys(actionId, [[Meta+Space, 0, 0, 0]], SetPresent=2) */
    sd_bus_message *msg = NULL;
    r = sd_bus_message_new_method_call(
        bus, &msg, "org.kde.kglobalaccel", "/kglobalaccel", "org.kde.KGlobalAccel", "setShortcutKeys");
    if (r < 0) return 1;

    sd_bus_message_open_container(msg, 'a', "s");
    sd_bus_message_append(msg, "s", COMP_ID);
    sd_bus_message_append(msg, "s", ACTION_ID);
    sd_bus_message_append(msg, "s", COMP_FRIENDLY);
    sd_bus_message_append(msg, "s", ACTION_FRIENDLY);
    sd_bus_message_close_container(msg);

    sd_bus_message_open_container(msg, 'a', "(ai)");
    sd_bus_message_open_container(msg, 'r', "ai");
    sd_bus_message_open_container(msg, 'a', "i");
    sd_bus_message_append(msg, "i", META_SPACE);
    sd_bus_message_append(msg, "i", 0);
    sd_bus_message_append(msg, "i", 0);
    sd_bus_message_append(msg, "i", 0);
    sd_bus_message_close_container(msg);
    sd_bus_message_close_container(msg);
    sd_bus_message_close_container(msg);

    sd_bus_message_append(msg, "u", (uint32_t)2); /* SetPresent = 2 */

    r = sd_bus_call(bus, msg, 0, &err, &reply);
    sd_bus_message_unref(msg);
    if (r < 0) {
        fprintf(stderr, "setShortcutKeys failed: %s\n", err.message ? err.message : strerror(-r));
        sd_bus_error_free(&err);
        return 1;
    }
    sd_bus_message_unref(reply);

    r = sd_bus_add_match(
        bus, NULL,
        "type='signal',sender='org.kde.kglobalaccel',interface='org.kde.kglobalaccel.Component',member='globalShortcutPressed'",
        on_shortcut_pressed, NULL);
    if (r < 0) {
        fprintf(stderr, "sd_bus_add_match failed: %s\n", strerror(-r));
        return 1;
    }

    for (;;) {
        r = sd_bus_process(bus, NULL);
        if (r < 0) break;
        if (r > 0) continue;
        r = sd_bus_wait(bus, (uint64_t)-1);
        if (r < 0) break;
    }

    sd_bus_unref(bus);
    return 0;
}
