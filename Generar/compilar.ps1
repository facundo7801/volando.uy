param([ValidateSet('todos','ServidorCentral','ServidorWeb','ServidorMobile')][string]$Modulo = 'todos')
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\java.ps1"
Set-Location (Split-Path $PSScriptRoot)
$maven = Get-Command mvn.cmd -ErrorAction SilentlyContinue
if ($maven) { $mvn = $maven.Source }
elseif ($env:MAVEN_HOME -and (Test-Path "$env:MAVEN_HOME\bin\mvn.cmd")) { $mvn = "$env:MAVEN_HOME\bin\mvn.cmd" }
else { $mvn = 'D:\Fing\TProg\Maven\apache-maven-3.9.9\bin\mvn.cmd' }
if (!(Test-Path $mvn)) { throw 'Agregue Maven al PATH para recompilar.' }
$opciones = @()
$cache = Join-Path (Get-Location) 'runtime\m2'
if (Test-Path $cache) { $opciones += "-Dmaven.repo.local=$cache" }
if ($Modulo -ne 'todos') { $opciones += '-pl', $Modulo }
& $mvn @opciones clean package
exit $LASTEXITCODE
