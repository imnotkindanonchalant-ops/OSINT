param([string]$Title = "Shared file", [string]$Body = "Click to view.", [int]$Port = 8080, [switch]$Tunnel)
$Root = Split-Path $PSScriptRoot -Parent
$py = Join-Path $Root '.venv\Scripts\python.exe'
if (-not (Test-Path $py)) { $py = 'python' }
$f = Join-Path $Root 'tools\ipgrab.py'
$args = @($f, '--port', $Port, '--title', $Title, '--body', $Body)
if ($Tunnel) { $args += '--tunnel' }
& $py @args