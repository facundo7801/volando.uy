param([switch]$SinCompilar, [switch]$ConVentana, [switch]$Detener)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\Generar\java.ps1"
Set-Location $PSScriptRoot
$version = '10.1.62'
$runtime = Join-Path $PSScriptRoot 'runtime'
$zipLocal = Get-ChildItem -LiteralPath $PSScriptRoot,(Split-Path $PSScriptRoot) -File -Filter 'apache-tomcat-10.1.*.zip' |
    Where-Object { $_.Name -match '^apache-tomcat-10\.1\.\d+(-windows-(x64|x86))?\.zip$' } |
    Sort-Object { [version]([regex]::Match($_.Name, '10\.1\.\d+').Value) } -Descending |
    Select-Object -First 1
if ($zipLocal) { $version = [regex]::Match($zipLocal.Name, '10\.1\.\d+').Value }
$tomcat = Join-Path $runtime "apache-tomcat-$version"
if ($env:CATALINA_HOME) {
    $tomcat = (Resolve-Path -LiteralPath $env:CATALINA_HOME).Path
    if (!(Test-Path "$tomcat\bin\catalina.bat")) { throw 'CATALINA_HOME debe apuntar a Tomcat 10.1.' }
    $version = 'externo'
}
$base = Join-Path $runtime "volando-$version"
if ($Detener -and !(Test-Path "$base\conf\server.xml")) { throw 'No hay una instancia configurada para detener.' }
if (!(Test-Path "$tomcat\bin\catalina.bat")) {
    New-Item -ItemType Directory $runtime -Force | Out-Null
    if ($zipLocal) {
        $archive = $zipLocal.FullName
    } else {
        $file = "apache-tomcat-$version.zip"
        $archive = Join-Path $runtime $file
        $url = "https://archive.apache.org/dist/tomcat/tomcat-10/v$version/bin/$file"
        Invoke-WebRequest $url -OutFile $archive -UseBasicParsing
        $digest = (Invoke-WebRequest "$url.sha512" -UseBasicParsing).Content
        if ($digest -is [byte[]]) { $digest = [Text.Encoding]::ASCII.GetString($digest) }
        $expected = [regex]::Match($digest,'(?i)\b[a-f0-9]{128}\b').Value
        if ((Get-FileHash $archive -Algorithm SHA512).Hash -ne $expected) { throw 'SHA-512 de Tomcat incorrecto.' }
    }
    Expand-Archive $archive $runtime -Force
}
$env:CATALINA_HOME = $tomcat
$env:CATALINA_BASE = $base
$env:JRE_HOME = $env:JAVA_HOME
if ($Detener) {
    & "$tomcat\bin\catalina.bat" stop
    exit $LASTEXITCODE
}
foreach ($port in 8005,8080,9130) {
    $probe = [Net.Sockets.TcpClient]::new()
    try { $probe.Connect('127.0.0.1',$port); throw "Puerto $port ocupado." }
    catch [Net.Sockets.SocketException] { } finally { $probe.Dispose() }
}
if (!$SinCompilar) {
    & "$PSScriptRoot\Generar\compilar.ps1" todos
    if ($LASTEXITCODE) { throw 'Maven no pudo generar los paquetes.' }
}
$jar = (Get-Item 'ServidorCentral\target\*-jar-with-dependencies.jar').FullName
$wars = foreach ($module in 'ServidorWeb','ServidorMobile') {
    Get-Item "$module\target\$module.war"
}
foreach ($dir in 'webapps','logs','work','temp') {
    New-Item -ItemType Directory (Join-Path $env:CATALINA_BASE $dir) -Force | Out-Null
}
if (!(Test-Path "$env:CATALINA_BASE\conf")) {
    Copy-Item "$tomcat\conf" "$env:CATALINA_BASE\conf" -Recurse
    $config = "$env:CATALINA_BASE\conf\server.xml"
    [xml]$server = Get-Content $config -Raw
    $server.SelectSingleNode('//Connector[@port="8080"]').SetAttribute('address', '127.0.0.1')
    $server.DocumentElement.SetAttribute('port', '8005')
    $server.DocumentElement.SetAttribute('shutdown', [Guid]::NewGuid().ToString('N'))
    $server.Save($config)
}
foreach ($war in $wars) { Copy-Item $war.FullName "$env:CATALINA_BASE\webapps" -Force }
$argumentos = "-jar `"$jar`""
if (!$ConVentana) { $argumentos += ' --solo-servicios' }
$central = Start-Process "$env:JAVA_HOME\bin\java.exe" -ArgumentList $argumentos -WindowStyle Hidden `
    -RedirectStandardOutput "$env:CATALINA_BASE\logs\central.out.log" `
    -RedirectStandardError "$env:CATALINA_BASE\logs\central.err.log" `
    -WorkingDirectory "$PSScriptRoot\ServidorCentral\target" -PassThru
try {
    $ready = $false
    for ($i = 0; $i -lt 60; $i++) {
        if ($central.HasExited) { throw 'ServidorCentral termino durante el arranque. Revise logs/central.err.log.' }
        try {
            $null = Invoke-WebRequest 'http://127.0.0.1:9130/ImagenesService?wsdl' -UseBasicParsing -TimeoutSec 2
            $ready = $true
            break
        } catch { Start-Sleep -Seconds 1 }
    }
    if (!$ready) { throw 'ServidorCentral no publico todos los servicios en el tiempo esperado.' }
    Write-Host 'Web: http://localhost:8080/ServidorWeb/   Mobile: http://localhost:8080/ServidorMobile/'
    & "$tomcat\bin\catalina.bat" run
    if ($LASTEXITCODE) { throw "Tomcat termino con codigo $LASTEXITCODE." }
} finally {
    if (!$central.HasExited) { $central.Kill() }
}
