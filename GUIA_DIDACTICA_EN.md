# Tutorial — survival installer (Windows and Linux)

This guide explains **what every step does**, not only which command to paste. Also available in [Spanish](GUIA_DIDACTICA.md) and [Asturian](GUIA_DIDACTICA_AST.md).

## 0. Before you start

- The project installs **free or open-source games** from official sources.
- It never asks for keys, cracks or disabling your antivirus.
- Steam free-to-play games need a **free Steam account**.
- Admin/sudo rights are only needed to install packages.

**Concepts you will learn:** package manager, `winget`, Steam URI, dry run, interactive confirmation and a bidirectional Git mirror.

## 1. Get the code

```bash
git clone https://github.com/BENDER35/sc_survival_win_lin.git
cd sc_survival_win_lin
```

No git? Download the ZIP from the *Releases* tab.

## 2. Browse the catalog (without installing anything)

```bash
chmod +x install_survival.sh
./install_survival.sh --list --lang en
```

You will see a table with `ID`, `NAME`, `TYPE` and `NOTE`. The **ID** is what you pass to install, e.g. `cs2` or `xonotic`.

Check the environment too:

```bash
./install_survival.sh --check --lang en
```

It reports the detected package manager (`apt`, `dnf`, `pacman`, `zypper`) and whether `sudo`, `flatpak` and `Steam` are available.

## 3. Dry run

Always **simulate before changing the system**:

```bash
./install_survival.sh --dry-run --install rust,cataclysmdda --lang en
```

Example output:

```text
DRY RUN (--dry-run): no changes will be made.
  $ apt-get install -y cataclysm-dda
  $ steam "steam://install/252490"
```

The `$` prefix marks a command that was **not executed**. When you agree with the plan, remove `--dry-run`.

## 4. Install on Linux

```bash
./install_survival.sh --install rust,valheim,cataclysmdda --lang en
```

The script:

1. Detects your distribution and package manager.
2. Prints the plan and asks for confirmation (`y` / `n`).
3. Installs native packages with `sudo apt/dnf/pacman/zypper`.
4. Falls back to Flatpak from Flathub when no native package exists.
5. Opens `steam://install/<appid>` for Steam games when Steam is installed.
6. Writes a log to `/tmp/survival_installer_linux.log`.

Install the whole catalog:

```bash
./install_survival.sh --all --yes --lang en
```

`--yes` answers automatically. Only use it after reviewing the dry run.

### Game notes

- **Rust (252490)**: Multiplayer survival.
- **Valheim (892970)**: Survival and crafting.
- **Cataclysm-DDA**: Post-apocalyptic survival, open source. Installed from your repository or Flatpak.

## 5. Install on Windows

Open **PowerShell** (admin is not required to list; winget may request elevation).

If PowerShell blocks local scripts, allow only local/remote-signed ones:

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

Then:

```powershell
cd .\sc_survival_win_lin
.\install_survival.ps1 -List -Lang en
.\install_survival.ps1 -All -DryRun -Yes -Lang en
.\install_survival.ps1 -Install rust,valheim,steam -Lang en
```

On Windows the script:

1. Checks for `winget` (`Get-Command winget`).
2. Installs launchers with `winget install --id ... --exact --accept-package-agreements`.
3. Opens `steam://install/252490` (Rust), `steam://install/892970` (Valheim) if Steam is installed.
4. Opens official sites of open-source games so you can download their installer.
5. Saves a log in `%TEMP%\survival_installer_windows.log`.

> If `winget` is missing, install **App Installer** from the Microsoft Store and run the script again.

**Cross-platform test:** you can run the Windows version on Linux with `pwsh -File install_survival.ps1 -All -DryRun -Yes`. Dry run never calls `winget` or opens windows, so it verifies the script without a Windows machine.

## 6. Reading the output

| Message | Meaning | Action |
|---------|---------|--------|
| `OK` | Tool detected | None |
| `NO` | Tool missing | Install Steam / App Installer |
| `WARNING` | Step not completed (missing Steam, package unavailable) | Follow the displayed link |
| `Error` | Invalid ID or installer failure | Check the log and retry |

Exit codes: `0` success, `1` error, `2` bad arguments.

## 7. Troubleshooting

- **«Permission denied» on Linux:** run `chmod +x install_survival.sh`.
- **«No known package»:** use the official link shown by the script or install Flatpak.
- **Steam does not start the download:** launch Steam first and check URI registration (reinstalling Steam usually fixes it).
- **winget not found:** Microsoft Store → *App Installer*.
- **PowerShell blocks the script:** use `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` or `powershell -ExecutionPolicy Bypass -File .\install_survival.ps1`.
- **Mirror does not push:** check `GITLAB_TOKEN` (GitHub) and `GH_TOKEN` (GitLab) secrets and protected branches.

## 8. Uninstall

Use your usual package manager/store:

```bash
sudo apt remove cataclysm-dda          # Debian/Ubuntu example
```

```powershell
winget uninstall --id Valve.Steam
```

In Steam: *Library → right-click game → Manage → Uninstall*.

## 9. Bidirectional mirror (GitHub ⇄ GitLab)

1. GitHub → GitLab: every `push` triggers the `mirror-to-gitlab.yml` GitHub Action using `GITLAB_TOKEN`.
2. GitLab → GitHub: every `push` triggers the `mirror_to_github` job in `.gitlab-ci.yml` using `GH_TOKEN`.
3. `scripts/mirror.sh` compares SHAs before pushing: if a branch diverged it **refuses force-push** and warns.
4. Commits containing `[mirror-skip]` are not replicated, preventing loops.

Manual verification:

```bash
bash scripts/mirror.sh --to gitlab --verify
bash scripts/mirror.sh --to github --verify
```

## 10. Exercises

1. Dry-run installing only `rust` in English and compare it with the Asturian output.
2. Add a free game to both catalogs with its ID and official URL.
3. Create a commit with `[mirror-skip]` in the message and check it is not replicated.
4. Run `make test` and explain what each test validates.


## Appendix: Windows

1. Install WSL2 with `wsl --install` and work from the Ubuntu distribution.
2. To sync mirrors from PowerShell, set `GITLAB_TOKEN` or `GH_TOKEN` and run the corresponding `.ps1` in `scripts/`.
3. Verify with `git status` and `git ls-remote` on both platforms.


## Appendix: Android

1. Install Termux from F-Droid (not Google Play) and run `pkg update && pkg install git openssh`.
2. Clone the repository: `git clone <url> && cd <repo>`.
3. To sync mirrors from your phone, set `GITLAB_TOKEN` or `GH_TOKEN` and run `scripts/mirror-to-gitlab.termux.sh` or `scripts/mirror-to-github.termux.sh`.
4. Verify with `git status`, `git ls-remote` and by checking the changes on the other platform.


## Appendix: Windows (.NET) version

1. Install the .NET 10 SDK and open PowerShell in `dotnet/MirrorNet`.
2. Publish with `dotnet publish -c Release -r win-x64 --self-contained false`.
3. Set `GITLAB_TOKEN` or `GH_TOKEN` and run `MirrorNet.exe --to=gitlab` or `--to=github`.
4. The program checks every `git` exit code and reports failures.
