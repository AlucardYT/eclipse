PREFIX ?= $(HOME)/.local
PROTO = input-method-unstable-v2 virtual-keyboard-unstable-v1
GEN = $(foreach p,$(PROTO),build/$(p)-client-protocol.h build/$(p)-protocol.c)
CFLAGS ?= -O2 -Wall -Wextra
LIBS = $(shell pkg-config --cflags --libs wayland-client xkbcommon)

build/eclipse-osk: eclipse-osk.c $(GEN)
	$(CC) $(CFLAGS) -Ibuild -o $@ eclipse-osk.c $(filter %.c,$(GEN)) $(LIBS)

build/%-client-protocol.h: protocol/%.xml
	@mkdir -p build
	wayland-scanner client-header $< $@

build/%-protocol.c: protocol/%.xml
	@mkdir -p build
	wayland-scanner private-code $< $@

install: build/eclipse-osk
	install -Dm755 build/eclipse-osk $(DESTDIR)$(PREFIX)/bin/eclipse-osk

clean:
	rm -rf build

.PHONY: install clean
