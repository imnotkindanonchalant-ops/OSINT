param([string]$Target)
$Root = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$E=[char]27; $DEEP="$E[38;5;88m"; $BLOOD="$E[38;5;160m"; $HOT="$E[38;5;196m"; $ASH="$E[38;5;246m"; $WH="$E[38;5;255m"; $DIM="$E[38;5;240m"; $X="$E[0m"
try { $Host.UI.RawUI.BackgroundColor='Black'; Clear-Host } catch {}
$banner = @(
'   █████╗ ██████╗  ██████╗ ██╗   ██╗███████╗',
'  ██╔══██╗██╔══██╗██╔════╝ ██║   ██║██╔════╝',
'  ███████║██████╔╝██║  ███╗██║   ██║███████╗',
'  ██╔══██║██╔══██╗██║   ██║██║   ██║╚════██║',
'  ██║  ██║██║  ██║╚██████╔╝╚██████╔╝███████║',
'  ╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝  ╚═════╝ ╚══════╝'
)
$T = @(
 @{id=1; t=1; c='EMAIL'; n='HOLEHE'; d='email -> 120 sites'; b='holehe'; m='holehe'; dir='holehe'; h=@('core.py'); a='{T}'; q='Email'}
 @{id=2; t=1; c='EMAIL'; n='BLACKBIRD'; d='email + username'; b='blackbird'; m='blackbird'; dir='blackbird'; h=@('blackbird.py'); a='-e {T}'; q='Email'}
 @{id=3; t=1; c='EMAIL'; n='TOUTATIS'; d='instagram email + phone'; b='toutatis'; m='toutatis'; dir='toutatis'; h=@('core.py'); a='-s {S} -u {T}'; q='Instagram user'}
 @{id=4; t=1; c='USERNAME'; n='MAIGRET'; d='3000-site username'; b='maigret'; m='maigret'; dir='maigret'; h=@('maigret.py'); a='{T}'; q='Username'}
 @{id=5; t=1; c='USERNAME'; n='USER-SCANNER'; d='2720 vectors'; b=$null; m='user_scanner'; dir='user-scanner'; h=@('user_scanner.py'); a='-e {T}'; q='Email'}
 @{id=6; t=1; c='USERNAME'; n='DARK-SHERLOCK'; d='40+ dark forums'; b=$null; m=$null; dir='dark-sherlock'; h=@('dark_sherlock.py'); a='{T}'; q='Username'}
 @{id=7; t=1; c='PHONE'; n='PHONEINFOGA'; d='carrier, footprints'; b='phoneinfoga'; m=$null; dir='phoneinfoga'; h=@(); a='scan -n {T}'; q='Phone (E.164)'}
 @{id=8; t=1; c='PHONE'; n='PHONEINTEL'; d='carrier, region'; b=$null; m=$null; dir='phoneintel'; h=@('phoneintel.py'); a='{T}'; q='Phone (E.164)'}
 @{id=9; t=1; c='NETWORK'; n='IP-INTEL'; d='geo, asn, whois'; b=$null; m=$null; dir='_modules'; h=@('ip_intel.py'); a='{T}'; q='IP'}
 @{id=10; t=1; c='NETWORK'; n='IP-PORTS'; d='port sweep'; b=$null; m=$null; dir='_modules'; h=@('ip_ports.py'); a='{T}'; q='IP'}
 @{id=11; t=2; c='NETWORK'; n='SHODAN'; d='banners, vulns'; u='https://www.shodan.io/host/'}
 @{id=12; t=2; c='NETWORK'; n='CENSYS'; d='host intel'; u='https://search.censys.io/hosts/'}
 @{id=13; t=2; c='NETWORK'; n='BGP.HE'; d='asn, prefixes'; u='https://bgp.he.net/ip/'}
 @{id=14; t=2; c='NETWORK'; n='DNSLYTICS'; d='reverse ip'; u='https://dnslytics.com/ip/'}
 @{id=15; t=2; c='NETWORK'; n='VIEWDNS'; d='whois history'; u='https://viewdns.info/reverseip/?host='}
 @{id=16; t=1; c='FACE'; n='IGSEARCH'; d='instagram face feeds'; b=$null; m=$null; dir='igsearch-osint'; h=@('index.js','main.py'); a='{T}'; q='Photo path'}
 @{id=17; t=1; c='FACE'; n='GREVERSE'; d='reverse image'; b=$null; m=$null; dir='GReverse'; h=@('greverse.py'); a='{T}'; q='Image path'}
 @{id=18; t=1; c='DARKWEB'; n='ONIONSEARCH'; d='onion engines'; b='onionsearch'; m='onionsearch'; dir='OnionSearch'; h=@('onionsearch.py'); a='{T}'; q='Query'}
 @{id=19; t=2; c='DEEPLINK'; n='FACECHECK.ID'; d='face across social'; u='https://facecheck.id/'}
 @{id=20; t=2; c='DEEPLINK'; n='LENSO.AI'; d='face + place'; u='https://lenso.ai/'}
 @{id=21; t=2; c='DEEPLINK'; n='FACEAGLE'; d='face recognition'; u='https://faceagle.com/'}
 @{id=22; t=2; c='DEEPLINK'; n='PIMEYES'; d='best face, paid'; u='https://pimeyes.com/en'}
 @{id=23; t=2; c='DEEPLINK'; n='GEOSPY'; d='photo -> coords'; u='https://geospy.ai/'}
 @{id=24; t=2; c='DEEPLINK'; n='XLEK'; d='US public data'; u='https://xlek.com/'}
 @{id=25; t=2; c='DEEPLINK'; n='ZABASEARCH'; d='name / address'; u='https://www.zabasearch.com/'}
 @{id=26; t=2; c='DEEPLINK'; n='THATSTHEM'; d='email / phone'; u='https://thatsthem.com/'}
)
function Pad($s,$n){ if ($s.Length -ge $n) { $s.Substring(0,$n) } else { $s.PadRight($n) } }
function SplitA($s){ $o=@(); $c=''; $q=$false; foreach ($ch in $s.ToCharArray()){ if ($ch -eq [char]34){ $q=-not $q; continue }; if ($ch -eq ' ' -and -not $q){ if($c){$o+=$c;$c=''}; continue }; $c+=$ch }; if($c){$o+=$c}; ,$o }
function VP{ foreach ($x in @((Join-Path $Root '.venv\Scripts\python.exe'),(Join-Path $Root '..\.venv\Scripts\python.exe'))){ if (Test-Path $x){ return $x } }; $null }
function TDir($e){ if ($e.dir -like '_*'){ return (Join-Path $Root $e.dir.Substring(1)) }; Join-Path $Root ('repos\' + $e.dir) }
function Inst($e){ if ($e.t -eq 2){ return $true }; $d = TDir $e; if (-not (Test-Path $d)){ return $false }; foreach ($x in $e.h){ if (Get-ChildItem $d -Filter $x -File -Recurse -Depth 2 -ErrorAction SilentlyContinue | Select-Object -First 1){ return $true } }; $y = Get-ChildItem $d -Filter '*.py' -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -notmatch '^(setup|conftest)\.py$' } | Select-Object -First 1; [bool]$y }
while ($true){
  Clear-Host; Write-Host ''
  foreach ($l in $banner){ Write-Host $l -ForegroundColor Red }
  Write-Host ('  ' + $DEEP + ('─' * 66) + $X)
  Write-Host ('  ' + $HOT + 'ARGUS' + $X + $DIM + ' // OSINT GRID' + $X + (' ' * 28) + $DIM + 'TARGET ' + $X + $WH + $(if($Target){$Target}else{'none'}) + $X)
  Write-Host ('  ' + $DEEP + ('─' * 66) + $X); Write-Host ''
  $last=''
  foreach ($e in $T){
    if ($e.c -ne $last){ Write-Host ('  ' + $DEEP + '── ' + $X + $BLOOD + $e.c + $X + ' ' + $DEEP + ('─' * (58 - $e.c.Length)) + $X); $last=$e.c }
    $mk = if ($e.t -eq 2){ "$DIM◆$X" } elseif (Inst $e){ "$BLOOD●$X" } else { "$DIM○$X" }
    Write-Host ('  ' + $HOT + ('[{0:D2}]' -f $e.id) + $X + '  ' + $WH + (Pad $e.n 15) + $X + ' ' + $mk + ' ' + $ASH + (Pad $e.d 36) + $X + $DIM + 'T' + $e.t + $X)
  }
  Write-Host ''; Write-Host ('  ' + $DEEP + ('─' * 66) + $X)
  Write-Host ('  ' + $DIM + '[o]' + $X + ' out  ' + $DIM + '[l]' + $X + ' logs  ' + $DIM + '[r]' + $X + ' setup  ' + $DIM + '[q]' + $X + ' quit'); Write-Host ''
  $s = (Read-Host '  argus').Trim()
  if ($s -eq 'q'){ break }
  if ($s -eq 'x'){ continue }
  if ($s -eq 'o'){ Start-Process explorer.exe (Join-Path $Root 'out'); continue }
  if ($s -eq 'l'){ Start-Process explorer.exe (Join-Path $Root 'logs'); continue }
  if ($s -eq 'r'){ & (Join-Path $Root 'setup.ps1'); Read-Host ' enter'; continue }
  $e = $T | Where-Object { $_.id -eq [int]$s } | Select-Object -First 1
  if (-not $e){ continue }
  Clear-Host; Write-Host ''
  Write-Host ('  ' + $HOT + '▸ ' + $e.n + $X); Write-Host ('  ' + $ASH + $e.d + $X); Write-Host ''
  if ($e.t -eq 2){ Start-Process $e.u; Start-Sleep -Milliseconds 700; continue }
  if (-not (Inst $e)){ Write-Host '  [!] not installed - run [r]'; Read-Host ' enter'; continue }
  $v = Read-Host ('  ' + $ASH + $e.q + $X)
  if ($Target -and -not $v){ $v = $Target }
  if (-not $v){ continue }
  $sid = ''
  $sf = Join-Path $Root 'config\sessionid.txt'
  if (Test-Path $sf){ $sid = (Get-Content $sf -Raw).Trim() }
  $py = VP; if (-not $py){ $py = 'python' }
  $argv = SplitA ($e.a.Replace('{T}', $v).Replace('{S}', $sid))
  $log = Join-Path $Root ('logs\' + $e.n + '_' + (Get-Date -Format 'yyyyMMdd_HHmmss') + '.log')
  Write-Host ('  ' + $DEEP + ('─' * 66) + $X)
  try { Start-Transcript -Path $log -ErrorAction SilentlyContinue | Out-Null } catch {}
  Push-Location (TDir $e)
  try {
    $done = $false
    if ($e.b){ $bx = Join-Path (Split-Path $py -Parent) ($e.b + '.exe'); if (Test-Path $bx){ & $bx @argv; $done = $true } }
    if (-not $done -and $e.m){ & $py -m $e.m @argv; $done = $true }
    if (-not $done){ $sc = Get-ChildItem (TDir $e) -Filter '*.py' -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -notmatch '^(setup|conftest)\.py$' } | Select-Object -First 1; if ($sc){ & $py $sc.FullName @argv } else { Write-Host '  [!] no entry point' } }
  } catch { Write-Host ('  [!] ' + $_.Exception.Message) }
  finally { Pop-Location }
  try { Stop-Transcript -ErrorAction SilentlyContinue | Out-Null } catch {}
  Write-Host ('  ' + $DEEP + ('─' * 66) + $X)
  Read-Host '  enter'
}