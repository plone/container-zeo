### Defensive settings for make:
#     https://tech.davis-hansson.com/p/make/
SHELL:=bash
.ONESHELL:
.SHELLFLAGS:=-xeu -o pipefail -O inherit_errexit -c
.SILENT:
.DELETE_ON_ERROR:
MAKEFLAGS+=--warn-undefined-variables
MAKEFLAGS+=--no-builtin-rules

# Build for the local machine's platform by default.
ARCH:=$(shell uname -m)
ifeq ($(ARCH),x86_64)
PLATFORM?=linux/amd64
else
PLATFORM?=linux/arm64
endif

.PHONY: all
all: build

.PHONY: help
help: ## This help message
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

.PHONY: print
print: ## Show the build matrix and tags
	docker buildx bake --print default

.PHONY: build
build: ## Build all images for the local platform
	docker buildx bake default --load --set '*.platform=$(PLATFORM)'

.PHONY: test
test: build ## Build and smoke test all images
	for image in $$(docker buildx bake --print default 2>/dev/null | jq -r '.target[].tags[] | select(contains(":plone-"))'); do test/smoke-test.sh "$$image"; done

.PHONY: check-pins
check-pins: ## Check the ZEO versions against Plone's constraints
	python3 helpers/check-plone-pins.py

.PHONY: changelog
changelog: ## Collect news fragments in CHANGELOG.md
	uvx towncrier build --yes --version "$$(date +%Y-%m-%d)"
