SHELL := /bin/bash

.PHONY: fixtures frames lab docs verify clean

fixtures:
	./scripts/download-fixtures.sh

frames: fixtures
	./scripts/inspect-frames.sh all

lab: fixtures
	./scripts/run-all.sh

docs:
	./scripts/build-docs.sh

verify: fixtures
	./scripts/verify-install.sh

clean:
	rm -rf build deliverables/*.pdf
