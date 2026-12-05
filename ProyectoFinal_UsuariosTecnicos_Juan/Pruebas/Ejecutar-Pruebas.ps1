param([string]$MSBuild = "")
$ErrorActionPreference = 'Stop'
$raizProyecto = Split-Path -Parent $PSScriptRoot
if (-not $MSBuild) {
    $localizador = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    if (-not (Test-Path -LiteralPath $localizador)) { throw 'Indique -MSBuild con la ruta a MSBuild.exe de Visual Studio.' }
    $MSBuild = & $localizador -latest -products '*' -requires Microsoft.Component.MSBuild -find 'MSBuild\**\Bin\MSBuild.exe' | Select-Object -First 1
}
if (-not $MSBuild) { throw 'MSBuild no encontrado.' }
& $MSBuild (Join-Path $raizProyecto 'ProyectoFinal_UsuariosTecnicos_Juan.sln') /t:Build /p:Configuration=Release /p:UseSharedCompilation=false /nologo /verbosity:minimal
if ($LASTEXITCODE -ne 0) { throw 'Fallo la compilacion.' }
$salidaPruebas = Join-Path $raizProyecto 'TestResults'
New-Item -ItemType Directory -Path $salidaPruebas -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $raizProyecto 'CapaDatos\bin\CapaDatos.dll') -Destination $salidaPruebas
Copy-Item -LiteralPath (Join-Path $raizProyecto 'CapaLogica\bin\CapaLogica.dll') -Destination $salidaPruebas
$compilador = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$ejecutable = Join-Path $salidaPruebas 'ValidacionesTests.exe'
& $compilador /nologo /target:exe "/out:$ejecutable" "/reference:$(Join-Path $salidaPruebas 'CapaDatos.dll')" "/reference:$(Join-Path $salidaPruebas 'CapaLogica.dll')" /reference:System.Data.dll (Join-Path $PSScriptRoot 'ValidacionesTests.cs')
if ($LASTEXITCODE -ne 0) { throw 'Fallo la compilacion de pruebas.' }
& $ejecutable
if ($LASTEXITCODE -ne 0) { throw 'Fallaron las pruebas.' }
