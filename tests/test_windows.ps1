<#
.SYNOPSIS
    Pruebas de la versión para Windows (se ejecutan con pwsh en cualquier SO).
.DESCRIPTION
    Valida sintaxis, catálogo, dry-run, idiomas y códigos de salida del script
    install_survival.ps1. No instala nada: usa -DryRun de forma explícita.
#>
$ErrorActionPreference = 'Stop'

$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$Script = Join-Path $Root 'install_survival.ps1'
$Failures = 0

function Pass([string]$name) { Write-Host "PASS  $name" }
function Fail([string]$name) { Write-Host "FAIL  $name"; $script:Failures++ }

function Assert-Contains([string]$name, [string]$text, [string]$needle) {
    if ($text -like "*$needle*") { Pass $name } else { Fail $name }
}

# 1. Sintaxis estática del parser de PowerShell.
$tokens = $null
$errors = $null
[void][System.Management.Automation.Language.Parser]::ParseFile($Script, [ref]$tokens, [ref]$errors)
if ($errors.Count -eq 0) { Pass 'ParseFile sin errores de sintaxis' } else { Fail 'ParseFile sin errores de sintaxis' }

# 2. Catálogo en los tres idiomas.
foreach ($lang in @('es', 'en', 'ast')) {
    $out = & pwsh -NoProfile -File $Script -List -Lang $lang 2>&1 | Out-String
    Assert-Contains "catálogo en $lang (rust)" $out 'rust'
    Assert-Contains "catálogo en $lang (cataclysmdda)" $out 'cataclysmdda'
}

# 3. Dry-run de todo el catálogo: no debe llamar a winget ni abrir ventanas.
$out = & pwsh -NoProfile -File $Script -All -DryRun -Yes -Lang en 2>&1 | Out-String
Assert-Contains 'dry-run anunciado' $out 'DRY RUN'
Assert-Contains 'plan con Steam URI 252490' $out 'steam://install/252490'
Assert-Contains 'plan con winget Valve.Steam' $out 'Valve.Steam'
Assert-Contains 'plan con winget EpicGames' $out 'EpicGames.EpicGamesLauncher'
Assert-Contains 'sin llamadas reales a winget' $out '`$ winget install'

# 4. Instalación selectiva en modo simulación.
$out = & pwsh -NoProfile -File $Script -Install valheim,cataclysmdda -DryRun -Yes -Lang es 2>&1 | Out-String
Assert-Contains 'instalación selectiva valheim' $out 'steam://install/892970'
Assert-Contains 'instalación selectiva cataclysmdda' $out 'cataclysmdda.org'

# 5. Comprobación de entorno y metadatos.
$out = & pwsh -NoProfile -File $Script -Check -Lang ast 2>&1 | Out-String
Assert-Contains 'check en asturiano' $out 'Entornu detectáu'
$out = & pwsh -NoProfile -File $Script -Version 2>&1 | Out-String
Assert-Contains 'versión' $out '1.0.0'
$out = & pwsh -NoProfile -File $Script -Help -Lang en 2>&1 | Out-String
Assert-Contains 'ayuda' $out 'Usage:'

# 6. Códigos de salida.
& pwsh -NoProfile -File $Script -Install id_inexistente -DryRun -Yes >$null 2>&1
if ($LASTEXITCODE -eq 1) { Pass 'ID desconocido devuelve exit 1' } else { Fail 'ID desconocido devuelve exit 1' }

& pwsh -NoProfile -File $Script >$null 2>&1
if ($LASTEXITCODE -eq 2) { Pass 'sin acción devuelve exit 2' } else { Fail 'sin acción devuelve exit 2' }

& pwsh -NoProfile -File $Script -List -Lang en >$null 2>&1
if ($LASTEXITCODE -eq 0) { Pass 'listado devuelve exit 0' } else { Fail 'listado devuelve exit 0' }

if ($Failures -gt 0) {
    Write-Host "`n$Failures prueba(s) fallaron"
    exit 1
}
Write-Host "`nTodas las pruebas de Windows (PowerShell) pasaron"
