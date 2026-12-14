$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    throw 'Install and start Docker Desktop first, then open a new terminal.'
}
if (-not (Get-Command ollama -ErrorAction SilentlyContinue)) {
    throw 'Install and start Ollama first, then open a new terminal.'
}
docker info | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'Docker Desktop is not ready.' }
function New-LocalSecret {
    $bytes = New-Object byte[] 32
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
    return ([BitConverter]::ToString($bytes)).Replace('-', '').ToLowerInvariant()
}
if (-not (Test-Path '.env')) {
    $webuiKey = New-LocalSecret
    $searchKey = New-LocalSecret
    @("WEBUI_SECRET_KEY=$webuiKey", "SEARXNG_SECRET=$searchKey") | Set-Content -Encoding ascii '.env'
}
ollama pull qwen3:4b
if ($LASTEXITCODE -ne 0) { throw 'Chat model download failed.' }
ollama pull bge-m3
if ($LASTEXITCODE -ne 0) { throw 'Embedding model download failed.' }
docker compose --profile web pull
if ($LASTEXITCODE -ne 0) { throw 'Container image download failed.' }
docker compose up -d
if ($LASTEXITCODE -ne 0) { throw 'Open WebUI startup failed.' }
Write-Host 'Open http://localhost:3000 after startup completes. Read README.md for document and web settings.'
