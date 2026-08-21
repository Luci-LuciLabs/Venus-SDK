# Venus SDK

## Getting started with the Venus SDK:

The intended method of fully installing the Venus SDK is by using the VenusSDK.sh script.
Basic usage:
```
    ./VenusSDK.sh [OPTIONS ...] [PACKAGE/S ...]
```
Example:
```
    ./VenusSDK.sh --maxjobs --cmake
```

The SDK script will automatically source venusEnv.sh so the installed packages, such as cmake and ninja,
are usable for subsequent packages to be processed.

To use the Venus SDK, source the venusEnv.sh script into your shell session or your bash profile, this should
be done using an absolute path.It is recommended to put the Venus SDK in a designated directory under $HOME
or to use $ROOT/opt if preferred.


## Dependencies

By default, the VenusSDK.sh script will attempt to install minimal system packages which are necessary for
building the core build kit packages of the Venus SDK. The core build kit includes CMake, Ninja, and
Clang; these packages are reasonably assumed to be the backbone of the SDK and are installed for control,
maintenance, and the ability to easily replicate development environments across systems.

The only required dependencies are GNUmake, gcc/g++, and python 3.xx.x so that the core build kit packages
can be built and installed within the SDK. Upon finishing the initial build kit the SDK will avoid using 
system packages as much as possible.

It is recommended to allow the install script to acquire basic system dependencies. However, this will
only work for Arch, Fedora, and Ubuntu as these are the officially supported Linux distributions. For
all other distros, the user must ensure the necessary packages are installed and findable in the shell
environment.

## Packages

The Venus SDK consists of several packages, many of which will be familiar to any C/C++ developer, such as
CMake, Ninja, Clang, Valgrind, etc. However, the Venus project also relies on many components of the Vulkan SDK.
Due to this, the Venus SDK includes many packages which are unnecessary for more general programming projects;
since the Venus SDK is also intended to support general use across multiple projects there are means to avoid
installing unnecessary components of the SDK.

#### Core Build Kit

- CMake
- Ninja
- Clang

#### General Programming Kit

***Includes the Core Build Kit***

- Valgrind
- LLDB
- Clangd
- Clang-Format
- Clang-Tidy

#### Venus Programming Kit

***Includes the General Programming Kit***

- Volk
- GLFW
- Slang
- Venera (in-house wrapper to the Quill logging library)
- 
