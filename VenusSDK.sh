#!/usr/bin/env sh
set -eu
# set -xo pipefail

usage(){
  echo "Bash script to build the Venus SDK."
  echo "This SDK is designed for development of the Venus project."
  echo ""
  echo "Usage: $0 [OPTIONS...] [PACKAGE/S...]"
  echo "OPTIONS:"
  echo "    --help | -h"
  echo "          Prints this usage message."
  echo "    --clean | -c"
  echo "           Removes all git repositories, tarballs, etc. within '<SDK_ROOT>/source'."
  echo "    --jobs=<number> | -j<number>"
  echo "          Sets the number of jobs to be allocated. (Default: 2)"
  echo "    --maxjobs | -mj"
  echo "          Uses the maximum jobs provided by nproc minus 1. (Default: 2)"
  echo "PACKAGES:"
  echo "    --all :: All SDK packages."
  echo "    --no-system-deps :: Disables installation/updating of necessary system dependencies."
  echo "    --cmake :: Build-system generator."
  echo "    --ninja :: Build-system backend."
  echo "    --llvm :: Entirety of --clang, --clangd, --lldb, and --clang-tools."
  echo "    --clang :: Clang/Clang++ compilers."
  echo "    --clangd :: Clangd static analyzer."
  echo "    --clang-tools :: Clang-Format and Clang-Tidy."
  echo "    --lldb :: LLVM debugger."
  echo "    --gcc :: GCC/G++ compilers."
  echo "    --gdb :: GNU debugger."
  echo "    --valgrind :: Valgrind memory debugger."
  echo "    --python :: Python language support."
}

clone_repo(){
  local REPO_DIR="$1"
  local REPO_URL="$2"
  local REPO_REF="$3"
  if [[ -d "${REPO_DIR}" ]]; then
    git -C "${REPO_DIR}" checkout "${REPO_REF}"
    git -C "${REPO_DIR}" pull origin "${REPO_REF}"
  else
    git clone -j"${JOBS_ALLOCD}" --recurse-submodules "${REPO_URL}" "${REPO_DIR}"
    git -C "${REPO_DIR}" checkout "${REPO_REF}"
  fi
  [ -d "${REPO_DIR}/.gitmodules" ] && git -C "${REPO_DIR}" submodule update || true
}

fetch_tarball(){
  local TAR_DIR="$1"
  local TAR_URL="$2"
  local TAR_REF="$3"
}

clean_package_dirs(){
  echo "### Cleaning Source Directories ###"
  rm -rf "${SOURCE_DIR}"
  echo "### Cleaning Binary Directories ###"
  rm -rf "${ARCH_DIR}"
}

install_cmake(){
  echo "### Installing CMake ###"
  if [[ ! -d "${CMAKE_DIR}" ]]; then
    clone_repo "${CMAKE_DIR}" "https://github.com/Kitware/CMake.git" "v4.3.4"
  fi
  cd "${CMAKE_DIR}"
  ./bootstrap --parallel="${JOBS_ALLOCD}" --prefix="${ARCH_DIR}"
  make -j"${JOBS_ALLOCD}"
  make install
  cd "${SDK_ROOT}"
}

install_ninja(){
  echo "### Installing Ninja ###"
  if [[ ! -d "${NINJA_DIR}" ]]; then
    clone_repo "${NINJA_DIR}" "https://github.com/ninja-build/ninja.git" "v1.13.2"
  fi
  cd "${NINJA_DIR}"
  ./configure.py --bootstrap
  cd "${SDK_ROOT}"
  if [[ -f "${NINJA_DIR}/ninja" ]]; then 
    mv "${NINJA_DIR}/ninja" "${BIN_DIR}/ninja"
  fi
}

install_llvm(){
  echo "### Installing LLVM ###"
  if [[ ! -d "${LLVM_DIR}" ]]; then
    clone_repo "${LLVM_DIR}" "https://github.com/llvm/llvm-project.git" "llvmorg-22.1.8"
  fi
  cd "${LLVM_DIR}"
  mkdir -p build
  cd build
  
  if [[ "${SYS_ARCH}" == "x86_64" ]]; then
    local TARGET_ARCH="X86"
  fi

  if [[ "${INSTALL_CLANG}" -eq 1 ]]; then
    echo "### Installing Clang ###"
    cmake --DLVM_ENABLE_PROJECTS=clang -DCMAKE_BUILD_TYPE=Release    
    cmake -DLLVM_ENABLE_PROJECTS=clang -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="${ARCH_DIR}" -G "Ninja" -S ../llvm -B .
    cmake --build .
  fi
  
  if [[ "${INSTALL_CLANGD}" -eq 1 ]]; then
    echo "### Installing Clangd ###"
  fi
  
  if [[ "${INSTALL_CLANG_TIDY}" -eq 1 ]]; then
    echo "### Installing Clang-Tidy ###"
  fi
  
  if [[ "${INSTALL_CLANG_FORMAT}" -eq 1 ]]; then
    echo "### Installing Clang-Format ###"
  fi
  
  if [[ "${INSTALL_LLDB}" -eq 1 ]]; then
    echo "### Installing LLVM-Debugger ###"
  fi
}

install_gcc(){
  echo "### Installing GNU-Compiler-Collection ###"
  #if [[ ! -d "${GCC_DIR}" ]]; then
    #
  #fi
}

install_gdb(){
  echo "### Installing GNU-Debugger ###" 
}

install_valgrind(){
  echo "### Installing Valgrind ###"
  if [[ ! -d "${VALGRIND_DIR}" ]]; then
    clone_repo "${VALGRIND_DIR}" "https://sourceware.org/git/valgrind.git" "VALGRIND_3_27_1"
  fi
  cd "${VALGRIND_DIR}"
  ./autogen.sh
  ./configure --prefix="${ARCH_DIR}"
  make -j"${JOBS_ALLOCD}"
  make install
  cd "${SDK_ROOT}"
}

install_system_dependencies(){
  echo "### Installing System Dependencies ###"
  local SYS_ID="$(grep -w "ID" /etc/os-release | cut -d "=" -f2)"
  if [[ "${SYS_ID}" == "arch" ]]; then
    echo "### Installing Arch Dependencies ###"
    pacman -Syu
    pacman -S base-devel 
  elif [[ "${SYS_ID}" == "fedora" ]]; then
    echo "### Installing Fedora Dependencies ###"
    dnf update
    dnf install 
  elif [[ "${SYS_ID}" == "ubuntu" ]]; then
    echo "### Installing Ubuntu Dependencies ###"
    apt-get update && apt-get upgrade
    apt-get install 
  else
    echo "ERROR: Operating-System is not recognized, this script has no official support for your OS."
    echo "       Please review the package list and determine what system packages you need to run this script."
    echo ""
    usage
  fi

}

SDK_VERSION="1.00.0"
JOBS_ALLOCD="2"
SYS_ARCH="$(uname -m)"
SDK_ROOT="$(dirname "$(readlink -f "${BASH_SOURCE:-$0}")")"
if [[ -z "${SDK_ROOT}" || ! -n "${SDK_ROOT}" || ! -d "${SDK_ROOT}" ]]; then
  echo "SDK ROOT IS INVALID"
  exit 1
fi

ARCH_DIR="${SDK_ROOT}/${SYS_ARCH}"
[ -d "${ARCH_DIR}" ] || mkdir "${ARCH_DIR}"
BIN_DIR="${ARCH_DIR}/bin"
[ -d "${BIN_DIR}" ] || mkdir "${BIN_DIR}"
INCLUDE_DIR="${ARCH_DIR}/include"
[ -d "${INCLUDE_DIR}" ] || mkdir "${INCLUDE_DIR}"
LIB_DIR="${ARCH_DIR}/lib"
[ -d "${LIB_DIR}" ] || mkdir "${LIB_DIR}"
SHARE_DIR="${ARCH_DIR}/share"
[ -d "${SHARE_DIR}" ] || mkdir "${SHARE_DIR}"
DOC_DIR="${ARCH_DIR}/doc"
[[ -d "${DOC_DIR}" ]] || mkdir "${DOC_DIR}"
MAN_DIR="${ARCH_DIR}/man"
[[ -d "${MAN_DIR}" ]] || mkdir "${MAN_DIR}"
SOURCE_DIR="source"
[ -d "${SOURCE_DIR}" ] || mkdir "${SOURCE_DIR}"

#######################################################
CMAKE_DIR="${SOURCE_DIR}/CMake"
NINJA_DIR="${SOURCE_DIR}/Ninja"
GCC_DIR="${SOURCE_DIR}/GCC"

VALGRIND_DIR="${SOURCE_DIR}/Valgrind"
LLVM_DIR="${SOURCE_DIR}/LLVM"
CLANG_DIR="${SOURCE_DIR}/Clang"
CLANGD_DIR="${SOURCE_DIR}Clangd"
ClANG_TIDY_DIR="${SOURCE_DIR}/ClangTidy"
CLANG_FORMAT_DIR="${SOURCE_DIR}/ClangFormat"

#######################################################
INSTALL_DEPS=1
INSTALL_CMAKE=0
INSTALL_NINJA=0

INSTALL_GCC=0
INSTALL_GDB=0

INSTALL_VALGRIND=0

INSTALL_LLVM=0
INSTALL_LLDB=0
INSTALL_CLANG=0
INSTALL_CLANGD=0
INSTALL_CLANG_TIDY=0
INSTALL_CLANG_FORMAT=0

INSTALL_PYTHON=0

INSTALL_VOLK=0
INSTALL_VMA=0
INSTALL_SLANG=0

install_all(){
  INSTALL_CMAKE=1
  INSTALL_NINJA=1
}

while test $# -gt 0; do
  case "$1" in
    --help | -h)
      usage
      ;;
    --clean | -c)
      clean_package_dirs
      ;;
    --jobs | -j)
      shift 1
      JOBS_ALLOCD="${1}"
      ;;
    --maxjobs | -mj)
      JOBS_ALLOCD=$(expr $(nproc) - 1)
      ;;
    --all)
      install_all
      ;;
    --no-system-deps)
      INSTALL_DEPS=0
      ;;
    --cmake)
      INSTALL_CMAKE=1
      ;;
    --ninja)
      INSTALL_NINJA=1
      ;;
    --valgrind)
      INSTALL_VALGRIND=1
      ;;
    --clang)
      INSTALL_CLANG=1
      ;;
    --gdb)
      INSTALL_GDB=1
      ;;
  esac 
  shift
done

source ./venusEnv.sh
[[ "${INSTALL_DEPS}" -eq 1 ]] && install_system_dependencies
[[ "${INSTALL_CMAKE}" -eq 1 ]] && install_cmake
[[ "${INSTALL_NINJA}" -eq 1 ]] && install_ninja
[[ "${INSTALL_VALGRIND}" -eq 1 ]] && install_valgrind
[[ "${INSTALL_CLANG}" -eq 1 ]] && install_llvm

exit 0
