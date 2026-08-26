param(
    [string]$EnvFile = (Join-Path $PSScriptRoot '..\.env'),
    [string]$PhotoPath = 'C:\Users\USER\Downloads\1000744921.jpg',
    [string]$OutputPath = (Join-Path $PSScriptRoot '..\outputs\B2A-STORY-001\B2A-STORY-001-bannerbear.png'),
    [string]$TemplateUid = ''
)

$ErrorActionPreference = 'Stop'
$apiBase = 'https://api.bannerbear.com/v5'

function Get-ApiKey {
    if (-not [string]::IsNullOrWhiteSpace($env:BANNERBEAR_API_KEY)) { return $env:BANNERBEAR_API_KEY }
    if (-not (Test-Path -LiteralPath $EnvFile)) { throw "Arquivo de ambiente não encontrado: $EnvFile" }
    $line = Get-Content -LiteralPath $EnvFile | Where-Object { $_ -match '^\s*BANNERBEAR_API_KEY\s*=' } | Select-Object -First 1
    if (-not $line) { throw 'BANNERBEAR_API_KEY não encontrada.' }
    $value = ($line -split '=', 2)[1].Trim().Trim('"').Trim("'")
    if ([string]::IsNullOrWhiteSpace($value)) { throw 'BANNERBEAR_API_KEY está vazia.' }
    return $value
}

function Invoke-BannerbearJson([string]$Method, [string]$Path, $Body = $null) {
    $headers = @{ Authorization = "Bearer $script:apiKey" }
    $params = @{ Uri = "$apiBase$Path"; Method = $Method; Headers = $headers }
    if ($null -ne $Body) {
        $json = $Body | ConvertTo-Json -Depth 20 -Compress
        $params.ContentType = 'application/json; charset=utf-8'
        $params.Body = [System.Text.Encoding]::UTF8.GetBytes($json)
    }
    Invoke-RestMethod @params
}

if (-not (Test-Path -LiteralPath $PhotoPath)) { throw "Fotografia não encontrada: $PhotoPath" }
$script:apiKey = Get-ApiKey

# Construa caracteres fora de ASCII explicitamente para compatibilidade com Windows PowerShell 5.
$tagText = 'ACOMPANHAMENTO T' + [char]0x00C9 + 'CNICO'
$headlineText = 'O acabamento come' + [char]0x00E7 + "a`n*antes* do acabamento."
$supportText = 'Durante a execu' + [char]0x00E7 + [char]0x00E3 + 'o das alvenarias, cada detalhe precisa ser conferido antes de avan' + [char]0x00E7 + 'ar.'
$openingsText = 'V' + [char]0x00C3 + 'OS'
$compatibilityText = 'COMPATIBILIZA' + [char]0x00C7 + [char]0x00C3 + 'O'
$stageText = 'Obra C.R. ' + [char]0x2022 + ' Etapa de Alvenaria'
$templateName = 'B2A-STORY-001 ' + [char]0x2014 + ' Benchmark'
$templateDescription = 'Benchmark fixo do Produtor de Conte' + [char]0x00FA + 'do B2A.'

# Upload deduplicado da fotografia original, sem transformação.
$asset = Invoke-RestMethod -Uri "$apiBase/assets" -Method Post -Headers @{ Authorization = "Bearer $script:apiKey" } -ContentType 'image/jpeg' -InFile $PhotoPath

$objects = @(
    [ordered]@{ id='photo'; name='photo'; type='rectangle_image_container'; left=0; top=0; width=1080; height=1040; 'background-image'=$asset.url; 'background-size'='cover'; 'background-position'='center'; 'ai-detect'='off'; contrast=1.04; saturate=0.94 },
    [ordered]@{ id='panel'; name='panel'; type='rectangle'; left=0; top=970; width=1080; height=950; 'background-color'='#0A3D62' },
    [ordered]@{ id='gold_rule'; name='gold_rule'; type='rectangle'; left=72; top=82; width=56; height=5; 'background-color'='#C5A253' },
    [ordered]@{ id='tag_bg'; name='tag_bg'; type='rectangle'; left=72; top=105; width=440; height=54; 'background-color'='#0A3D62'; opacity=0.94 },
    [ordered]@{ id='tag'; name='tag'; type='text'; left=90; top=116; width=410; height=36; text=$tagText; color='#FFFFFF'; 'font-family'='Montserrat'; 'font-size'=24; 'font-weight'=700; 'line-height'=1; 'white-space'='nowrap' },
    [ordered]@{ id='panel_rule'; name='panel_rule'; type='rectangle'; left=72; top=970; width=936; height=1; 'background-color'='#FFFFFF'; opacity=0.28 },
    [ordered]@{ id='headline'; name='headline'; type='text'; left=72; top=1034; width=936; height=176; text=$headlineText; color='#FFFFFF'; 'color-secondary'='#C5A253'; 'font-family'='Montserrat'; 'font-family-secondary'='Montserrat'; 'font-size'=78; 'font-weight'=700; 'font-weight-secondary'=700; 'line-height'=0.98; 'letter-spacing'=-2; 'white-space'='pre-wrap'; 'text-fit'='auto_fit' },
    [ordered]@{ id='support'; name='support'; type='text'; left=72; top=1240; width=900; height=100; text=$supportText; color='#FFFFFF'; opacity=0.84; 'font-family'='Inter'; 'font-size'=31; 'font-weight'=400; 'line-height'=1.34; 'white-space'='normal' },
    [ordered]@{ id='grid_top'; name='grid_top'; type='rectangle'; left=72; top=1385; width=936; height=1; 'background-color'='#FFFFFF'; opacity=0.28 },
    [ordered]@{ id='grid_mid'; name='grid_mid'; type='rectangle'; left=72; top=1458; width=936; height=1; 'background-color'='#FFFFFF'; opacity=0.16 },
    [ordered]@{ id='grid_bottom'; name='grid_bottom'; type='rectangle'; left=72; top=1532; width=936; height=1; 'background-color'='#FFFFFF'; opacity=0.28 },
    [ordered]@{ id='dot_1'; name='dot_1'; type='rectangle'; left=72; top=1416; width=8; height=8; 'background-color'='#C5A253' },
    [ordered]@{ id='dot_2'; name='dot_2'; type='rectangle'; left=560; top=1416; width=8; height=8; 'background-color'='#C5A253' },
    [ordered]@{ id='dot_3'; name='dot_3'; type='rectangle'; left=72; top=1489; width=8; height=8; 'background-color'='#C5A253' },
    [ordered]@{ id='dot_4'; name='dot_4'; type='rectangle'; left=560; top=1489; width=8; height=8; 'background-color'='#C5A253' },
    [ordered]@{ id='alignment'; name='alignment'; type='text'; left=99; top=1407; width=390; height=36; text='ALINHAMENTO'; color='#FFFFFF'; 'font-family'='Inter'; 'font-size'=24; 'font-weight'=700; 'letter-spacing'=2 },
    [ordered]@{ id='plumb'; name='plumb'; type='text'; left=587; top=1407; width=390; height=36; text='PRUMO'; color='#FFFFFF'; 'font-family'='Inter'; 'font-size'=24; 'font-weight'=700; 'letter-spacing'=2 },
    [ordered]@{ id='openings'; name='openings'; type='text'; left=99; top=1480; width=390; height=36; text=$openingsText; color='#FFFFFF'; 'font-family'='Inter'; 'font-size'=24; 'font-weight'=700; 'letter-spacing'=2 },
    [ordered]@{ id='compatibility'; name='compatibility'; type='text'; left=587; top=1480; width=410; height=36; text=$compatibilityText; color='#FFFFFF'; 'font-family'='Inter'; 'font-size'=24; 'font-weight'=700; 'letter-spacing'=1.5; 'text-fit'='auto_fit' },
    [ordered]@{ id='closing_1'; name='closing_1'; type='text'; left=72; top=1572; width=700; height=44; text='Controle agora.'; color='#FFFFFF'; 'font-family'='Inter'; 'font-size'=33; 'font-weight'=700 },
    [ordered]@{ id='closing_2'; name='closing_2'; type='text'; left=72; top=1612; width=700; height=44; text='Menos retrabalho depois.'; color='#FFFFFF'; opacity=0.76; 'font-family'='Inter'; 'font-size'=33; 'font-weight'=400 },
    [ordered]@{ id='stage'; name='stage'; type='text'; left=72; top=1814; width=530; height=35; text=$stageText; color='#FFFFFF'; opacity=0.62; 'font-family'='Inter'; 'font-size'=21; 'font-weight'=400 },
    [ordered]@{ id='brand'; name='brand'; type='text'; left=740; top=1807; width=268; height=46; text='B2A Engenharia'; color='#FFFFFF'; 'font-family'='Montserrat'; 'font-size'=28; 'font-weight'=700; 'text-align'='right' }
)

$templateBody = [ordered]@{
    name = $templateName
    description = $templateDescription
    tags = @('b2a', 'benchmark', 'story')
    width = 1080
    height = 1920
    config = [ordered]@{ objects = $objects }
}
if ([string]::IsNullOrWhiteSpace($TemplateUid)) {
    $template = Invoke-BannerbearJson 'Post' '/image_templates' $templateBody
} else {
    $template = Invoke-BannerbearJson 'Patch' "/image_templates/$TemplateUid" $templateBody
}

$renderBody = [ordered]@{
    template = $template.uid
    formats = @('png')
    scale = 1
    metadata = 'B2A-STORY-001 Bannerbear benchmark'
    modifications = [ordered]@{
        template = [ordered]@{ width=1080; height=1920; transparent=$false }
        objects = @([ordered]@{ name='photo'; 'background-image'=$asset.url; 'ai-detect'='off'; 'background-size'='cover'; 'background-position'='center' })
    }
}
$image = Invoke-BannerbearJson 'Post' '/images' $renderBody

$deadline = (Get-Date).AddSeconds(90)
while ($image.status -eq 'pending' -and (Get-Date) -lt $deadline) {
    Start-Sleep -Seconds 2
    $image = Invoke-BannerbearJson 'Get' "/images/$($image.uid)"
}
if ($image.status -ne 'completed') { throw "Renderização não concluída. Status: $($image.status)" }

$outputDir = Split-Path -Parent $OutputPath
New-Item -ItemType Directory -Force -Path $outputDir | Out-Null
Invoke-WebRequest -Uri $image.files.png -OutFile $OutputPath

[ordered]@{
    template_uid = $template.uid
    asset_uid = $asset.uid
    image_uid = $image.uid
    status = $image.status
    output = $OutputPath
} | ConvertTo-Json
