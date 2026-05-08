# YAMLScript's prebuilt `ys` binaries are glibc, so they run on Wolfi (which is
# also glibc) even though the install script's note says they don't run on
# Alpine (musl).
#
# To refresh, copy the Digest from
# `docker buildx imagetools inspect cgr.dev/chainguard/wolfi-base:latest`
ARG WOLFI_BASE=cgr.dev/chainguard/wolfi-base@sha256:3258be472764337fd13095bcbb3182da170243b5819fd67ad4c0754590588b31


FROM ${WOLFI_BASE} AS builder

# bash for the install script piped from yamlscript.org/install, curl/xz/perl
# for the script itself.
RUN apk add --no-cache bash ca-certificates coreutils curl make perl xz

ENV YS_VERSION=0.1.96
RUN curl -s https://yamlscript.org/install | BIN=1 VERSION=$YS_VERSION bash \
 && curl -s https://yamlscript.org/install | BIN=1 VERSION=0.1.81 bash \
 && curl -s https://yamlscript.org/install | BIN=1 VERSION=0.1.80 bash \
 && rm -f \
        /usr/local/bin/ys \
        /usr/local/bin/ys-0 \
        /usr/local/bin/ys-sh-* \
        /usr/local/bin/ys-*-build-report.html \
        /usr/local/bin/ys-0.1.79 \
        /usr/local/bin/ys-0.1.76 \
        /usr/local/bin/ys-0.1.75


FROM ${WOLFI_BASE}

# bash for run.sh, jq for results.json, make to drive each exercise's tests,
# perl for the regex post-processing in run.sh, perl-utils for `prove` (used
# by tests/.common.mk), coreutils for realpath/mkdir.
RUN apk add --no-cache bash coreutils jq make perl perl-utils

COPY --from=builder \
    /usr/local/bin/ys-0.1.80 \
    /usr/local/bin/ys-0.1.81 \
    /usr/local/bin/ys-0.1.96 \
    /usr/local/bin/

RUN ln -s ys-0.1.80 /usr/local/bin/ys-0.1.79 \
 && ln -s ys-0.1.80 /usr/local/bin/ys-0.1.76 \
 && ln -s ys-0.1.80 /usr/local/bin/ys-0.1.75

ENV YS_VERSION=0.1.96
ENV PATH="/opt/test-runner/bin:$PATH"

WORKDIR /opt/test-runner

COPY . .

ENTRYPOINT ["/opt/test-runner/bin/run.sh"]
