$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$envFile = Join-Path $projectRoot '.env'

if (-not (Test-Path -LiteralPath $envFile)) {
    throw 'Fichier .env introuvable.'
}

$cloudName = (Read-Host 'Cloud name Cloudinary').Trim()
$apiKey = (Read-Host 'API key Cloudinary').Trim()
$secureSecret = Read-Host 'API secret Cloudinary (saisie masquée)' -AsSecureString
$apiSecret = [Net.NetworkCredential]::new('', $secureSecret).Password

if (-not $cloudName -or -not $apiKey -or -not $apiSecret) {
    throw 'Les trois identifiants Cloudinary sont obligatoires.'
}

$authorization = [Convert]::ToBase64String(
    [Text.Encoding]::ASCII.GetBytes("${apiKey}:${apiSecret}")
)
$headers = @{ Authorization = "Basic $authorization" }
$testUri = "https://api.cloudinary.com/v1_1/$cloudName/resources/image?max_results=1"
Invoke-RestMethod -Method Get -Uri $testUri -Headers $headers | Out-Null

$content = Get-Content -Raw -LiteralPath $envFile
$content = [regex]::Replace($content, '(?m)^CLOUDINARY_CLOUD_NAME=.*$', "CLOUDINARY_CLOUD_NAME=$cloudName")
$content = [regex]::Replace($content, '(?m)^CLOUDINARY_API_KEY=.*$', "CLOUDINARY_API_KEY=$apiKey")
$content = [regex]::Replace($content, '(?m)^CLOUDINARY_API_SECRET=.*$', "CLOUDINARY_API_SECRET=$apiSecret")
[IO.File]::WriteAllText(
    $envFile,
    $content,
    [Text.UTF8Encoding]::new($false)
)

Write-Host 'Identifiants Cloudinary vérifiés et enregistrés dans .env.' -ForegroundColor Green
Write-Host 'Redémarrez ensuite le backend pour appliquer la configuration.'
