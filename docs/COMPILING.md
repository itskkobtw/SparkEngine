
# Compiling Spark Engine

This guide explains how to set up your development environment, install the required dependencies, and compile Spark Engine from source.

## 1. Prerequisites

Before compiling, ensure you have installed the following:

- [Haxe](https://haxe.org/)
- [Git](https://git-scm.com/)

**Important:** Do not download the repository using GitHub's Download ZIP button. This can cause issues with Git submodules and dependencies.

Instead, use Git to clone the repository.

## 2. Downloading the Source Code

1. Open Command Prompt or PowerShell.
2. Navigate to the directory where you want to store the source code:

   ```powershell
   cd C:\Users\YOURNAME\Documents
   ```

3. Clone the Spark Engine repository:

   ```powershell
   git clone YOUR_SPARK_ENGINE_REPOSITORY_URL
   ```

4. Enter the repository directory:

   ```powershell
   cd SparkEngine
   ```

5. Download the required Git submodules:

   ```powershell
   git submodule update --init --recursive
   ```

   **Note:** This operation downloads game assets that are proprietary and protected by national and international copyright and trademark laws. Refer to the [Funkin Assets License](https://github.com/FunkinCrew/funkin.assets/blob/main/LICENSE.md) for more information.

## 3. Installing Haxe Dependencies

Spark Engine uses Haxe libraries (haxelibs) to provide the functionality required to compile the game.

1. Install HMM globally:

   ```powershell
   haxelib --global install hmm
   ```

2. Configure HMM:

   ```powershell
   haxelib --global run hmm setup
   ```

3. Install the project's dependencies:

   ```powershell
   hmm install
   ```

   This installs all Haxe libraries specified by the current branch.

**Having issues installing Lime?**

Try using Funkin's patched versions of Haxelib and HMM:

```powershell
haxelib --global git haxelib https://github.com/FunkinCrew/haxelib.git
haxelib --global git hmm https://github.com/FunkinCrew/hmm.git
```

After installing these, run `hmm install` again.

## 4. Platform-Specific Setup

Additional development tools are required depending on your target platform.

### Windows

Download and install [Visual Studio Build Tools](https://aka.ms/vs/17/release/vs_BuildTools.exe).

During installation, select **Individual Components** and ensure the following are installed:

- MSVC v143 VS 2022 C++ x64/x86 Build Tools
- Windows 10/11 SDK

### macOS

Follow the official [Lime macOS Setup Guide](https://lime.openfl.org/docs/advanced-setup/macos/).

### Linux

Follow the official [Lime Linux Setup Guide](https://lime.openfl.org/docs/advanced-setup/linux/).

One of Spark Engine's dependencies uses libVLC, which requires additional development packages.

For Ubuntu and Debian-based distributions, run:

```bash
sudo apt install libvlc-dev libvlccore-dev libvlccore9
```

For other distributions, refer to the [hxvlc dependency documentation](https://github.com/MAJigsaw77/hxvlc?tab=readme-ov-file#dependencies).

### HTML5

No additional platform setup is required.

## 5. Building Lime Dependencies

Before compiling the game, you must build Lime's native dependencies (NDLLs) for your target platform.

Run:

```powershell
lime rebuild <PLATFORM>
```

Replace `<PLATFORM>` with your target platform.

### Fixing Lime Submodule Errors

If you encounter errors such as `No such file or directory` while rebuilding Lime, its Git submodules may be outdated or missing.

Follow these steps:

1. Navigate to Lime's local repository:

   ```powershell
   cd .haxelib/lime/git
   ```

2. Initialize and update the submodules:

   ```powershell
   git submodule init
   git submodule sync
   git submodule update
   ```

3. Rebuild Lime's tools:

   ```powershell
   lime rebuild tools
   ```

4. Return to the Spark Engine repository:

   ```powershell
   cd ../../..
   ```

5. Clean and rebuild Lime:

   ```powershell
   lime rebuild <PLATFORM> -clean
   ```

## 6. Setting Up Lime

Once the dependencies have been installed and built, configure Lime:

```powershell
haxelib run lime setup
```

Follow any additional prompts displayed in the terminal.

## 7. Compiling Spark Engine

You're now ready to compile and launch Spark Engine!

Run:

```powershell
lime test <PLATFORM>
```

For example, to compile and launch the Windows version:

```powershell
lime test windows
```

Replace `<PLATFORM>` with your desired target platform.

---

# Build Flags

Spark Engine supports several build flags that can modify compilation behaviour and enable or disable specific features.

A complete list of available flags can be found in `project.hxp`.

## Debugging

| Flag | Description |
|---|---|
| `-debug` | Compiles the game in debug mode. |
| `-DGITHUB_BUILD` | Enables selected in-game debugging functionality without enabling the other debug features. |

The `-debug` flag automatically enables several development features:

- In-game debug functionality.
- Disabled compile-time optimisations.
- Asset redirection.
- VSCode debug server support.

**Note:** The VSCode debug server can impact performance on some machines, but allows debugging through breakpoints.

The `-DGITHUB_BUILD` flag enables selected in-game debugging functionality, including song time travel using `PgUp` and `PgDn`, without enabling the other debug features.

## Feature Flags

The following flags can be used to explicitly enable or disable individual features.

| Feature | Enable | Disable |
|---|---|---|
| Polymod Mod Support | `-DFEATURE_POLYMOD_MODS` | `-DNO_FEATURE_POLYMOD_MODS` |
| Asset Redirection | `-DREDIRECT_ASSETS_FOLDER` | `-DNO_REDIRECT_ASSETS_FOLDER` |
| Discord Rich Presence | `-DFEATURE_DISCORD_RPC` | `-DNO_FEATURE_DISCORD_RPC` |
| Video Playback | `-DFEATURE_VIDEO_PLAYBACK` | `-DNO_FEATURE_VIDEO_PLAYBACK` |
| Screenshots | `-DFEATURE_SCREENSHOTS` | `-DNO_FEATURE_SCREENSHOTS` |
| Chart Editor | `-DFEATURE_CHART_EDITOR` | `-DNO_FEATURE_CHART_EDITOR` |

## Experimental Features

The following flags enable experimental functionality:

- `-DFEATURE_STAGE_EDITOR` – Enables the experimental Stage Editor.
- `-DFEATURE_GHOST_TAPPING` – Enables an experimental gameplay change to the anti-mash system.

## Asset Redirection

Asset redirection allows the game to load exported assets directly from the project's assets folder instead of the exported game directory.

This is particularly useful during development, as it allows faster iteration without repeatedly exporting assets.

**Important:** Asset redirection should be disabled for release builds. Builds using this feature may break when packaged and distributed to other users.

---

# Troubleshooting

Encountering issues while compiling Spark Engine?

Before opening an issue on GitHub, check the [Spark Engine Troubleshooting Guide](TROUBLESHOOTING.md).

It contains solutions to common compilation problems and guidance for resolving development environment issues.
