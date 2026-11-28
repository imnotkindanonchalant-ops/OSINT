$Root = $PSScriptRoot
$repos = Join-Path $Root 'repos'
$log = Join-Path $Root ('logs\setup_' + (Get-Date -Format 'yyyyMMdd_HHmmss') + '.log')
$env:GIT_TERMINAL_PROMPT = '0'
function Log($m){ Add-Content -LiteralPath $log -Value $m }
function Ok($m){ Write-Host ('  [+] ' + $m) -ForegroundColor Green; Log ('OK ' + $m) }
function Bad($m){ Write-Host ('  [-] ' + $m) -ForegroundColor Red; Log ('FAIL ' + $m) }
function Say($m){ Write-Host ('  .. ' + $m) -ForegroundColor Gray; Log ('.. ' + $m) }
if (-not (Get-Command python -ErrorAction SilentlyContinue)) { Bad 'python missing'; exit 1 }
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Bad 'git missing'; exit 1 }
$venv = Join-Path $Root '.venv'
if (-not (Test-Path $venv)) { Say 'venv'; & python -m venv $venv }
$vpy = Join-Path $venv 'Scripts\python.exe'
& $vpy -m pip install --upgrade pip setuptools wheel -q 2>&1 | Out-Null
function Clone($n,$u,$need){
  $d = Join-Path $repos $n
  for ($a=1; $a -le 3; $a++) {
    if (Test-Path $d) { Remove-Item $d -Recurse -Force -ErrorAction SilentlyContinue }
    Say ("clone $n $a/3")
    $o = & git -c http.postBuffer=524288000 clone --depth 1 $u $d 2>&1
    $o | ForEach-Object { Log ('    ' + $_) }
    if (Test-Path $d) {
      foreach ($h in $need) { if (Get-ChildItem $d -Recurse -Depth 2 -Filter $h -File -ErrorAction SilentlyContinue | Select-Object -First 1) { return $true } }
      Say "$n missing $($need -join '/')"
    } else { Say ("$n failed: " + ($o | Select-Object -Last 1)) }
    Start-Sleep 2
  }
  return $false
}
$list = @(
 @{n='holehe'; u='https://github.com/megadose/holehe.git'; need=@('core.py') },
 @{n='user-scanner'; u='https://github.com/kaifcodec/user-scanner.git'; need=@('*.py') },
 @{n='maigret'; u='https://github.com/soxoj/maigret.git'; need=@('maigret.py') },
 @{n='blackbird'; u='https://github.com/p1ngul1n0/blackbird.git'; need=@('blackbird.py') },
 @{n='phoneinfoga'; u='https://github.com/sundowndev/phoneinfoga.git'; need=@('go.mod','main.go') },
 @{n='phoneintel'; u='https://github.com/phoneintel/phoneintel.git'; need=@('*.py') },
 @{n='dark-sherlock'; u='https://github.com/banaxou/dark-sherlock.git'; need=@('*.py') },
 @{n='igsearch-osint'; u='https://github.com/malek10xdev/igsearch-osint.git'; need=@('index.js','*.py') },
 @{n='GReverse'; u='https://github.com/Th3Tr1ckst3r/GReverse.git'; need=@('*.py') },
 @{n='toutatis'; u='https://github.com/megadose/toutatis.git'; need=@('core.py') },
 @{n='OnionSearch'; u='https://github.com/megadose/OnionSearch.git'; need=@('onionsearch.py','*.py') }
)
$p=@(); $f=@()
foreach ($x in $list) {
  if (Clone $x.n $x.u $x.need) {
    $d = Join-Path $repos $x.n
    $rq = Join-Path $d 'requirements.txt'
    if (Test-Path $rq) { & $vpy -m pip install -r $rq -q 2>&1 | ForEach-Object { Log ('    ' + $_) } }
    if ((Test-Path (Join-Path $d 'setup.py')) -or (Test-Path (Join-Path $d 'pyproject.toml'))) { & $vpy -m pip install -e $d -q 2>&1 | ForEach-Object { Log ('    ' + $_) } }
    Ok $x.n; $p += $x.n
  } else { Bad $x.n; $f += $x.n }
}
& $vpy -m pip install -q holehe maigret blackbird toutatis sherlock-project theHarvester 2>&1 | ForEach-Object { Log ('    ' + $_) }
if (Get-Command go -ErrorAction SilentlyContinue) { & go install github.com/sundowndev/phoneinfoga/v2/cmd/phoneinfoga@latest 2>&1 | Out-Null; & go install github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest 2>&1 | Out-Null; & go install github.com/projectdiscovery/httpx/cmd/httpx@latest 2>&1 | Out-Null }
if (Get-Command winget -ErrorAction SilentlyContinue) { & winget install --accept-source-agreements --accept-package-agreements --silent exiftool 2>&1 | Out-Null }
Write-Host ''
Write-Host ("  ready $($p.Count)  failed $($f.Count)")
foreach ($x in $f) { Write-Host ('    ' + $x) -ForegroundColor Red }
Write-Host ('  log ' + $log) -ForegroundColor Gray