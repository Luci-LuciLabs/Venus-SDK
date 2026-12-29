# Venus SDK

## Motivation

This project began as a solution to dependency drift across the systems I use for development.
Originally, I intended to only handle things like CMake and Clang; however, as I continued to think
about it, I realized that it would be better to also directly manage other dependencies of my projects.
Overall, the intention was to gain more control and understanding over my work and systems. I have learned 
a lot during my work on this SDK project and it has helped me better understand how I will approach my 
future projects, and projects I am returning to. 

## Design Choices & Inspiration

The first design choice was to build and install CMake, Ninja, and my preferred LLVM-suite tools.
These initial packages are then sourced back into the installation script to be used in the building
of subsequent packages.

Generally, I drew a lot of inspiration from the way the Vulkan SDK handles its installation process.
That being said, there are notable differences in how we both handle shared packages, such as Slang.
Many of the packages which were referenced from the Vulkan SDK have customized build instructions to
better suit the needs of my projects.

## Versioning

Development suite packages are manually pinned to the target version and seldom updated.

Graphics suite packages are primarily versioned against the Lunarg Vulkan SDK, however, there are some
notable exceptions: GLFW, Graphics suite dependencies (e.g ValiJSON, etc.), GLM, and VMA.
These excepted packages are manually updated for compatibility with the targeted Vulkan SDK version.

## Getting Started With The Venus SDK

The intended method of fully installing the Venus SDK is by using the **VenusSDK.sh** script.

Basic usage:
```bash
    ./VenusSDK.sh [OPTIONS...] [PACKAGE/S...]
```
Example:
```bash
    ./VenusSDK.sh --maxjobs --full-suite
```

The SDK script will automatically source venusEnv.sh so the installed packages, such as cmake and ninja,
are usable for subsequent packages to be processed.

To use the Venus SDK, source the venusEnv.sh script into your shell session or your bash profile, this
should be done using an absolute path. It is recommended to put the Venus SDK in a designated directory
somewhere in your workspace, or to use **/opt** if preferred.

Typical workspace structure:
```bash
    project
    ├── Venus
    └── VenusSDK
```

### Recommended Installation Types

It's generally recommended to run the **VenusSDK.sh** script as follows:
```bash
    ./VenusSDK.sh --maxjobs --full-suite
```
*The **--maxjobs** flag will always leave 2 threads free for system use.*

This will ask for sudo privileges to install prerequisite system packages.

However, if you want to manually install the system dependencies then you may instead do:
```bash
    ./VenusSDK.sh --maxjobs --no-system-deps --full-suite
```
*The **--no-system-deps** flag will avoid installing any prerequisite system packages.*
*System dependencies are **required** by various SDK packages and must be present for functionality.*

The full SDK will take a substantial amount of time to build packages, it may be preferable to build the
SDK in parts instead.

For the base developer packages in the Venus SDK:
```bash
    ./VenusSDK.sh --maxjobs --dev-suite
```
For the Vulkan related packages in the Venus SDK:
```bash
    ./VenusSDK.sh --maxjobs --graphics-suite
```
*It's not recommended to pass the **--graphics-suite** flag without first using the **--dev-suite** flag.*

For instruction on further usage pass the help flag to the script:
```bash
    ./VenusSDK.sh --help
```

## Using The Venus SDK Environment

Generally, it should only be necessary to source the **venusEnv.sh** script into the current shell session
prior to beginning work with the Venus engine, or other projects if preferred.

```bash
    source ${PATH_TO}/VenusSDK/venusEnv.sh
```
***!Tip! : **venusEnv.sh** begins with a **lowercase** 'v' and **VenusSDK.sh** begins with an **uppercase** 'V'***
*This is done for quick tab completion, where "v"+tab is **venusEnv.sh** and "V"+tab is **VenusSDK.sh**.*

Alternatively, if the current working directory is the Venus SDK directory:
```bash
    source ./venusEnv.sh
```
From here, the Venus SDK environment will remain for the lifetime of the shell session.

## System Dependencies

By default, the VenusSDK.sh script will attempt to install minimal system packages which are necessary for
building the core build kit packages of the Venus SDK. The core build kit includes CMake, Ninja, and
Clang; these packages are reasonably assumed to be the backbone of the SDK and are installed for control,
maintenance, and the ability to easily replicate development environments across systems.

It is recommended to allow the install script to acquire basic system dependencies. However, this will
only work for Arch, Fedora, and Ubuntu as these are the officially supported Linux distributions. For
all other distros, the user must ensure the necessary packages are installed and findable in the shell
environment.

## SDK Packages

The Venus SDK consists of several packages, many of which will be familiar to any C/C++ developer, such as
CMake, Ninja, Clang, etc. However, the Venus project also relies on many components of the Vulkan SDK.

Due to this, the Venus SDK includes many packages which are unnecessary for more general programming projects.
But, there are means to avoid installing unnecessary components of the Venus SDK if one wants to make use of
it for more generalized programming projects.

**Package List:**

***Developer Suite Packages:***
- CMake
- Ninja
- Clang/Clang++, Clangd, LLDB, LLD, Clang-Tidy, Clang-Format, Clang-Scan-Deps

***Graphics Suite Packages***
- Vulkan Headers
- Vulkan Loader
- Vulkan Utility Libraries
- Vulkan Profiles
- Vulkan Validation Layers
- Vulkan Extension Layers
- Vulkan Crash Diagnostic Layers
- SPIRV Headers
- SPIRV Tools
- SPIRV Reflect
- Volk - Vulkan meta-loader
- VMA - Vulkan Memory Allocator
- Slang - Shader Language
- GLM
- GLSLang
- GLFW
- GFXReconstruct

***Graphics Suite Dependencies:***
- YAML-CPP
- JSON-CPP
- ValiJSON
