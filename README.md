# alias-terminal-linux-en-windows

Use Windows with the commands your fingers already know.

`kill chrome` instead of `taskkill /f /im chrome.exe`, `rm -rf build` instead of `rmdir /s /q build`, `tail -f app.log` instead of a PowerShell one-liner.

This is not a Linux emulation layer (for that there is WSL). Each alias is a small `.bat` file that runs the Windows command you would have to look up. Because they are plain `.bat` files in the PATH, they work everywhere:

- **cmd**
- **PowerShell** (5.1 and 7)
- **Win+R**
- **The File Explorer address bar**: type `vsc` or `wtc` while browsing a folder to open it in VS Code or Windows Terminal.

## Install

Clone or download the repo, then run this from its folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Open a new terminal and you are done. You don't need administrator rights or a reboot.

What it does:

1. Copies the `.bat` files and `profile.ps1` to `%LOCALAPPDATA%\alias-linux`.
2. Adds that folder to your **user** PATH. System32 and the system PATH are left alone.
3. Adds one line to your PowerShell profiles that loads `profile.ps1` (see [PowerShell](#powershell)).
4. Warns you if another command with the same name runs instead of the alias, for example an old copy in System32.

Run it again after a `git pull` to update the installed files.

### Uninstall

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Uninstall
```

### Upgrading from the old System32 install

Older versions of this README said to copy the files to System32. Those copies come first in the PATH, so they would hide the new ones. `install.ps1` lists any it finds and prints the command to delete them. That command needs an administrator terminal.

## Aliases

### Files

| Alias | Runs | Supported options |
| -- | -- | -- |
| `ls` | `dir` | `-a` shows hidden files (`-l` and other options are accepted and ignored) |
| `ll` | `dir /a` | |
| `cat` | `type` | several files; without files it reads from the pipe |
| `cp` | `copy` / `xcopy` | `-r` to copy folders. Like Linux, copying into an existing folder puts it inside |
| `mv` | `move` | `-f` is accepted and ignored |
| `rm` | `del` / `rmdir` | `-r` to delete folders, `-f` is accepted. It refuses to delete a drive root |
| `touch` | | creates the file, or updates its date if it exists (it never empties it) |
| `head` | PowerShell `Get-Content` | `-n 20` or `-20` (10 by default); without a file it reads from the pipe |
| `tail` | PowerShell `Get-Content` | `-n 20` or `-20`, `-f` to follow the file as it grows |
| `grep` | `findstr` | `-i` ignore case, `-v` invert, `-n` line numbers, `-l` only file names, `-r` recursive, `-E` regex. Without files it reads from the pipe: `dir \| grep txt` |
| `unzip` | `tar -xf` | `-d folder`. Also extracts tar and tar.gz |
| `wget` | `curl` | `wget URL` saves with the remote name, `wget -O file URL` |
| `pwd` | `cd` | |
| `which` | `where` | |

Paths with `/` work too (`ls src/components`, `rm -r build/out`).

### Processes and system

| Alias | Runs |
| -- | -- |
| `kill` | `taskkill /f`. Takes a PID (`kill 1234`) or a name (`kill chrome`, kills every instance). `-9` is accepted |
| `killall` | same as `kill` |
| `top` | Task Manager |
| `df` | used and free space on each drive |
| `env` | lists the environment variables |
| `envedit` | opens the Windows environment variables editor |
| `ifconfig` | `ipconfig` |
| `history` | command history of the current cmd window |
| `up` | `winget upgrade --all` |

### Development

| Alias | Does |
| -- | -- |
| `ports` | listening ports with their PID and process name. `ports 3000` shows only that port |
| `killport` | `killport 3000` kills whatever is listening on port 3000 |
| `myip` | your public IP (asks ifconfig.me) |
| `vsc` | opens VS Code in the current folder (or `vsc file`) |
| `np` / `nano` | opens Notepad++ |
| `csx` | runs a C# script with `csharprepl`. Give it a `.cs` file and it is copied to `.csx` first |
| `run` | runs a command in a new `cmd` |

### Windows shortcuts

| Alias | Opens |
| -- | -- |
| `open` / `e` | the file, folder or URL with its default app. With nothing it opens the current folder in Explorer |
| `wtc` | Windows Terminal in the current folder |
| `ps` | PowerShell, in the current folder or in `ps folder` |
| `hosts` | the `hosts` file in Notepad, as administrator |
| `tmp` | the temp folder |
| `dl` | the Downloads folder |
| `pap` | the Recycle Bin |
| `clear` | clears the console |

## PowerShell

PowerShell has its own aliases called `ls`, `rm`, `cp`, `mv`, `kill`, `curl` and `wget`. They take priority over anything in the PATH, so `ls -la` or `kill chrome` would fail there. `profile.ps1` removes those aliases, so PowerShell runs the same commands as cmd.

To keep the PowerShell version of one of them, delete its name from the list in `%LOCALAPPDATA%\alias-linux\profile.ps1`.

Some names are left as they are because the PowerShell version already works the way you expect: `cat`, `pwd`, `ps` (in PowerShell it lists processes), `history`, `clear`.

If PowerShell 5.1 shows an error about scripts being disabled when it starts, allow local scripts for your user:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

## Add your own

Create a `.bat` file in the repo folder and run `install.ps1` again. The basic template is:

```bat
@echo off
the-windows-command %*
```

`%*` passes along every argument you typed. Use `start "" program` for GUI apps, so the terminal doesn't wait for them to close.

## Troubleshooting

- **The alias isn't found**: open a new terminal. Terminals that were already open keep the old PATH.
- **Another program runs instead**: something earlier in the PATH has the same name, for example the Linux tools from Git (`C:\Program Files\Git\usr\bin`). `install.ps1` lists these, and `which ls` shows which one wins.
- **The Explorer address bar doesn't see a new alias**: Explorer picks up the PATH change by itself after the install. If it doesn't, restart Explorer or sign out and back in.
- **Your own `.bat` script stops after using an alias**: inside a `.bat` file, use `call ls` instead of `ls`. Without `call`, cmd jumps to the alias and never comes back to your script. Typing the aliases in the terminal is not affected.
