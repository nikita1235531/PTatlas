$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$worker = 'universe-storm-sync.nikita-ivonenko2011.workers.dev'
function Invoke-UniverseWrangler {
    & npx.cmd --yes wrangler@4.92.0 @args
    if ($LASTEXITCODE -ne 0) { throw 'Cloudflare operation failed.' }
}
if (-not (Get-Command npx.cmd -ErrorAction SilentlyContinue)) {
    throw 'Install Node.js 24 LTS from https://nodejs.org first.'
}
Invoke-UniverseWrangler login
Invoke-UniverseWrangler whoami
Write-Host "Target Worker $worker"
if ((Read-Host 'Check your Cloudflare account. Type DEPLOY to publish') -cne 'DEPLOY') { return }
Invoke-UniverseWrangler deploy
$secretFile = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'Universe-Live-Admin.txt'
if ((Read-Host 'Type SET to create or replace the admin key, or press Enter to keep existing settings') -ceq 'SET') {
    $bytes = New-Object byte[] 36
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
    $key = [Convert]::ToBase64String($bytes)
    if (Test-Path $secretFile) { $secretFile += '.' + [Guid]::NewGuid().ToString('N') + '.txt' }
    [IO.File]::WriteAllText($secretFile, $key)
    Write-Host "Private admin key saved outside the project in $secretFile"
    $key | & npx.cmd --yes wrangler@4.92.0 secret put ADMIN_TOKEN
    if ($LASTEXITCODE -ne 0) { throw 'Admin key installation failed.' }
}
& node test-live.mjs "wss://$worker"
if ($LASTEXITCODE -ne 0) { throw 'Live verification failed. Check the URL printed by Wrangler.' }
& node test.mjs "wss://$worker"
if ($LASTEXITCODE -ne 0) { throw 'Storm verification failed.' }
Write-Host "Verified https://$worker and https://$worker/admin"
