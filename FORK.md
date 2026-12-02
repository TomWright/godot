# Counterclaim engine fork

This is Godot **4.8-rc1** (upstream commit `7c97c29779`, "Bump version to 4.8-rc")
with a few commits on top for [netsy](https://github.com/TomWright/netsy) and
Counterclaim. The editor reports `4.8.rc.mono.custom_build`.

## What the fork adds

- **Manual physics stepping** in `PhysicsServer3D` (Jolt and Godot Physics):
  `space_step()`, `space_flush_queries()`, `space_get_last_process_info()`,
  `space_save_state()` and `space_restore_state()`. netsy calls `space_step` and
  `space_flush_queries` by name at runtime to resimulate during rollback.
- **Deterministic Jolt**: `JPH_CROSS_PLATFORM_DETERMINISTIC` is enabled.
- **Server GC** for the .NET runtime (`GodotPlugins` runtimeconfig).
- Build scripts (`build_windows.sh`/`.bat`, `build_osx.sh`), editor launchers
  (`open_windows.sh`/`.bat`, `open_osx.sh`), `install_templates.sh`, and the
  "Build Engine & Export Templates" workflow.

## Supported versions

| | Version |
|---|---|
| Base engine | Godot 4.8-rc1 (`7c97c29779`), .NET build (`module_mono_enabled=yes`) |
| C++ | C++17 |
| SCons | 4.10.1 or newer (Godot needs 4.4+; MSVC 14.5 needs 4.10.1) |
| Python | 3.10 or newer |
| Windows compiler | Visual Studio 2026 Build Tools, MSVC 14.50+, Windows SDK 10.0.26100. Godot 4.8's prebuilt ANGLE libraries don't link with Visual Studio 2022 (build with `angle=no` if you only have 2022). |
| .NET | .NET 10 SDK; C# projects target `net10.0` |
| NuGet packages | `Godot.NET.Sdk`, `GodotSharp`, `GodotSharpEditor` `4.8.0-rc`, written to `bin/GodotSharp/Tools/nupkgs` |
| Export templates | installed as `4.8.rc.mono` |
| Windows build dependencies | in `%LOCALAPPDATA%\Godot\build_deps`: AccessKit 0.23.1, Mesa NIR 25.3.1-3, ANGLE chromium/8118.1, Agility SDK 1.618.5, PIX 1.0.240308001 |

## Building

Windows (Git Bash, from this folder):

```sh
./build_windows.sh            # editor + .NET glue + .NET assemblies/NuGet packages
./build_windows.sh templates  # Windows debug + release templates, installed for the editor
./build_windows.sh all        # both
```

Install or update the Windows build dependencies from PowerShell or cmd (not Git Bash):

```
python misc\scripts\install_accesskit.py
python misc\scripts\install_d3d12_sdk_windows.py
python misc\scripts\install_angle.py
```

macOS: `./build_osx.sh` builds the editor into `bin/Godot.app` (needs AccessKit:
`python3 misc/scripts/install_accesskit.py`).

Linux and macOS export templates come from the "Build Engine & Export Templates"
workflow (Actions tab, run manually). Unzip its artifacts and install them with:

```sh
./install_templates.sh <unzipped-artifacts-dir>
```

`install_templates.sh` copies templates into the editor's standard folder
(`%APPDATA%\Godot\export_templates\4.8.rc.mono` on Windows), so export presets need
no custom template paths.

## Updating to a new upstream release

Rebase the fork's commits onto the new upstream commit (upstream tags only stables;
release candidates are tagged in `godotengine/godot-builds`), keep a backup branch of
the old master, then rebuild the editor, NuGet packages and templates. After that:

- netsy: update the `godot-cpp` submodule to the matching upstream sync commit and set
  `api_version` in netsy's `SConstruct`.
- Counterclaim: update `Godot.NET.Sdk/<version>` in `Counterclaim.csproj` to the new
  package version and re-export.
