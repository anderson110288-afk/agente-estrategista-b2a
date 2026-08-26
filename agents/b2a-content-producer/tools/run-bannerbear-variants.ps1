param(
    [string]$TemplateUid = '6kLDKAGeM7aGQ14wzy',
    [string]$EnvFile = (Join-Path $PSScriptRoot '..\.env'),
    [string]$OutputDir = (Join-Path $PSScriptRoot '..\outputs\B2A-STORY-001\bannerbear-variants')
)

$ErrorActionPreference = 'Stop'
$apiBase = 'https://api.bannerbear.com/v5'

function Get-ApiKey {
    if ($env:BANNERBEAR_API_KEY) { return $env:BANNERBEAR_API_KEY }
    $line = Get-Content -LiteralPath $EnvFile | Where-Object { $_ -match '^\s*BANNERBEAR_API_KEY\s*=' } | Select-Object -First 1
    if (-not $line) { throw 'BANNERBEAR_API_KEY não encontrada.' }
    $value = ($line -split '=', 2)[1].Trim().Trim('"').Trim("'")
    if (-not $value) { throw 'BANNERBEAR_API_KEY está vazia.' }
    $value
}

function Invoke-BbJson([string]$Method, [string]$Path, $Body = $null) {
    $params = @{ Uri="$apiBase$Path"; Method=$Method; Headers=@{Authorization="Bearer $script:key"} }
    if ($null -ne $Body) {
        $json = $Body | ConvertTo-Json -Depth 20 -Compress
        $params.ContentType = 'application/json; charset=utf-8'
        $params.Body = [Text.Encoding]::UTF8.GetBytes($json)
    }
    Invoke-RestMethod @params
}

function O([string]$Name, [hashtable]$Values) {
    $result = [ordered]@{ name=$Name }
    foreach ($entry in $Values.GetEnumerator()) { $result[$entry.Key] = $entry.Value }
    $result
}

function Variant([string]$Name, [array]$Objects) {
    [ordered]@{
        template = $TemplateUid
        formats = @('png')
        scale = 1
        metadata = "B2A-STORY-001 variant:$Name"
        modifications = [ordered]@{
            template = [ordered]@{ width=1080; height=1920; transparent=$false }
            objects = $Objects
        }
    }
}

$script:key = Get-ApiKey
$variants = [ordered]@{}

$variants['01-editorial-split'] = @(O 'photo' @{top=0;height=1040;width=1080;left=0;'background-position'='center'}; O 'panel' @{top=970;height=950;left=0;width=1080;opacity=1})

$variants['02-photo-dominant'] = @(
    O 'photo' @{top=0;height=1220;width=1080;left=0;'background-position'='center'}; O 'panel' @{top=1150;height=770;opacity=1}; O 'panel_rule' @{top=1150};
    O 'headline' @{top=1205;height=140;'font-size'=64}; O 'support' @{top=1370;height=80;'font-size'=27};
    O 'grid_top' @{top=1480}; O 'grid_mid' @{top=1542}; O 'grid_bottom' @{top=1605};
    O 'dot_1' @{top=1505}; O 'dot_2' @{top=1505}; O 'dot_3' @{top=1567}; O 'dot_4' @{top=1567};
    O 'alignment' @{top=1496;'font-size'=21}; O 'plumb' @{top=1496;'font-size'=21}; O 'openings' @{top=1558;'font-size'=21}; O 'compatibility' @{top=1558;'font-size'=21};
    O 'closing_1' @{top=1645;'font-size'=30}; O 'closing_2' @{top=1683;'font-size'=30}; O 'stage' @{top=1820}; O 'brand' @{top=1813}
)

$variants['03-technical-deep'] = @(
    O 'photo' @{top=0;height=900;width=1080;left=0;'background-position'='center'}; O 'panel' @{top=830;height=1090;opacity=1}; O 'panel_rule' @{top=830};
    O 'headline' @{top=900;height=190}; O 'support' @{top=1125;height=105};
    O 'grid_top' @{top=1280}; O 'grid_mid' @{top=1370}; O 'grid_bottom' @{top=1460};
    O 'dot_1' @{top=1318}; O 'dot_2' @{top=1318}; O 'dot_3' @{top=1408}; O 'dot_4' @{top=1408};
    O 'alignment' @{top=1308}; O 'plumb' @{top=1308}; O 'openings' @{top=1398}; O 'compatibility' @{top=1398};
    O 'closing_1' @{top=1520;'font-size'=38}; O 'closing_2' @{top=1568;'font-size'=38}; O 'stage' @{top=1818}; O 'brand' @{top=1810}
)

$variants['04-full-bleed-overlay'] = @(
    O 'photo' @{top=0;height=1920;width=1080;left=0;'background-position'='center'}; O 'panel' @{top=870;height=1050;opacity=.92}; O 'panel_rule' @{top=870};
    O 'headline' @{top=940;height=190}; O 'support' @{top=1160;height=105};
    O 'grid_top' @{top=1310}; O 'grid_mid' @{top=1390}; O 'grid_bottom' @{top=1470};
    O 'dot_1' @{top=1343}; O 'dot_2' @{top=1343}; O 'dot_3' @{top=1423}; O 'dot_4' @{top=1423};
    O 'alignment' @{top=1333}; O 'plumb' @{top=1333}; O 'openings' @{top=1413}; O 'compatibility' @{top=1413};
    O 'closing_1' @{top=1525;'font-size'=36}; O 'closing_2' @{top=1570;'font-size'=36}; O 'stage' @{top=1818}; O 'brand' @{top=1810}
)

$variants['05-framed-documental'] = @(
    O 'photo' @{left=72;top=190;width=936;height=750;'background-position'='center';'border-style'='solid';'border-color'='#C5A253';'border-width'=2};
    O 'panel' @{top=970;height=950;left=0;width=1080;opacity=1}; O 'gold_rule' @{top=85}; O 'tag_bg' @{top=105}; O 'tag' @{top=116};
    O 'headline' @{top=1010;height=180;'font-size'=70}; O 'support' @{top=1215;height=90;'font-size'=28};
    O 'grid_top' @{top=1340}; O 'grid_mid' @{top=1410}; O 'grid_bottom' @{top=1480};
    O 'dot_1' @{top=1369}; O 'dot_2' @{top=1369}; O 'dot_3' @{top=1439}; O 'dot_4' @{top=1439};
    O 'alignment' @{top=1360;'font-size'=22}; O 'plumb' @{top=1360;'font-size'=22}; O 'openings' @{top=1430;'font-size'=22}; O 'compatibility' @{top=1430;'font-size'=22};
    O 'closing_1' @{top=1530}; O 'closing_2' @{top=1570}; O 'stage' @{top=1818}; O 'brand' @{top=1810}; O 'panel_rule' @{top=970;opacity=0}
)

$variants['06-left-rail'] = @(
    O 'photo' @{left=0;top=0;width=1080;height=1920;'background-position'='center'}; O 'panel' @{left=0;top=0;width=690;height=1920;opacity=.94};
    O 'gold_rule' @{left=64;top=82}; O 'tag_bg' @{left=64;top=105;width=440}; O 'tag' @{left=82;top=116}; O 'panel_rule' @{left=64;top=310;width=562};
    O 'headline' @{left=64;top=365;width=562;height=300;'font-size'=64;'letter-spacing'=-1}; O 'support' @{left=64;top=710;width=562;height=170;'font-size'=27};
    O 'grid_top' @{left=64;top=930;width=562}; O 'grid_mid' @{left=64;top=1070;width=562}; O 'grid_bottom' @{left=64;top=1210;width=562};
    O 'dot_1' @{left=64;top=965}; O 'dot_2' @{left=340;top=965}; O 'dot_3' @{left=64;top=1105}; O 'dot_4' @{left=340;top=1105};
    O 'alignment' @{left=91;top=956;width=235;'font-size'=19;'letter-spacing'=1}; O 'plumb' @{left=367;top=956;width=220;'font-size'=19};
    O 'openings' @{left=91;top=1096;width=235;'font-size'=19}; O 'compatibility' @{left=367;top=1096;width=240;'font-size'=18;'letter-spacing'=0};
    O 'closing_1' @{left=64;top=1280;width=562;'font-size'=34}; O 'closing_2' @{left=64;top=1325;width=562;'font-size'=34};
    O 'stage' @{left=64;top=1815;width=400;'font-size'=19}; O 'brand' @{left=64;top=1735;width=400;'text-align'='left'}
)

$items = @()
foreach ($entry in $variants.GetEnumerator()) { $items += Variant $entry.Key $entry.Value }
$batch = Invoke-BbJson 'Post' '/batches' ([ordered]@{type='images'; items=$items})

$deadline = (Get-Date).AddSeconds(150)
while ($batch.status -eq 'pending' -and (Get-Date) -lt $deadline) {
    Start-Sleep -Seconds 3
    $batch = Invoke-BbJson 'Get' "/batches/$($batch.uid)"
}
if ($batch.status -ne 'completed') { throw "Lote não concluído. Status: $($batch.status)" }

New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
$names = @($variants.Keys)
$results = @()
for ($i=0; $i -lt $batch.items.Count; $i++) {
    $item = $batch.items[$i]
    $name = $names[$i]
    if ($item.status -ne 'completed') { throw "Falha na variação $name`: $($item.error)" }
    $path = Join-Path $OutputDir "$name.png"
    Invoke-WebRequest -Uri $item.files.png -OutFile $path
    $results += [ordered]@{name=$name; image_uid=$item.uid; output=$path}
}

[ordered]@{batch_uid=$batch.uid; status=$batch.status; count=$results.Count; results=$results} | ConvertTo-Json -Depth 5
