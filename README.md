# Mirror Status
- GitHub: https://github.com/BENDER35/sc_survival_win_lin
- GitLab: https://gitlab.com/BENDER_5000/sc_survival_win_lin

This project is mirrored between GitHub and GitLab for backup and accessibility.


Instalador interactivo de **juegos de supervivencia recomendados** para **Windows** y **Linux**, con documentación en **español**, **inglés** y **asturiano (bable)**, espejo automático bidireccional GitHub ⇄ GitLab y release distribuida en ZIP.

[![Mirror GitHub → GitLab](https://github.com/BENDER35/sc_survival_win_lin/actions/workflows/mirror-to-gitlab.yml/badge.svg)](https://github.com/BENDER35/sc_survival_win_lin/actions/workflows/mirror-to-gitlab.yml)
[![Pipeline GitLab → GitHub](https://gitlab.com/BENDER_5000/sc_survival_win_lin/badges/main/pipeline.svg)](https://gitlab.com/BENDER_5000/sc_survival_win_lin/-/pipelines)

- GitHub: <https://github.com/BENDER35/sc_survival_win_lin>
- GitLab: <https://gitlab.com/BENDER_5000/sc_survival_win_lin>

## Principios

- **Solo fuentes legales**: repositorios de tu distribución, Flathub, Steam, Epic y sitios oficiales de proyectos libres.
- **Sin cracks, sin claves, sin repositorios pirata**.
- **Nada se instala sin confirmación**: usa `--dry-run` / `-DryRun` para ver el plan antes de aplicarlo.
- **Idempotente**: volver a ejecutarlo no duplica instalaciones.

## Catálogo

| ID | Juego | Tipo | Linux | Windows |
|----|------|------|-------|---------|
| `rust` | Rust | Steam | Steam (nativo) | Steam URI `252490` |
| `valheim` | Valheim | Steam | Steam (nativo) | Steam URI `892970` |
| `cataclysmdda` | Cataclysm-DDA | Libre | Paquete | Descarga oficial |
| `steam` | Cliente Steam | Lanzador | Gestor de paquetes | winget `Valve.Steam` |
| `epic` | Epic Games Launcher | Lanzador | Gestor de paquetes | winget `EpicGames.EpicGamesLauncher` |

## Inicio rápido

### Linux

```bash
git clone https://github.com/BENDER35/sc_survival_win_lin.git
cd sc_survival_win_lin
chmod +x install_survival.sh
./install_survival.sh --list --lang es
./install_survival.sh --dry-run --install rust,cataclysmdda --lang es
./install_survival.sh --install rust,cataclysmdda --lang es
```

Opciones: `--list`, `--check`, `--install ID[,ID...]`, `--all`, `--dry-run`, `--yes`, `--lang es|en|ast`, `--help`.

### Windows

PowerShell (5.1 o 7+):

```powershell
.\install_survival.ps1 -List -Lang es
.\install_survival.ps1 -All -DryRun -Yes -Lang es
.\install_survival.ps1 -Install rust,valheim,steam -Lang es
```

Opciones: `-List`, `-Check`, `-Install ID[,ID...]`, `-All`, `-DryRun`, `-Yes`, `-Lang es|en|ast`, `-Version`, `-Help`.

> En Windows, el script usa `winget` para los lanzadores y la URI `steam://install/<appid>` para los juegos F2P de Steam. Si falta `winget`, instala **App Installer** desde Microsoft Store.

## Pruebas

```bash
make test          # bash -n + pruebas Linux + pruebas PowerShell (pwsh)
make lint          # shellcheck (si está disponible)
```

La batería de PowerShell (`tests/test_windows.ps1`) se ejecuta con `pwsh` y valida catálogo, simulación, idiomas, parámetros y códigos de salida.

## Espejo bidireccional

| Dirección | Mecanismo | Secreto necesario |
|-----------|-----------|-------------------|
| GitHub → GitLab | GitHub Actions `.github/workflows/mirror-to-gitlab.yml` | `GITLAB_TOKEN` (secreto del repo en GitHub) |
| GitLab → GitHub | GitLab CI `.gitlab-ci.yml` | `GH_TOKEN` (variable CI/CD en GitLab) |

El script `scripts/mirror.sh` empuja ramas y etiquetas **sin `--force`**, rechaza divergencias y evita bucles mediante el marcador `[mirror-skip]`. Modo verificación:

```bash
bash scripts/mirror.sh --to gitlab --verify
bash scripts/mirror.sh --to github --verify
```

## Documentación

- [Guía didáctica (español)](GUIA_DIDACTICA.md)
- [Guía didáctica (inglés)](GUIA_DIDACTICA_EN.md)
- [Guía didáctica (asturiano)](GUIA_DIDACTICA_AST.md)
- [README (inglés)](README_EN.md)
- [README (asturiano)](README_AST.md)
- [Notas de la release](RELEASE_NOTES.md)

## Licencia

MIT. Los juegos y sus servicios pertenecen a sus respectivos autores; este proyecto solo automatiza enlaces e instaladores oficiales.


## Uso en Windows

- **WSL2 (recomendado):** `wsl --install`, después abre Ubuntu y ejecuta los scripts `.sh` como en Linux.
- **PowerShell nativo:** los scripts de espejo tienen versión `.ps1` en `scripts/`:

```powershell
$env:GITLAB_TOKEN = "tu-token-de-gitlab"
.\scripts\mirror-to-gitlab.ps1
$env:GH_TOKEN = "tu-token-de-github"
.\scripts\mirror-to-github.ps1
```

- Si el script principal solo existe en Bash, ejecútalo desde WSL o Git Bash.


## Uso en Android

- **Termux (recomendado):** instala Termux desde F-Droid y ejecuta `pkg update && pkg install git openssh`; después clona el repositorio con `git clone <url>`.
- **Scripts de espejo para Termux:** están en `scripts/` con el sufijo `.termux.sh`:

```bash
export GITLAB_TOKEN="tu-token-de-gitlab"
./scripts/mirror-to-gitlab.termux.sh
export GH_TOKEN="tu-token-de-github"
./scripts/mirror-to-github.termux.sh
```

- Los scripts `.sh` originales también funcionan en Termux. Si alguna herramienta requiere escritorio, usa `proot-distro install ubuntu`.


## Versión Windows (.NET)

El espejo también está implementado en C#/.NET 10 en `dotnet/MirrorNet`:

```powershell
cd dotnet\MirrorNet
dotnet publish -c Release -r win-x64 --self-contained false
$env:GITLAB_TOKEN = "tu-token-de-gitlab"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=gitlab
$env:GH_TOKEN = "tu-token-de-github"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=github
```

Los repositorios de destino ya vienen configurados en `mirror.json`; también puedes indicarlos con `--repo=owner/name.git`.

<!-- PLATAFORMAS:INICIO -->
## Plataformas: Windows · Android (APK) · Termux y espejo GitHub <-> GitLab

| Plataforma | Versión en este repo | Uso |
|---|---|---|
| Linux | Programa principal del repo (`install_survival.sh`) | Ejecuta el programa como indica el README principal |
| Windows | `windows/sc-survival-win-lin.cmd` / `windows/sc-survival-win-lin.ps1`, o el lanzador de raíz: `install_survival.ps1` | `powershell -ExecutionPolicy Bypass -File windows\sc-survival-win-lin.ps1 --list` · `windows\sc-survival-win-lin.cmd` |
| Android (APK) | `android/sc-survival-win-lin.apk` (WebView + puente a Termux) | Instala el APK y pulsa «Ejecutar en Termux» (requiere Termux de F-Droid) |
| Termux | `termux/sc-survival-win-lin.sh` | `bash termux/sc-survival-win-lin.sh --install` · `bash termux/sc-survival-win-lin.sh --list` · `bash termux/sc-survival-win-lin.sh --run 1` |

- **Espejo bidireccional automático:** GitHub: https://github.com/BENDER35/sc_survival_win_lin · GitLab: https://gitlab.com/BENDER_5000/sc_survival_win_lin
- GitLab → GitHub: *push mirror* nativo de GitLab (Settings → Repository → Mirroring) + respaldo `mirror-pull-gitlab.yml`.
- GitHub → GitLab: workflow `mirror-to-gitlab.yml` + `scripts/mirror.sh --to gitlab` (sin `--force`; si diverge, avisa).
- Verificar sin escribir: `bash scripts/mirror.sh --to gitlab --verify` y `bash scripts/mirror.sh --to github --verify`.
- Detalle completo y comandos de compilación: [`PLATAFORMAS.md`](PLATAFORMAS.md).
<!-- PLATAFORMAS:FIN -->
