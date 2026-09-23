$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$envFile = Join-Path $projectRoot '.env'

if (-not (Test-Path -LiteralPath $envFile)) {
    throw 'Fichier .env introuvable.'
}

Get-Content -LiteralPath $envFile | ForEach-Object {
    $line = $_.Trim()
    if ($line -and -not $line.StartsWith('#')) {
        $parts = $line.Split('=', 2)
        [Environment]::SetEnvironmentVariable($parts[0], $parts[1], 'Process')
    }
}

& (Join-Path $PSScriptRoot 'start-database.ps1')
$java = 'C:\Program Files\Android\Android Studio\jbr\bin\java.exe'
$jar = Join-Path $projectRoot 'backend\target\immo-togo-api-0.1.0.jar'
if (-not (Test-Path -LiteralPath $jar)) {
    throw "JAR backend introuvable. Exécutez d'abord mvn package."
}
& $java -jar $jar
