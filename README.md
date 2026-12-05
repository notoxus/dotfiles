# Notoxus Dotfiles 🌸

Portable dotfiles for my Wayland desktop, shared by my Arch Linux and NixOS
setups.

| Area | Current setup |
|---|---|
| Distribution | Arch Linux or NixOS (present)|
| Compositor | Niri (primary) |
| Desktop shell | Noctalia v5 (v5.1.0) |
| Shell | Zsh, Starship, zoxide, and fzf |
| Terminal | Ghostty and tmux |

## Installation

Clone the repository for either installation path:

```sh
git clone https://github.com/notoxus/dotfiles ~/dotfiles
cd ~/dotfiles
```

### Portable/manual installation

```sh
chmod +x ./install.sh
./install.sh list
```
- And if you use NixOS, let redirect to [my nix setup](https://github.com/notoxus/nix) 
## Requirements

| Component | Main requirements |
|---|---|
| `ghostty` | Ghostty and a Nerd Font |
| `zsh` | Standalone Zsh for non-Nix systems; Starship, fzf, zoxide, and plugins are optional |
| `starship` | Starship |
| `tmux` | tmux; Git and lm-sensors are optional |
| `fastfetch` | Fastfetch and a Nerd Font |
| `nvim` | Neovim and Git; fzf, ripgrep, and a C compiler are optional |
| `yazi` | Yazi and a Nerd Font |
| `btop` | btop |
| `niri` | Niri and Noctalia v5 |
| `noctalia` | Noctalia v5 |
| `onlyoffice` | ONLYOFFICE Desktop Editors (optional) |

### Check dependencies

Before getting started, inspect the default daily-driver components:

```sh
./install.sh check all
```

Specific:

```sh
./install.sh check <component 1> <component 2> <component ...>
```
See the [dependency installation guide](docs/requirements.md) for upstream
installation links.

### Copy files

Install the default daily-driver components:

```sh
./install.sh all
```

`btop`, `onlyoffice`, `yazi` remain opt-in and
can be deployed explicitly.

Specific:

```sh
./install.sh <component 1> <component 2> <component ...>
```

If an existing destination differs, it is moved to a
timestamped tree under `~/.dotfiles-backup/` before the new file is copied.

### Enable the Noctalia plugins

The `noctalia` component includes the local `notoxus/os-logo`,
`notoxus/bar-profiles`, `notoxus/media-island`, and
`notoxus/vietnamese-lunar-calendar` plugins. They are already enabled by the
tracked configuration, so deploying the component is normally enough:

```sh
./install.sh noctalia
```

The configuration also uses the community `ashur-d/wallpaper-widget` plugin.
Install that plugin through Noctalia's community plugin browser on a fresh
machine.

The lunar calendar plugin provides a Control Center shortcut, an attached
monthly calendar panel, and an optional Gregorian date widget that opens the
lunar calendar.

The icon-only Appearance widget is shown directly on every tracked bar. Click
it to choose a built-in theme, dark/light/automatic mode, and bar layout, then
apply all three together. You can also add its shortcut under Settings →
Control Center → Shortcuts, replacing one of the six existing shortcuts. The
three tracked profiles are `bottom`, `top`, and `side`. The Appearance panel
also has a Bar blur toggle. The top and side profiles place a compact media
capsule immediately before the system tray. Layouts without a top bar show
active media in a top-center island attached flush to the screen edge. The
watcher reveals it for 1.5 seconds when playback starts, pauses, or the track
changes while playing. Its **Auto-hide the island bar** setting controls
Noctalia's native auto-hide behavior between notifications. It has
playback-aware controls and an audio visualizer. The side
layout adds a visible macOS-style dock on the right.

The OS logo replaces the separate launcher icon on every profile. Hover it for
the OS name and shortcut hints; left-click it to open the Noctalia launcher.

Log out and back in after enabling a plugin for the first time. A config reload
may not create a newly added plugin entry until the Noctalia session restarts.

### Optional ONLYOFFICE setting

ONLYOFFICE still runs through XWayland. Its `titlebar=system` setting makes the
window fill a Niri tile correctly instead of keeping a restored custom size.
The component only seeds `DesktopEditors.conf` when it does not already exist,
so your existing paths and window position are preserved:

```sh
./install.sh onlyoffice
```

### Install the tmux plugins

The tmux component declares `tmux-cpu`, `tmux-resurrect`, and
`tmux-continuum`. After installing TPM from the dependency guide, copy the
component, start tmux, then press `Ctrl+B` followed by `I`:

```sh
./install.sh tmux
tmux
```

### Terminal workflow

The `fastfetch` and `nvim` configurations are deployed by `all`. `btop` and
`yazi` remain opt-in components:

```sh
./install.sh btop
./install.sh yazi
```

`Mod + E` opens Luciole. Run `y` in Zsh to launch Yazi and continue in the
directory selected there; quit Yazi with `q` to change directory or `Q` to keep
the current one.

### Optional command-line tools

`./install.sh check zsh` also reports the optional `eza`, `lazygit`, `bat`,
`delta`, and `dust` utilities. Nothing is installed automatically. When `eza`
is present, Zsh provides:

```sh
tree
```

which runs `eza --tree --icons`.

On Arch Linux:

```sh
sudo pacman -Syu eza lazygit bat git-delta dust
```

### Desktop applications

BentoPDF handles PDFs

- [BentoPDF](https://github.com/alam00000/bentopdf)

### Symlink files

Use symlinks only when the repository should act as the live configuration.
Each component mirrors its destination relative to `$HOME`.

Example:

```text
ghostty/.config/ghostty/config.ghostty
                     ↓
~/.config/ghostty/config.ghostty
```

```sh
./install.sh --link all
```

```sh
./install.sh --link <component 1> <component 2> <component ...>
```

Preview either mode without changing `$HOME`:

```sh
./install.sh --dry-run all
./install.sh --link --dry-run <component 1> <component 2> <component ...>
```

## Repository layout

| Component | Purpose |
|---|---|
| `btop` | Resource monitor |
| `fastfetch` | Terminal system snapshot |
| `ghostty` | Primary terminal |
| `niri` | Primary compositor |
| `nvim` | Neovim configuration |
| `noctalia` | Shell and bar for Niri and Umbriel |
| `onlyoffice` | Optional ONLYOFFICE system title bar setting |
| `starship` | Shell prompt |
| `tmux` | Terminal multiplexer |
| `yazi` | Terminal file manager |
| `zsh` | Standalone shell configuration and the `keys` helper for non-Nix systems |

## Git SSH setup guide

[Git and GitHub SSH setup guide](docs/git-ssh-setup.md)

## Doing workflow effectively

After installing the standalone `zsh` component:

See [workflow notes](docs/workflow.md) for shell, tmux, clipboard, and compositor
details.
