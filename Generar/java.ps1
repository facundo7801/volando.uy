$ErrorActionPreference = 'Stop'
$javaHomes = @($env:JAVA_HOME)
$javac = Get-Command javac.exe -ErrorAction SilentlyContinue
if ($javac) { $javaHomes += Split-Path (Split-Path $javac.Source) }
$javaHomes += 'D:\Fing\TProg\Openjdk\java-17-openjdk-17.0.9.0.9-1.win.x86_64'
foreach ($candidate in $javaHomes) {
    if ($candidate -and (Test-Path "$candidate\bin\javac.exe")) {
        $release = Get-Content "$candidate\release" | Select-String '^JAVA_VERSION="(\d+)'
        if ($release -and [int]$release.Matches[0].Groups[1].Value -ge 17) {
            $env:JAVA_HOME = $candidate
            return
        }
    }
}
throw 'Se necesita un JDK 17 o superior. Configure JAVA_HOME.'
