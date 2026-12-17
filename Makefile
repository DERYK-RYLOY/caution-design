.PHONY: help lint test check install uninstall doctor clean
SHELL := $(shell command -v bash)

help:
	@printf 'make lint test check install uninstall doctor clean\n'

lint:
	bash tools/lint.sh

test:
	STARSHIP="$${STARSHIP:-starship}" REQUIRE_STARSHIP="$${REQUIRE_STARSHIP:-0}" bash tests/run.sh

check: lint test

install:
	bash install.sh

uninstall:
	bash uninstall.sh

doctor:
	bin/caution doctor

clean:
	rm -rf active cache
