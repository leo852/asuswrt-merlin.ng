#!/usr/bin/env bash
set -Eeuo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
image_name="ac68u-merlin-builder:ubuntu18.04"
toolchain_bin="${repo_dir}/am-toolchains/brcm-arm-sdk/hndtools-arm-linux-2.6.36-uclibc-4.5.3/bin"
build_rev="${BUILDREV:-1}"

if [[ ! "${build_rev}" =~ ^[0-9]+$ ]]; then
    printf 'BUILDREV must be a non-negative integer\n' >&2
    exit 1
fi

if [[ ! -x "${toolchain_bin}/arm-brcm-linux-uclibcgnueabi-gcc" ]]; then
    printf 'Missing Broadcom toolchain under %s\n' "${repo_dir}/am-toolchains" >&2
    exit 1
fi

docker build \
    --file "${repo_dir}/docker/ac68u-builder.Dockerfile" \
    --tag "${image_name}" \
    "${repo_dir}/docker"

docker run --rm \
    --user "$(id -u):$(id -g)" \
    --env HOME=/tmp/ac68u-build-home \
    --env "BUILDREV=${build_rev}" \
    --volume "${repo_dir}/am-toolchains:/am-toolchains:ro" \
    --volume "${repo_dir}:/workspace" \
    --workdir /workspace/release/src-rt-6.x.4708 \
    "${image_name}" \
    bash -lc 'toolchain=/am-toolchains/brcm-arm-sdk/hndtools-arm-linux-2.6.36-uclibc-4.5.3; export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:${toolchain}/bin"; export LD_LIBRARY_PATH="${toolchain}/lib${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}"; make BUILDREV="${BUILDREV}" rt-ac68u'
