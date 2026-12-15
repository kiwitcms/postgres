# Copyright (c) 2026 Alexander Todorov <atodorov@otb.bg>
#
# Licensed under GNU Affero General Public License v3 or later (AGPLv3+)
# https://www.gnu.org/licenses/agpl-3.0.html

PG_VERSIONS ?= 17 18 19

.PHONY: build-pkg
build-pkg:
	rm -rf dist/
	for version in $(PG_VERSIONS); do \
		docker build --output type=local,dest=dist/$$version --target pkg-dist $$version; \
	done

.PHONY: upload-pkg
upload-pkg: build-pkg
	@test -n "$$GEMFURY_PUSH_TOKEN" || { echo "GEMFURY_PUSH_TOKEN is not set"; exit 2; }
	@for rpm in $$(find dist -type f \( \
		-name 'postgresql[0-9][0-9]-[0-9]*.rpm' -o \
		-name 'postgresql[0-9][0-9]-libs-[0-9]*.rpm' \)); do \
		echo "Uploading $$rpm"; \
		curl -fsS -F package=@"$$rpm" "https://$$GEMFURY_PUSH_TOKEN@push.fury.io/kiwitcms/"; \
		echo; \
	done
