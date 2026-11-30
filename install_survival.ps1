<#
.SYNOPSIS
    Instalador interactivo de juegos de supervivencia recomendados para Windows.
.DESCRIPTION
    Instala lanzadores oficiales con winget (Steam, Epic, EA) y abre las URL de
    instalacion de juegos F2P de Steam. Los juegos de codigo abierto se ofrecen
    mediante enlaces oficiales. Sin cracks, sin claves, sin fuentes pirata.
    Es compatible con Windows PowerShell 5.1 y PowerShell 7+.
    En modo -DryRun funciona tambien en Linux/macOS para poder probarlo.
.EXAMPLE
    .\install_survival.ps1 -List -Lang es
.EXAMPLE
    .\install_survival.ps1 -Install cs2,tf2,xonotic -Lang es
.EXAMPLE
    .\install_survival.ps1 -All -DryRun -Yes -Lang en
#>
[CmdletBinding()]
param(
    [string[]]$Install,
    [switch]$List,
    [switch]$All,
    [switch]$DryRun,
    [switch]$Yes,
    [ValidateSet('es', 'en', 'ast')][string]$Lang = 'es',
    [string]$LogPath,
    [switch]$Check,
    [switch]$Version,
    [switch]$Help
)

$ErrorActionPreference = 'Stop'
$ScriptVersion = '1.0.0'
$IsWindowsOS = $env:OS -eq 'Windows_NT' -or [System.Runtime.InteropServices.RuntimeInformation]::IsOSPlatform([System.Runtime.InteropServices.OSPlatform]::Windows)
if ([string]::IsNullOrWhiteSpace($LogPath)) {
    $LogPath = Join-Path ([System.IO.Path]::GetTempPath()) 'survival_installer_windows.log'
}

# ---------------------------------------------------------------------------
# Textos en espanol / ingles / asturiano (bable)
# ---------------------------------------------------------------------------
$T = @{
    es = @{
        title = "Instalador de juegos de supervivencia recomendados para Windows v$ScriptVersion"
        legal = "Solo fuentes legales: winget, tiendas oficiales y proyectos de codigo abierto. Sin cracks ni claves."
        usage = "Uso:
  .\\install_survival.ps1 -List [-Lang es|en|ast]
  .\\install_survival.ps1 -Check
  .\\install_survival.ps1 -Install cs2,tf2,xonotic [-DryRun] [-Yes]
  .\\install_survival.ps1 -All [-DryRun] [-Yes]
  .\\install_survival.ps1 -Help"
        list = "Catalogo de juegos disponibles:"
        hdrId = "ID"; hdrName = "NOMBRE"; hdrKind = "TIPO"; hdrNote = "NOTA"
        kindSteam = "Steam"; kindLauncher = "Lanzador winget"; kindLink = "Web oficial"
        detected = "Entorno detectado:"
        os = "Sistema"; winget = "winget disponible"; steam = "Steam disponible"; dry = "Simulacion"
        dryRun = "MODO SIMULACION (-DryRun): no se hara ningun cambio."
        plan = "Plan de instalacion:"
        confirm = "Continuar? [s/N] "
        cancel = "Operacion cancelada. No se ha instalado nada."
        installWinget = "Instalar con winget: {0}"
        installSteam = "Abrir Steam e instalar la aplicacion {0} ({1})"
        openLink = "Abrir enlace oficial: {0}"
        steamMissing = "Steam no esta instalado. Instalalo desde https://store.steampowered.com/about/ y vuelve a ejecutar el script para: {0}"
        wingetMissing = "winget no esta disponible. Instala 'App Installer' desde Microsoft Store e inténtalo de nuevo."
        winOnly = "Esta accion requiere Windows; ejecuta -List o -DryRun para ver el catalogo."
        checkTitle = "Comprobacion del entorno"
        done = "Proceso terminado. Registro: {0}"
        unknown = "ID desconocido: {0} (usa -List para ver los IDs validos)"
        noAction = "No has indicado ninguna accion. Usa -Help."
        error = "Error: {0}"; errorLabel = "Error"
        yesFlag = "Confirmacion automatica activada (-Yes)."
        langFlag = "Idioma: {0}"
        bye = "¡A jugar!"
        warning = "AVISO"
        ok = "OK"
        help = "Escribe get-help .\install_survival.ps1 -Detailed para ver todos los parametros."
    }
    en = @{
        title = "Recommended survival installer for Windows v$ScriptVersion"
        legal = "Legal sources only: winget, official stores and open-source projects. No cracks or keys."
        usage = "Usage:
  .\\install_survival.ps1 -List [-Lang es|en|ast]
  .\\install_survival.ps1 -Check
  .\\install_survival.ps1 -Install cs2,tf2,xonotic [-DryRun] [-Yes]
  .\\install_survival.ps1 -All [-DryRun] [-Yes]
  .\\install_survival.ps1 -Help"
        list = "Available game catalog:"
        hdrId = "ID"; hdrName = "NAME"; hdrKind = "TYPE"; hdrNote = "NOTE"
        kindSteam = "Steam"; kindLauncher = "winget launcher"; kindLink = "Official site"
        detected = "Detected environment:"
        os = "OS"; winget = "winget available"; steam = "Steam available"; dry = "Simulation"
        dryRun = "DRY RUN (-DryRun): no changes will be made."
        plan = "Installation plan:"
        confirm = "Continue? [y/N] "
        cancel = "Cancelled. Nothing was installed."
        installWinget = "Install with winget: {0}"
        installSteam = "Open Steam and install app {0} ({1})"
        openLink = "Open official link: {0}"
        steamMissing = "Steam is not installed. Get it at https://store.steampowered.com/about/ and re-run the script for: {0}"
        wingetMissing = "winget is not available. Install 'App Installer' from the Microsoft Store and try again."
        winOnly = "This action requires Windows; use -List or -DryRun to see the catalog."
        checkTitle = "Environment check"
        done = "Finished. Log file: {0}"
        unknown = "Unknown ID: {0} (use -List to see valid IDs)"
        noAction = "No action requested. Use -Help."
        error = "Error: {0}"; errorLabel = "Error"
        yesFlag = "Automatic confirmation enabled (-Yes)."
        langFlag = "Language: {0}"
        bye = "Have fun!"
        warning = "WARNING"
        ok = "OK"
        help = "Type get-help .\install_survival.ps1 -Detailed for all parameters."
    }
    ast = @{
        title = "Instalador de xuegos de supervivencia recomendados pa Windows v$ScriptVersion"
        legal = "Namás fontes llexítimes: winget, tiendes oficiales y proyeutos de códigu abiertu. Nun s'usen cracks nin claves."
        usage = "Usu:
  .\\install_survival.ps1 -List [-Lang es|en|ast]
  .\\install_survival.ps1 -Check
  .\\install_survival.ps1 -Install cs2,tf2,xonotic [-DryRun] [-Yes]
  .\\install_survival.ps1 -All [-DryRun] [-Yes]
  .\\install_survival.ps1 -Help"
        list = "Catálogu de xuegos disponibles:"
        hdrId = "ID"; hdrName = "NOME"; hdrKind = "TIPU"; hdrNote = "NOTA"
        kindSteam = "Steam (gratis)"; kindLauncher = "Lanzador winget"; kindLink = "Web oficial"
        detected = "Entornu detectáu:"
        os = "Sistema"; winget = "winget disponible"; steam = "Steam disponible"; dry = "Simulación"
        dryRun = "MODO SIMULACIÓN (-DryRun): nun se van facer cambeos."
        plan = "Plan d'instalación:"
        confirm = "¿Siguir? [s/N] "
        cancel = "Operación cancelada. Nun s'instaló nada."
        installWinget = "Instalar con winget: {0}"
        installSteam = "Abrir Steam ya instalar l'aplicación {0} ({1})"
        openLink = "Abrir enllaz oficial: {0}"
        steamMissing = "Steam nun tá instaláu. Instálalu dende https://store.steampowered.com/about/ y vuelve a executar el script pa: {0}"
        wingetMissing = "winget nun tá disponible. Instala 'App Installer' dende Microsoft Store y vuelve a intentar."
        winOnly = "Esta aición rique Windows; usa -List o -DryRun pa ver el catálogu."
        checkTitle = "Comprobación del entornu"
        done = "Procesu termináu. Rexistru: {0}"
        unknown = "ID desconocíu: {0} (usa -List pa ver los IDs válidos)"
        noAction = "Nun indicasti nenguna aición. Usa -Help."
        error = "Error: {0}"; errorLabel = "Error"
        yesFlag = "Confirmación automática activada (-Yes)."
        langFlag = "Idioma: {0}"
        bye = "¡A xugar!"
        warning = "AVISU"
        ok = "OK"
        help = "Escribe get-help .\install_survival.ps1 -Detailed pa ver tolos parámetros."
    }
}

function L([string]$key) {
    if ($T.ContainsKey($Lang) -and $T[$Lang].ContainsKey($key)) { return $T[$Lang][$key] }
    if ($T['es'].ContainsKey($key)) { return $T['es'][$key] }
    return $key
}

function Say([string]$text) { Write-Host $text }
function Log-Line([string]$text) {
    $line = '[{0}] {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $text
    Add-Content -LiteralPath $LogPath -Value $line -ErrorAction SilentlyContinue
}
function Say-Log([string]$text) { Say $text; Log-Line $text }
function Warn([string]$text) {
    $line = '{0}: {1}' -f (L 'warning'), $text
    Say $line
    Log-Line $line
    $script:Warnings++
}

# Id | Nombre | Tipo | SteamApp | WingetId | URL | Nota
$Catalog = @(
    [pscustomobject]@{ Id='rust'; Name='Rust'; Kind='steam'; SteamApp='252490'; WingetId=''; Url='https://store.steampowered.com/app/252490/'; Note='Supervivencia multijugador' }
    [pscustomobject]@{ Id='valheim'; Name='Valheim'; Kind='steam'; SteamApp='892970'; WingetId=''; Url='https://store.steampowered.com/app/892970/'; Note='Supervivencia y construcción' }
    [pscustomobject]@{ Id='cataclysmdda'; Name='Cataclysm-DDA'; Kind='link'; SteamApp=''; WingetId=''; Url='https://cataclysmdda.org/'; Note='Supervivencia postapocalíptica, libre' }
    [pscustomobject]@{ Id='steam'; Name='Cliente Steam'; Kind='launcher'; SteamApp=''; WingetId='Valve.Steam'; Url='https://store.steampowered.com/about/'; Note='Lanzador oficial, necesario para los juegos de Steam' }
    [pscustomobject]@{ Id='epic'; Name='Epic Games Launcher'; Kind='launcher'; SteamApp=''; WingetId='EpicGames.EpicGamesLauncher'; Url='https://store.epicgames.com/'; Note='Tienda oficial de Epic Games' }
)

$Warnings = 0
$WingetPath = $null
$SteamFound = $false

function Test-Tool([string]$name) { return [bool](Get-Command $name -ErrorAction SilentlyContinue) }

function Detect-Environment {
    $script:WingetPath = Get-Command winget -ErrorAction SilentlyContinue
    $script:SteamFound = $false
    if ($IsWindowsOS) {
        $steamRoots = @()
        if ($env:ProgramFiles) { $steamRoots += Join-Path $env:ProgramFiles 'Steam' }
        if (${env:ProgramFiles(x86)}) { $steamRoots += Join-Path ${env:ProgramFiles(x86)} 'Steam' }
        if ($env:LOCALAPPDATA) { $steamRoots += Join-Path $env:LOCALAPPDATA 'Programs\Steam' }
        foreach ($root in $steamRoots) {
            if (Test-Path (Join-Path $root 'steam.exe')) {
                $script:SteamFound = $true
                break
            }
        }
    }
}

function Show-Environment {
    Say (L 'detected')
    Say '----------------------------------------'
    Say ('{0}: {1}' -f (L 'os'), $(if ($IsWindowsOS) { 'Windows' } else { [System.Runtime.InteropServices.RuntimeInformation]::OSDescription }))
    Say ('{0}: {1}' -f (L 'winget'), $(if ($script:WingetPath) { (L 'ok') } else { 'NO' }))
    Say ('{0}: {1}' -f (L 'steam'), $(if ($script:SteamFound) { (L 'ok') } else { 'NO' }))
    Say ('{0}: {1}' -f (L 'dry'), $(if ($DryRun) { 'YES' } else { 'NO' }))
    Say ("log: $LogPath")
    Say '----------------------------------------'
}

function Show-Catalog {
    $kindKey = @{ steam='kindSteam'; launcher='kindLauncher'; link='kindLink' }
    $rows = foreach ($g in $Catalog) {
        [pscustomobject]@{
            (L 'hdrId') = $g.Id
            (L 'hdrName') = $g.Name
            (L 'hdrKind') = L $kindKey[$g.Kind]
            (L 'hdrNote') = $g.Note
        }
    }
    $rows | Format-Table -AutoSize | Out-String | Write-Host
}

function Show-Usage {
    Say (L 'title')
    Say (L 'legal')
    Say ''
    Say (L 'usage')
}

function Confirm-Action {
    if ($Yes -or $DryRun) { return $true }
    $answer = Read-Host (L 'confirm')
    return ($answer -match '^(s|si|y|yes)$')
}

function Install-WithWinget([string]$packageId, [string]$name) {
    $label = (L 'installWinget') -f $packageId
    Say "  - $label"
    if ($DryRun) { Write-Host "  `$ winget install --id $packageId --exact --accept-source-agreements --accept-package-agreements"; return }
    if (-not $script:WingetPath) { Warn (L 'wingetMissing'); return }
    try {
        & winget install --id $packageId --exact --accept-source-agreements --accept-package-agreements
        if ($LASTEXITCODE -ne 0) { throw "winget devolvio el codigo $LASTEXITCODE" }
        Log-Line "installed winget package: $packageId"
    } catch {
        Warn ("{0}: {1}" -f $name, $_.Exception.Message)
    }
}

function Install-SteamApp([string]$appId, [string]$name) {
    $label = (L 'installSteam') -f $appId, $name
    Say "  - $label"
    if ($DryRun) { Write-Host "  `$ steam://install/$appId"; return }
    if (-not $IsWindowsOS) { Warn (L 'winOnly'); return }
    if (-not $script:SteamFound) { Warn ((L 'steamMissing') -f $name); return }
    try {
        Start-Process "steam://install/$appId"
        Log-Line "opened steam URI for app $appId"
    } catch {
        Warn ("{0}: {1}" -f $name, $_.Exception.Message)
    }
}

function Open-OfficialLink([string]$url, [string]$name) {
    Say ('  - {0}' -f ((L 'openLink') -f $url))
    if ($DryRun) { return }
    if (-not $IsWindowsOS) { Warn (L 'winOnly'); return }
    try {
        Start-Process $url
        Log-Line "opened official link for $name"
    } catch {
        Warn ("{0}: {1}" -f $name, $_.Exception.Message)
    }
}

function Install-One([string]$id) {
    $game = $Catalog | Where-Object { $_.Id -ieq $id } | Select-Object -First 1
    if (-not $game) { throw ((L 'unknown') -f $id) }
    switch ($game.Kind) {
        'steam'   { Install-SteamApp $game.SteamApp $game.Name }
        'launcher'{ Install-WithWinget $game.WingetId $game.Name }
        'link'    { Open-OfficialLink $game.Url $game.Name }
    }
    Log-Line ("processed: {0} ({1})" -f $game.Id, $game.Kind)
}

function Main {
    try { [void](New-Item -ItemType File -Path $LogPath -Force -ErrorAction Stop) } catch { }

    if ($Version) { Say $ScriptVersion; return }
    if ($Help) { Show-Usage; Say (L 'help'); return }
    if ($List) { Show-Catalog; return }

    Detect-Environment
    Say ('=== {0} ===' -f (L 'title'))
    Say (L 'legal')
    Say ((L 'langFlag') -f $Lang)

    if ($Check) { Say ''; Show-Environment; return }

    if (-not $Install -and -not $All) { Say (L 'noAction'); Show-Usage; exit 2 }

    $targets = @()
    if ($All) {
        $targets = @($Catalog | ForEach-Object { $_.Id })
    } else {
        foreach ($raw in $Install) {
            foreach ($piece in ($raw -split ',')) {
                $trimmed = $piece.Trim()
                if ([string]::IsNullOrWhiteSpace($trimmed)) { continue }
                $targets += $trimmed
            }
        }
    }
    if ($targets.Count -eq 0) { Say (L 'noAction'); exit 2 }
    foreach ($id in $targets) {
        if (-not ($Catalog | Where-Object { $_.Id -ieq $id })) { throw ((L 'unknown') -f $id) }
    }

    if ($DryRun) { Say ''; Say (L 'dryRun') }
    if ($Yes) { Say (L 'yesFlag') }
    Say ''
    Say (L 'plan')
    Say '----------------------------------------'
    foreach ($id in $targets) { Say "  * $id" }
    Say '----------------------------------------'
    Show-Environment

    if (-not (Confirm-Action)) { Say (L 'cancel'); return }

    foreach ($id in $targets) { Install-One $id }

    Say ''
    Say ((L 'done') -f $LogPath)
    if ($Warnings -gt 0) { Say ('{0}: {1}' -f (L 'warning'), $Warnings) }
    Say (L 'bye')
    Log-Line ("finished with {0} warning(s)" -f $Warnings)
}

try {
    Main
} catch {
    $msg = '[{0}] {1}' -f (L 'errorLabel'), $_.Exception.Message
    Say $msg
    Log-Line $msg
    exit 1
}
