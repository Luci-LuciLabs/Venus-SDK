#!/usr/bin/env bash


SYS_ARCH="$(uname -m)"
VENUS_SDK="$(dirname "$(readlink -f "${BASH_SOURCE:-$0}")")/${SYS_ARCH}"
export VENUS_SDK
PATH="${VENUS_SDK}/bin:${PATH}"
export PATH
LD_LIBRARY_PATH="${VENUS_SDK}/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export LD_LIBRARY_PATH


