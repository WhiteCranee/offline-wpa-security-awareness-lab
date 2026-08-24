SHELL := /bin/bash

.PHONY: fixtures lab docs verify clean

fixtures:
	./scripts/download-fixtures.sh

lab: fixtures
	./scripts/run-all.sh

docs:
	./scripts/build-docs.sh

verify: fixtures
	./scripts/verify-install.sh

clean:
	rm -rf build deliverables/*.pdf
