# Neovim Configuration

[![Neovim](https://img.shields.io/badge/Neovim-0.10%2B-57A143?logo=neovim&logoColor=white)](https://neovim.io)
[![LazyVim](https://img.shields.io/badge/Built%20on-LazyVim-2E7DE9)](https://www.lazyvim.org)
[![Lua](https://img.shields.io/badge/Lua-2C2D72?logo=lua&logoColor=white)](https://www.lua.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE.md)

A personal Neovim configuration built on top of [LazyVim](https://github.com/LazyVim/LazyVim) and [lazy.nvim](https://github.com/folke/lazy.nvim). It keeps LazyVim's well-maintained defaults and layers a small, deliberate set of customizations on top:

- **Editor-style keybindings**: `Ctrl+S` to save, `Ctrl+Z` / `Ctrl+Y` for undo/redo, `Tab` to cycle buffers, and similar shortcuts familiar from mainstream editors.
- **Unicode-safe clipboard on WSL**: system clipboard integration that correctly round-trips accented and non-ASCII characters between Neovim and Windows.
- **Transparent Tokyo Night UI**: a transparent background throughout, with a custom high-contrast statusline theme.
- **Right-docked file explorer**: a Snacks explorer on the right, showing hidden and git-ignored files by default.
- **Reproducible plugin set**: every plugin pinned to an exact commit in `lazy-lock.json`.

---

## Table of Contents

- [Requirements](#requirements)
- [Installation](#installation)
- [Project Structure](#project-structure)
- [Keybindings](#keybindings)
- [Clipboard Integration](#clipboard-integration)
- [User Interface](#user-interface)
- [Plugin Management](#plugin-management)
- [Plugins](#plugins)
- [Development Tooling](#development-tooling)
- [Customization](#customization)
- [Known Caveats](#known-caveats)
- [License](#license)

---

## Requirements

| Dependency | Purpose |
| --- | --- |
| Neovim **0.10+** (latest stable recommended) | Core editor. LazyVim tracks recent Neovim releases; check its [requirements](https://www.lazyvim.org/#%EF%B8%8F-requirements) if startup reports a version error. |
| Git | Bootstrapping lazy.nvim and installing plugins. |
| A [Nerd Font](https://www.nerdfonts.com/) | Icons in the explorer, statusline, and bufferline. |
| A C compiler (`gcc` / `clang`) | Building Tree-sitter parsers. |
| `ripgrep`, `fd` | Fast search and file finding in the Snacks picker. |
| A terminal with true-color support | Required for the transparent theme and statusline colors to render correctly. |

**Additional requirements on WSL** (see [Clipboard Integration](#clipboard-integration)):

| Dependency | Purpose |
| --- | --- |
| `iconv` (from `libc-bin`) | Converts yanked text to UTF-16LE before handing it to Windows. |
| `clip.exe`, `powershell.exe` on `PATH` | Windows clipboard write/read. Available by default when WSL interop is enabled. |

On native Linux, a standard clipboard provider is required instead: `wl-clipboard` on Wayland, or `xclip` / `xsel` on X11.

---

## Installation

> **Back up your existing configuration first.** The steps below replace `~/.config/nvim`.

**1. Back up any existing configuration and state**

```bash
mv ~/.config/nvim{,.bak}
```

```bash
mv ~/.local/share/nvim{,.bak}
```

```bash
mv ~/.local/state/nvim{,.bak}
```

```bash
mv ~/.cache/nvim{,.bak}
```

**2. Clone this repository**

```bash
git clone https://github.com/hatixntsoa/nvim.git ~/.config/nvim
```

**3. Launch Neovim** (lazy.nvim bootstraps itself and installs all plugins)

```bash
nvim
```

On first launch, lazy.nvim is cloned automatically (stable branch) and every plugin is installed at the commit recorded in `lazy-lock.json`. Run the health check afterwards to verify external dependencies:

```vim
:checkhealth
```

To restore the exact pinned plugin versions at any time:

```vim
:Lazy restore
```

---

## Project Structure

```
nvim/
├── init.lua                     # Entry point: bootstraps lazy.nvim, then loads user config
├── lazy-lock.json               # Pinned plugin commits
├── lazyvim.json                 # LazyVim metadata (no extras enabled)
├── .neoconf.json                # lua_ls / neodev settings for editing this config
├── stylua.toml                  # StyLua formatting rules
├── .stylua.toml                 # StyLua formatting rules (legacy duplicate)
├── LICENSE.md
└── lua/
    └── neovim/
        ├── lazy.lua             # lazy.nvim bootstrap and global plugin settings
        ├── config/
        │   ├── init.lua         # Loads keymaps and clipboard modules
        │   ├── keymaps.lua      # Custom keybindings
        │   ├── clipboard.lua    # System clipboard + WSL integration
        │   ├── explorer.lua     # Neo-tree setup (inactive, kept for reference)
        │   └── draft/           # Archived keymap experiments (not loaded)
        └── plugins/
            ├── colorscheme.lua  # Tokyo Night (night, transparent)
            ├── lualine.lua      # Custom statusline theme
            ├── snacks.lua       # Explorer, terminal, UI modules, transparency
            ├── colorpreview.lua # Inline color previews
            └── drafts/          # Archived plugin specs (not loaded)
```

All user modules live under the `neovim` Lua namespace rather than LazyVim's default `config` / `plugins` namespace. Every `.lua` file placed directly in `lua/neovim/plugins/` is imported automatically as a plugin spec; subdirectories without an `init.lua` (such as `drafts/`) are ignored.

---

## Keybindings

The leader key is **`Space`**. All of LazyVim's [default keymaps](https://www.lazyvim.org/keymaps) remain available; the bindings below are additions or overrides defined in `lua/neovim/config/keymaps.lua`. Most are mapped silently so they don't echo commands in the command line.

### Files and Session

| Keys | Mode | Action |
| --- | --- | --- |
| `Ctrl+S` | Normal, Insert | Save the current file and print *"Changes Saved"*. Insert mode returns to Normal. |
| `Ctrl+X` | Normal, Insert | Save and quit (`:wq`). Closes the Snacks explorer first if it is focused. |
| `Ctrl+Q` | Normal, Insert | **Force quit without saving** (`:q!`). Closes the Snacks explorer first if it is focused. |

### Buffers and Windows

| Keys | Mode | Action |
| --- | --- | --- |
| `Tab` | Normal | Next buffer |
| `Ctrl+L` / `Ctrl+→` | Normal | Next buffer |
| `Ctrl+H` / `Ctrl+←` | Normal | Previous buffer |
| `Ctrl+W` | Normal | Close the current buffer (`:bd`) |
| `Alt+←` | Normal | Jump back to the previously focused window (e.g. from the explorer to the editor) |

### Editing

| Keys | Mode | Action |
| --- | --- | --- |
| `Ctrl+Z` | Normal, Insert | Undo (Insert mode stays in Insert) |
| `Ctrl+Y` | Normal | Redo |
| `Ctrl+Y` | Insert | Leave Insert mode |
| `Ctrl+A` | Normal | Select the entire buffer (linewise Visual). Follow with `y` to copy everything to the system clipboard. |
| `Y` | Normal | Yank from the cursor to the end of the line |

### Search and Command Line

| Keys | Mode | Action |
| --- | --- | --- |
| `Alt+F` | Normal, Insert | Start a forward search (`/`) |
| `Ctrl+C` | Normal, Insert | Open the command line (`:`) |

### Overridden Vim Defaults

These bindings intentionally replace built-in behaviour. Keep this in mind if you rely on stock Vim muscle memory:

| Keys | Built-in meaning replaced |
| --- | --- |
| `Ctrl+W` | Window command prefix (`Ctrl+W h/j/k/l`, `Ctrl+W v`, …) |
| `Ctrl+A` / `Ctrl+X` | Increment / decrement number under the cursor |
| `Ctrl+Z` | Suspend Neovim to the shell |
| `Ctrl+C` | Interrupt / leave Insert mode |
| `Ctrl+Q` | Start Visual Block mode (alternative to `Ctrl+V`) |
| `Tab` | Jump forward in the jump list (`Ctrl+I`) |

---

## Clipboard Integration

Defined in `lua/neovim/config/clipboard.lua`.

### All platforms

`clipboard` is set to `unnamedplus`, so every yank, delete, and put goes through the system clipboard. No `"+` register prefix is needed.

### WSL

Neovim running inside WSL cannot reach the Windows clipboard natively, and the naive `clip.exe` approach corrupts non-ASCII text: `clip.exe` interprets its input in the Windows console code page (CP437), so a UTF-8 `É` arrives in Windows as `├⌐`. This configuration installs a custom clipboard provider that fixes both directions:

| Direction | Implementation |
| --- | --- |
| **Copy** (Neovim → Windows) | Text is piped through `iconv -f utf-8 -t utf-16le` into `clip.exe`, which reads UTF-16LE natively. |
| **Paste** (Windows → Neovim) | `powershell.exe` runs `Get-Clipboard -Raw` with `[Console]::OutputEncoding` set to UTF-8, and strips Windows carriage returns (`` `r ``) before returning the text. |

Clipboard caching is disabled so every paste reflects the current Windows clipboard. The result is correct round-tripping of French, German, and other accented or non-Latin text.

**Activation conditions.** The provider is installed only when both of the following hold:

1. `uname -r` contains `microsoft` (i.e. the kernel is a WSL kernel), and
2. `$DISPLAY` is exactly `:0` (the default under WSLg / Windows Terminal).

In any other environment, including native Linux, Neovim's built-in provider detection is used unchanged.

---

## User Interface

### Color scheme

[Tokyo Night](https://github.com/folke/tokyonight.nvim) in the **`night`** variant with **transparency enabled**, so the terminal's background (blur, wallpaper, or solid color) shows through. `habamax` is configured as the fallback during initial plugin installation.

Transparency is enforced beyond the editor area: the Snacks windows, floating windows, tabline, and statusline highlight groups (`SnacksNormal`, `SnacksFloat`, `SnacksBorder`, `NormalFloat`, `TabLine`, `TabLineSel`, `TabLineFill`, `StatusLine`, `StatusLineNC`) have their backgrounds cleared. This is reapplied automatically on every `ColorScheme` event, so switching themes does not reintroduce solid backgrounds.

### Statusline

[lualine.nvim](https://github.com/nvim-lualine/lualine.nvim) with a custom theme (`htx_theme`). Each mode gets a distinct, bold accent on the mode indicator, with black text; the remaining sections are white on a transparent background.

| Mode | Accent |
| --- | --- |
| Normal | Green `#42b00a` |
| Insert | Blue `#049be7` |
| Command | Orange `#e78804` |
| Visual | Pink `#d30ccf` |
| Inactive | Green `#42b00a` |

The statusline is hidden inside the Snacks explorer sidebar.

### File explorer, terminal, and UI modules

Provided by [snacks.nvim](https://github.com/folke/snacks.nvim):

| Module | Configuration |
| --- | --- |
| Explorer | Docked on the **right**, 25 columns wide; shows **hidden** and **git-ignored** files by default. |
| Terminal | Opens as a **floating** window. |
| Indent guides, scope highlighting | Enabled |
| Smooth scrolling | Enabled |
| Word highlighting (LSP references) | Enabled |
| Notifier, input prompts | Enabled |
| Status column | Disabled (Neovim default is used) |

### Color previews

[nvim-colorizer.lua](https://github.com/norcalli/nvim-colorizer.lua) highlights color codes inline in every filetype. CSS and JavaScript additionally preview `rgb(...)` functions; HTML renders previews as foreground color rather than background.

---

## Plugin Management

Configured in `lua/neovim/lazy.lua`:

| Setting | Value | Effect |
| --- | --- | --- |
| `defaults.lazy` | `false` | Custom plugins load at startup unless they declare their own trigger. |
| `defaults.version` | `false` | Track the latest git commit rather than tagged releases. |
| `checker.enabled` | `true` | Check for plugin updates in the background. |
| `checker.notify` | `false` | Do not show update notifications; review via `:Lazy`. |
| Disabled runtime plugins | `gzip`, `tarPlugin`, `tohtml`, `tutor`, `zipPlugin` | Reduces startup time. `matchit`, `matchparen`, and `netrw` remain enabled. |

Because `version = false` tracks the latest commits, `lazy-lock.json` is the source of truth for reproducibility. Commit it after every intentional update.

Open the plugin manager UI:

```vim
:Lazy
```

Update plugins and rewrite `lazy-lock.json`:

```vim
:Lazy update
```

Revert plugins to the commits in `lazy-lock.json`:

```vim
:Lazy restore
```

Manage LSP servers, formatters, and linters:

```vim
:Mason
```

---

## Plugins

The full set, as pinned in `lazy-lock.json`. Plugins marked **custom** are configured in this repository; the rest come from LazyVim's core spec with its defaults.

| Area | Plugins |
| --- | --- |
| Framework | [LazyVim](https://github.com/LazyVim/LazyVim), [lazy.nvim](https://github.com/folke/lazy.nvim) |
| UI | [snacks.nvim](https://github.com/folke/snacks.nvim) (custom), [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim) (custom), [tokyonight.nvim](https://github.com/folke/tokyonight.nvim) (custom), [nvim-colorizer.lua](https://github.com/norcalli/nvim-colorizer.lua) (custom), bufferline.nvim, noice.nvim, nui.nvim, which-key.nvim, mini.icons, catppuccin |
| LSP & tooling | nvim-lspconfig, mason.nvim, mason-lspconfig.nvim, conform.nvim, nvim-lint, lazydev.nvim |
| Completion | blink.cmp, friendly-snippets |
| Syntax | nvim-treesitter, nvim-treesitter-textobjects, nvim-ts-autotag, ts-comments.nvim |
| Editing | flash.nvim, mini.ai, mini.pairs, grug-far.nvim |
| Git | gitsigns.nvim |
| Diagnostics & navigation | trouble.nvim, todo-comments.nvim |
| Sessions | persistence.nvim |
| Libraries | plenary.nvim |

No LazyVim extras are enabled (`lazyvim.json`). Language support can be added through `:LazyExtras`.

---

## Development Tooling

- **StyLua**: Lua files are formatted with 2-space indentation and a 120-column line width (`stylua.toml`).
- **neoconf / lua_ls**: `.neoconf.json` enables neodev library support and the `lua_ls` plugin integration, giving full completion and type information for the Neovim API and installed plugins while editing this configuration.

---

## Customization

**Add a plugin**: create a file in `lua/neovim/plugins/` returning a lazy.nvim spec. It is picked up automatically:

```lua
-- lua/neovim/plugins/example.lua
return {
  "author/plugin.nvim",
  event = "VeryLazy",
  opts = {},
}
```

**Override a LazyVim plugin**: return a spec with the same plugin name and only the options you want to change; lazy.nvim merges it with LazyVim's spec.

**Add a keymap**: append to `lua/neovim/config/keymaps.lua`:

```lua
vim.keymap.set("n", "<leader>x", "<cmd>SomeCommand<CR>", { desc = "Describe it", silent = true })
```

**Add a config module**: create `lua/neovim/config/<name>.lua` and `require` it from `lua/neovim/config/init.lua`.

**Inactive code**: `lua/neovim/plugins/drafts/`, `lua/neovim/config/draft/`, and `lua/neovim/config/explorer.lua` (Neo-tree) are kept for reference and are not loaded. Neo-tree is not installed; enable it via `:LazyExtras` before re-enabling `explorer.lua`.

---

## Known Caveats

- **Keymap load order.** The custom keymaps are registered at startup, while LazyVim applies its own default keymaps later on the `VeryLazy` event. Where the two overlap (notably `Ctrl+H` / `Ctrl+L`, which LazyVim uses for window navigation), LazyVim's binding may take precedence. To guarantee the custom bindings win, load `keymaps.lua` from a `VeryLazy` autocommand, or disable the conflicting LazyVim defaults.
- **`Ctrl+Q` discards changes.** It runs `:q!` without confirmation. Use `Ctrl+X` to save and quit.
- **WSL clipboard detection** depends on `$DISPLAY` being `:0`. If your setup uses a different display (for example a custom X server or an RDP session), adjust the `is_windows_terminal` check in `clipboard.lua`.
- **Duplicate StyLua config.** Both `stylua.toml` and `.stylua.toml` exist; keeping only `stylua.toml` avoids ambiguity.
