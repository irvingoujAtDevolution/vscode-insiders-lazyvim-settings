# VS Code LazyVim Settings

This is a portable snapshot of my VS Code Insiders setup, focused on the LazyVim-style VSCodeVim keymap, WhichKey menu, and extension list.

## Included

- `settings.json`: VS Code settings, including `vim.*` and `whichkey.*`.
- `keybindings.json`: custom keyboard shortcuts, including LazyVim-style pane, explorer, terminal, and chat navigation.
- `extensions.txt`: extension IDs to install on a new VS Code profile.
- `extensions.lock.txt`: extension versions from the source VS Code Insiders profile.
- `scripts/install.ps1`: copies the settings and installs extensions.

The repo intentionally excludes VS Code cache, history, workspace storage, logs, and extension global storage.

## Install With PowerShell

From the repo root:

```powershell
pwsh .\scripts\install.ps1 -Product stable
```

For VS Code Insiders:

```powershell
pwsh .\scripts\install.ps1 -Product insiders
```

For VSCodium:

```powershell
pwsh .\scripts\install.ps1 -Product codium
```

If the `code`, `code-insiders`, or `codium` command is not on `PATH`, pass the CLI explicitly:

```powershell
pwsh .\scripts\install.ps1 -Product insiders -Cli "C:\Program Files\Microsoft VS Code Insiders\bin\code-insiders.cmd"
```

The script backs up existing `settings.json` and `keybindings.json` in the target profile before copying these files.

## Manual Install

Copy `settings.json` and `keybindings.json` into the VS Code user directory.

Windows:

```text
%APPDATA%\Code\User
%APPDATA%\Code - Insiders\User
%APPDATA%\VSCodium\User
```

macOS:

```text
~/Library/Application Support/Code/User
~/Library/Application Support/Code - Insiders/User
~/Library/Application Support/VSCodium/User
```

Linux:

```text
~/.config/Code/User
~/.config/Code - Insiders/User
~/.config/VSCodium/User
```

Install extensions:

```powershell
Get-Content .\extensions.txt | ForEach-Object { code --install-extension $_ }
```

Use `code-insiders` instead of `code` for VS Code Insiders.

## Local Tools

This setup expects these tools if you use the matching shortcuts/settings:

- VSCodeVim extension for Vim emulation.
- WhichKey extension for the leader key menu.
- `lazygit` for `<leader>gg`.
- Nushell at `C:\Program Files\nu\nu.exe` if you keep the included terminal profile.

`settings.json` also contains a machine-local Python interpreter path. Change or remove `python.defaultInterpreterPath` on other machines.
