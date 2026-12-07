# sc_survival_win_lin

Instalador interactivu de **xuegos de supervivencia recomendados** pa **Windows** y **Linux**, con documentación en **español**, **inglés** y **asturianu (bable)**, espeyu automáticu bidireicional GitHub ⇄ GitLab y una release en ZIP.

[![Espeyu GitHub → GitLab](https://github.com/BENDER35/sc_survival_win_lin/actions/workflows/mirror-to-gitlab.yml/badge.svg)](https://github.com/BENDER35/sc_survival_win_lin/actions/workflows/mirror-to-gitlab.yml)
[![Pipeline GitLab → GitHub](https://gitlab.com/BENDER_5000/sc_survival_win_lin/badges/main/pipeline.svg)](https://gitlab.com/BENDER_5000/sc_survival_win_lin/-/pipelines)

- GitHub: <https://github.com/BENDER35/sc_survival_win_lin>
- GitLab: <https://gitlab.com/BENDER_5000/sc_survival_win_lin>

## Principios

- **Namás fontes llexítimes**: repositorios de la distro, Flathub, Steam, Epic y webs oficiales de proyeutos llibres.
- **Nun s'usen cracks nin claves nin repositorios pirata**.
- **Nada s'instala ensin confirmación**: usa `--dry-run` / `-DryRun` pa ver el plan primero.
- **Idempotente**: executalu otra vuelta nun duplica les instalaciones.

## Catálogu

| ID | Xuegu | Tipu | Linux | Windows |
|----|------|------|-------|---------|
| `rust` | Rust | Steam | Steam (nativu) | Steam URI `252490` |
| `valheim` | Valheim | Steam | Steam (nativu) | Steam URI `892970` |
| `cataclysmdda` | Cataclysm-DDA | Llibre | Paquete | Descarga oficial |
| `steam` | Cliente Steam | Lanzador | Xestor de paquetes | winget `Valve.Steam` |
| `epic` | Epic Games Launcher | Lanzador | Xestor de paquetes | winget `EpicGames.EpicGamesLauncher` |

## Entamu rápido

### Linux

```bash
git clone https://github.com/BENDER35/sc_survival_win_lin.git
cd sc_survival_win_lin
chmod +x install_survival.sh
./install_survival.sh --list --lang ast
./install_survival.sh --dry-run --install rust,cataclysmdda --lang ast
./install_survival.sh --install rust,cataclysmdda --lang ast
```

Opciones: `--list`, `--check`, `--install ID[,ID...]`, `--all`, `--dry-run`, `--yes`, `--lang es|en|ast`, `--help`.

### Windows

PowerShell (5.1 o 7+):

```powershell
.\install_survival.ps1 -List -Lang ast
.\install_survival.ps1 -All -DryRun -Yes -Lang ast
.\install_survival.ps1 -Install rust,valheim,steam -Lang ast
```

Opciones: `-List`, `-Check`, `-Install ID[,ID...]`, `-All`, `-DryRun`, `-Yes`, `-Lang es|en|ast`, `-Version`, `-Help`.

> En Windows el script usa `winget` pa los lanzadores y la URI `steam://install/<appid>` pa los xuegos gratis de Steam. Si nun hai `winget`, instala **App Installer** dende Microsoft Store.

## Pruebes

```bash
make test          # bash -n + pruebes Linux + pruebes PowerShell (pwsh)
make lint          # shellcheck (si tá disponible)
```

La batería de PowerShell (`tests/test_windows.ps1`) executase con `pwsh` y comprueba el catálogu, la simulación, los idiomes, los parámetros y los códigos de salida.

## Espeyu bidireicional

| Direición | Mecanismu | Secretu necesariu |
|-----------|-----------|-------------------|
| GitHub → GitLab | GitHub Actions `.github/workflows/mirror-to-gitlab.yml` | `GITLAB_TOKEN` (secretu del repositoriu en GitHub) |
| GitLab → GitHub | GitLab CI `.gitlab-ci.yml` | `GH_TOKEN` (variable CI/CD en GitLab) |

`scripts/mirror.sh` empuja rames y etiquetes **sin `--force`**, refuga divergencies y evita bucles col marcador `[mirror-skip]`. Modu verificación:

```bash
bash scripts/mirror.sh --to gitlab --verify
bash scripts/mirror.sh --to github --verify
```

## Documentación

- [Guía didáctica (español)](GUIA_DIDACTICA.md)
- [Guía didáctica (inglés)](GUIA_DIDACTICA_EN.md)
- [Guía didáctica (asturianu)](GUIA_DIDACTICA_AST.md)
- [README (español)](README.md)
- [README (inglés)](README_EN.md)
- [Notes de la release](RELEASE_NOTES.md)

## Llicencia

MIT. Los xuegos y servicios pertenecen a los sos autores; esti proyeutu namás automatiza enllaces ya instaladores oficiales.


## Usu en Windows

- **WSL2 (recomendáu):** executar `wsl --install`, abrir Ubuntu y executar los scripts `.sh` como en Linux.
- **PowerShell nativu:** los scripts d’espeyu tienen versión `.ps1` en `scripts/`:

```powershell
$env:GITLAB_TOKEN = "el-to-token-de-gitlab"
.\scripts\mirror-to-gitlab.ps1
$env:GH_TOKEN = "el-to-token-de-github"
.\scripts\mirror-to-github.ps1
```

- Si’l script principal ye solo Bash, executalu dende WSL o Git Bash.


## Usu n'Android

- **Termux (recomendáu):** instala Termux dende F-Droid y executa `pkg update && pkg install git openssh`; dempués clona’l repositoriu con `git clone <url>`.
- **Scripts d’espeyu pa Termux:** tan en `scripts/` col sufixu `.termux.sh`:

```bash
export GITLAB_TOKEN="el-to-token-de-gitlab"
./scripts/mirror-to-gitlab.termux.sh
export GH_TOKEN="el-to-token-de-github"
./scripts/mirror-to-github.termux.sh
```

- Los scripts `.sh` orixinales tamién funcionen en Termux. Si una ferramienta rique escritoriu, usa `proot-distro install ubuntu`.


## Versión de Windows (.NET)

L’espeyu tamién ta implementáu en C#/.NET 10 en `dotnet/MirrorNet`:

```powershell
cd dotnet\MirrorNet
dotnet publish -c Release -r win-x64 --self-contained false
$env:GITLAB_TOKEN = "el-to-token-de-gitlab"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=gitlab
$env:GH_TOKEN = "el-to-token-de-github"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=github
```

Los repositorios de destino vienen configuraos en `mirror.json`; tamién puedes indicar `--repo=owner/name.git`.
