HOLACC ?= holacc
PREFIX ?= $(HOME)/.local
DESTDIR ?=

.PHONY: all check agents install uninstall clean

all: hola-cc-coder

hola-cc-coder: hola-cc-coder.hl agents.hl skills/ui-design/SKILL.md
	$(HOLACC) build hola-cc-coder.hl -o $@

check:
	$(HOLACC) check hola-cc-coder.hl

agents:
	$(HOLACC) agents hola-cc-coder.hl

install: hola-cc-coder
	install -d $(DESTDIR)$(PREFIX)/bin $(DESTDIR)$(PREFIX)/share/hola-cc-coder
	install -m 755 hola-cc-coder $(DESTDIR)$(PREFIX)/bin/hola-cc-coder
	install -m 644 acl.json $(DESTDIR)$(PREFIX)/share/hola-cc-coder/acl.json
	install -m 644 LICENSE $(DESTDIR)$(PREFIX)/share/hola-cc-coder/LICENSE

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/hola-cc-coder
	rm -rf $(DESTDIR)$(PREFIX)/share/hola-cc-coder

clean:
	rm -f hola-cc-coder
