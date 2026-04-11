ARG BASE_IMAGE=evsoroka/devcontainers:base-1.0.0
ARG GO_VERSION=1.26.2
ARG DEBIAN_VERSION=trixie

FROM golang:${GO_VERSION}-${DEBIAN_VERSION} AS go

FROM ${BASE_IMAGE}

COPY --from=go /usr/local/go/ /usr/local/go/

USER root

RUN apt-get update && apt-get install -y --no-install-recommends gopls \
    && apt-get autoremove -y \
    && apt-get clean -y \
    && rm -rf /var/cache/* /var/lib/apt/lists/*

USER user

ENV GOPATH=/go
ENV PATH=$GOPATH/bin:/usr/local/go/bin:$PATH

WORKDIR $GOPATH
