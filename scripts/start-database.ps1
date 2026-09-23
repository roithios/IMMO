$ErrorActionPreference = 'Stop'
$pgIsReady = 'C:\Program Files\PostgreSQL\18\bin\pg_isready.exe'

& $pgIsReady -h 127.0.0.1 -p 5432
if ($LASTEXITCODE -ne 0) {
    throw 'Le service PostgreSQL principal ne répond pas sur le port 5432. Démarrez le service postgresql-x64-18 depuis les Services Windows.'
}
