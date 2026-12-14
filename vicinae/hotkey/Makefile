CC ?= gcc
PKG_CONFIG ?= pkg-config
VICINAE_BIN ?= $(shell command -v vicinae 2>/dev/null || echo /usr/bin/vicinae)

CFLAGS ?= -O2 -Wall -Wextra
CFLAGS += $(shell $(PKG_CONFIG) --cflags libsystemd) -DVICINAE_FALLBACK_BIN=\"$(VICINAE_BIN)\"
LDFLAGS += $(shell $(PKG_CONFIG) --libs libsystemd)

all: vicinae-hotkey

vicinae-hotkey: vicinae-hotkey.c
	$(CC) $(CFLAGS) -o $@ $< $(LDFLAGS)

install: vicinae-hotkey
	install -Dm755 vicinae-hotkey $(DESTDIR)$(HOME)/.local/bin/vicinae-hotkey

clean:
	rm -f vicinae-hotkey

.PHONY: all install clean
