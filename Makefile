.PHONY: test lint

test:
	bash tests/test_tarx.sh

lint:
	bash -n bin/tarx
	bash -n lib/tarx_common.sh
	bash -n tests/test_tarx.sh
	shellcheck -S error bin/tarx lib/tarx_common.sh tests/test_tarx.sh
