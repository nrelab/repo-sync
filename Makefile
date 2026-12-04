# repo-sync development tasks.
#
# The project is a Python package (src/repo_sync) consumed by reusable
# GitHub workflows, plus two Docker images for agent isolation and shell
# scripts for bootstrap / JWT generation.

PY ?= python3
PIP ?= pip3
PYTEST ?= pytest

STRIP_IMAGE    := repo-sync-pr-description
CONFLICT_IMAGE := repo-sync-conflict-resolution

.PHONY: help install test clean docker-build docker-build-stripping docker-build-conflict jwt bootstrap

help: ## show available targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  %-20s %s\n", $$1, $$2}'

install: ## install the package in editable mode
	$(PIP) install -e .

test: ## run the unit test suite
	$(PYTEST)

clean: ## remove build artifacts and caches
	rm -rf .pytest_cache .venv *.egg-info src/*.egg-info
	find . -type d -name __pycache__ -prune -exec rm -rf {} +

# -- docker ---------------------------------------------------------------
# Both images are built locally by the sync workflows (not pushed to a
# registry).  Build them the same way the workflows do.

docker-build-stripping: ## build the PR-description agent image
	docker build -f docker/pr-description/Dockerfile -t $(STRIP_IMAGE) .

docker-build-conflict: ## build the conflict-resolution agent image
	docker build -f docker/conflict-resolution/Dockerfile -t $(CONFLICT_IMAGE) .

docker-build: docker-build-stripping docker-build-conflict ## build all agent images

# -- scripts ---------------------------------------------------------------

jwt: ## generate a GitHub App JWT: make jwt CLIENT_ID=/path/to/key.pem
	@test -n "$(CLIENT_ID)" || { echo "usage: make jwt CLIENT_ID=<client-id> KEY=<pem-file>"; exit 1; }
	./generate_jwt.sh "$(CLIENT_ID)" "$(KEY)"

bootstrap: ## run the public-repo bootstrap script (args via ARGS)
	./scripts/bootstrap.sh $(ARGS)
