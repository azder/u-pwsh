# u-pwsh

```text
- U wot?
- I pwsh
- Rly?
- Yah :(
```

Personal PowerShell utilities and bash-style shims. Every `u-<name>` function
automatically gets a `/<name>` alias.

## Install / Update

```powershell
irm https://raw.githubusercontent.com/azder/u-pwsh/trunk/install.ps1 | iex
```

Re-running the command updates `u-pwsh` in place and automatically backs up any
existing installation to `u-pwsh.<timestamp>.backup` inside your PowerShell
profile directory.

## Commands

Run `/help` (or `u-help`) in any session to list all loaded functions and
signatures.

| Command                                                  | Alias           | Description                                                       |
|:---------------------------------------------------------|:----------------|:------------------------------------------------------------------|
| `u-help`                                                 | `/help`         | List all loaded commands and their arguments                      |
| `u-uwu`                                                  | `/uwu`          | Print the `u-pwsh` installation directory                         |
| `u-find`                                                 | `/find`         | Search files recursively (current dir, `$path`, or `-All` drives) |
| `which`, `touch`, `grep`, `tail`, `head`, `export`, `df` | `/...`, `u-...` | Lightweight Bash-style shims for PowerShell                       |

## Layout

```text
src/
├── index.ps1          # Entry point, /help, and auto-alias engine
└── lib/
    ├── 01-bash.ps1    # Unix-like command shims
    ├── 02-helpers.ps1 # General utilities (/uwu, /find)
    └── 03-git.ps1     # Git shortcuts
```
