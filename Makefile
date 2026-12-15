# Copyright (c) 2026 Alexander Todorov <atodorov@otb.bg>
#
# Licensed under GNU Affero General Public License v3 or later (AGPLv3+)
# https://www.gnu.org/licenses/agpl-3.0.html

PG_VERSION ?=

.PHONY: build-pkg
build-pkg:
	@test -n "$(PG_VERSION)" || { echo "PG_VERSION is not set"; exit 2; }
	rm -rf dist/$(PG_VERSION)
	docker build --output type=local,dest=dist/$(PG_VERSION) --target pkg-dist $(PG_VERSION)

.PHONY: upload-pkg
upload-pkg: build-pkg
	@test -n "$$GEMFURY_PUSH_TOKEN" || { echo "GEMFURY_PUSH_TOKEN is not set"; exit 2; }
	@for rpm in $$(find dist/$(PG_VERSION) -type f \( \
		-name 'postgresql[0-9][0-9]-[0-9]*.rpm' -o \
		-name 'postgresql[0-9][0-9]-libs-[0-9]*.rpm' \)); do \
		echo "Uploading $$rpm"; \
		curl -fsS -F package=@"$$rpm" "https://$$GEMFURY_PUSH_TOKEN@push.fury.io/kiwitcms/"; \
		echo; \
	done
