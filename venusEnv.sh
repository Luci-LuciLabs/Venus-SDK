#!/usr/bin/env bash

SYS_ARCH="$(uname -m)"
VENUS_SDK="$(dirname "$(readlink -f "${BASH_SOURCE:-$0}")")/${SYS_ARCH}"
export VENUS_SDK

if [[ ":${PATH}:" != *":${VENUS_SDK}/bin:"* ]]; then
    PATH="${VENUS_SDK}/bin:${PATH}"
    export PATH
fi

if [[ ":${LD_LIBRARY_PATH:-}:" != *":${VENUS_SDK}/lib:"* ]]; then
    LD_LIBRARY_PATH="${VENUS_SDK}/lib:${VENUS_SDK}/lib/VulkanLoader${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}"
    export LD_LIBRARY_PATH
fi

if [[ ":${PKG_CONFIG_PATH:-}:" != *":${VENUS_SDK}/lib/pkgconfig:"* ]]; then
    PKG_CONFIG_PATH="${VENUS_SDK}/lib/pkgconfig:${VENUS_SDK}/share/pkgconfig:${VENUS_SDK}/lib/cmake${PKG_CONFIG_PATH:+:${PKG_CONFIG_PATH}}"
    export PKG_CONFIG_PATH
fi

if [[ ":${CMAKE_PREFIX_PATH:-}:" != *":${VENUS_SDK}:"* ]]; then
    export CMAKE_PREFIX_PATH="${VENUS_SDK}:${VENUS_SDK}/lib:${VENUS_SDK}/share:${CMAKE_PREFIX_PATH:+:${CMAKE_PREFIX_PATH}}"
fi

if [[ -x "${VENUS_SDK}/bin/ninja" ]]; then
    export CMAKE_GENERATOR="Ninja"
fi

if [[ -x "${VENUS_SDK}/bin/clang" ]]; then
    export CC="${VENUS_SDK}/bin/clang"
    export CXX="${VENUS_SDK}/bin/clang++"
fi
if [[ ":${CPATH:-}:" != *":${VENUS_SDK}/include:"* ]]; then
    export CPATH="${VENUS_SDK}/include${CPATH:+:${CPATH}}"
fi

if [[ ":${VK_ADD_LAYER_PATH:-}:" != *":${VENUS_SDK}/share/vulkan/explicit_layer.d:"* ]]; then
    export VK_ADD_LAYER_PATH="${VENUS_SDK}/share/vulkan/explicit_layer.d${VK_ADD_LAYER_PATH:+:${VK_ADD_LAYER_PATH}}"
fi
unset VK_LAYER_PATH
