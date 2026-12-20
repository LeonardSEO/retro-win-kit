# RetroWinKit

Turn legally owned classic Windows games into clean, isolated Linux apps.

RetroWinKit creates a separate Wine prefix per game, validates user-supplied
game files, configures a renderer, adds a desktop launcher, keeps local logs,
and backs up saves. Game-specific behavior lives in small, reviewable recipes.

> [!IMPORTANT]
> This repository contains **no games, cracks, serials, executables, archives,
> saves, or proprietary artwork**. RetroWinKit never downloads commercial game
> data. You must supply files from a copy you are legally entitled to use.

## Status

This is an early Linux-first reference implementation. The first recipes use
Need for Speed: Underground 2 and Need for Speed: Most Wanted (2005) as
examples because they exercise 32-bit Wine, DirectX 9, save backups, and
desktop integration. Electronic Arts and Need for Speed are trademarks of
their respective owners. This project is unofficial and unaffiliated.

## Quick start

Requirements on Ubuntu/Zorin include Bash, Wine, Winetricks, 7-Zip, rsync,
Vulkan support, and the matching 32-bit graphics libraries for your GPU.

```bash
git clone https://github.com/LeonardSEO/retro-win-kit.git
cd retro-win-kit

# Show available recipes
./bin/retrowinkit recipes

# Validate your own local files without installing anything
./bin/retrowinkit check nfs-underground-2 "/path/to/your/game.7z"

# Install from your own directory or archive
./bin/retrowinkit install nfs-underground-2 "/path/to/your/game.7z"
```

The installed launcher appears in the desktop environment and can also be run
as `~/.local/bin/retrowinkit-nfs-underground-2`.

## Renderer and GPU overrides

Hardware is detected at runtime; recipes never name a specific GPU model.

```bash
# Prefer the integrated GPU
RETROWINKIT_GPU=integrated ~/.local/bin/retrowinkit-example

# Explicit WineD3D/OpenGL fallback
RETROWINKIT_RENDERER=opengl ~/.local/bin/retrowinkit-example
```

NVIDIA PRIME variables are enabled only when an NVIDIA driver is detected.
Multi-GPU Mesa systems use `DRI_PRIME=1`. Single-GPU systems keep their normal
driver selection.

## Storage

```text
~/.local/share/retro-win-kit/games/<id>/   game, prefix, recipe, backups
~/.local/state/retro-win-kit/<id>/         logs and diagnostics
```

No removable drive is required after installation.

## Project principles

- Never distribute copyrighted game payloads.
- Keep each game in an isolated prefix.
- Validate before mutating a prefix or installation.
- Prefer explicit failure over silently retrying a crashed game.
- Keep saves recoverable and diagnostics bounded.
- Detect capabilities instead of hard-coding a laptop, distro, or GPU model.

See [Writing recipes](docs/recipes.md), [legal boundaries](docs/legal.md), and
[the security policy](SECURITY.md).

## License

RetroWinKit source code is available under the [MITNC-1.0 License](LICENSE).
Third-party tools such as Wine, Winetricks, DXVK, and UMU retain their own
licenses and are not bundled here.
