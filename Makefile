.PHONY: all base go python devcontainers clean

BASE_IMAGE := devcontainers/base
GO_IMAGE   := devcontainers/go
PY_IMAGE   := devcontainers/python

all: base go python

base:
	docker build -t $(BASE_IMAGE) ./base

go: base
	docker build --build-arg BASE_IMAGE=$(BASE_IMAGE) -t $(GO_IMAGE) ./go

python: base
	docker build --build-arg BASE_IMAGE=$(BASE_IMAGE) -t $(PY_IMAGE) ./python

devcontainers:
	@for lang in go python; do \
		jq -s -f templates/merge.jq templates/base.json templates/$$lang.json \
			> $$lang/.devcontainer/devcontainer.json; \
	done

clean:
	docker rmi $(BASE_IMAGE) $(GO_IMAGE) $(PY_IMAGE) 2>/dev/null || true
