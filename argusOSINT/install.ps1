$d = $PSScriptRoot
$srv = Join-Path $d 'mcp\server.py'
$py = (Get-Command python).Source
if (Get-Command claude -ErrorAction SilentlyContinue) {
  & claude mcp add --scope user argus python $srv 2>&1 | Out-Null
  $sk = Join-Path $HOME '.claude\skills\argus-osint'
  New-Item -ItemType Directory -Force $sk | Out-Null
  Copy-Item "$d\SKILL.md" $sk -Force
  Write-Host 'claude registered'
}
$oc = Join-Path $HOME '.config\opencode'
New-Item -ItemType Directory -Force $oc | Out-Null
$ocf = Join-Path $oc 'opencode.json'
$o = if (Test-Path $ocf) { Get-Content $ocf -Raw | ConvertFrom-Json } else { [pscustomobject]@{} }
if (-not $o.mcp) { $o | Add-Member -NotePropertyName mcp -NotePropertyValue ([pscustomobject]@{}) -Force }
$o.mcp | Add-Member -NotePropertyName argus -NotePropertyValue ([pscustomobject]@{ type='local'; command=@($py,$srv); enabled=$true }) -Force
$o | ConvertTo-Json -Depth 8 | Set-Content $ocf -Encoding UTF8
Write-Host 'opencode registered'
New-Item -ItemType Directory -Force (Join-Path $HOME '.codex') | Out-Null
Add-Content (Join-Path $HOME '.codex\config.toml') -Value "`n[mcp_servers.argus]`ncommand = `"$($py -replace '\\','\\')`"`nargs = [`"$($srv -replace '\\','\\')`"]`n" -Encoding UTF8
Write-Host 'codex registered'
Write-Host ''
Write-Host 'restart any open agent session.'