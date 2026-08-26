param(
 [string]$EnvFile=(Join-Path $PSScriptRoot '..\.env'),
 [string]$PhotoPath=(Join-Path $PSScriptRoot '..\..\..\input\CR\alvenaria\foto01.jpg'),
 [string]$OutputPath=(Join-Path $PSScriptRoot '..\outputs\B2A-STORY-003\B2A-STORY-003.png')
)
$ErrorActionPreference='Stop';$api='https://api.bannerbear.com/v5'
$line=Get-Content $EnvFile|Where-Object{$_ -match '^\s*BANNERBEAR_API_KEY\s*='}|Select-Object -First 1
if(!$line){throw 'BANNERBEAR_API_KEY ausente'};$key=($line-split '=',2)[1].Trim().Trim('"').Trim("'");$headers=@{Authorization="Bearer $key"}
function Bb([string]$Method,[string]$Path,$Body=$null){$p=@{Uri="$api$Path";Method=$Method;Headers=$headers};if($null-ne$Body){$json=$Body|ConvertTo-Json -Depth 20 -Compress;$p.ContentType='application/json; charset=utf-8';$p.Body=[Text.Encoding]::UTF8.GetBytes($json)};Invoke-RestMethod @p}
if(!(Test-Path $PhotoPath)){throw "Mídia ausente: $PhotoPath"}
$asset=Invoke-RestMethod -Uri "$api/assets" -Method Post -Headers $headers -ContentType 'image/jpeg' -InFile $PhotoPath

$method='M' + [char]0x00C9 + 'TODO B2A'
$first='O problema que voc' + [char]0x00EA + ' evita *hoje*'
$second='n' + [char]0x00E3 + 'o aparece no acabamento *amanh' + [char]0x00E3 + '*.'
$support='Na etapa de alvenaria, confer' + [char]0x00EA + 'ncias simples ajudam a evitar ajustes, retrabalhos e incompatibilidades nas pr' + [char]0x00F3 + 'ximas fases da obra.'
$terms='ALINHAMENTO  ' + [char]0x2022 + '  PRUMO  ' + [char]0x2022 + '  DIMENS' + [char]0x00D5 + 'ES DOS V' + [char]0x00C3 + 'OS' + "`n" + 'N' + [char]0x00CD + 'VEIS  ' + [char]0x2022 + '  COMPATIBILIDADE COM INSTALA' + [char]0x00C7 + [char]0x00D5 + 'ES'
$close='Construir bem tamb' + [char]0x00E9 + 'm ' + [char]0x00E9 + ' antecipar.'
$stage='Obra C.R. ' + [char]0x2022 + ' Etapa de Alvenaria'
$name='B2A-STORY-003 ' + [char]0x2014 + ' Hoje organiza o amanh' + [char]0x00E3

$objects=@(
 [ordered]@{id='photo';name='photo';type='rectangle_image_container';left=0;top=0;width=1080;height=1080;'background-image'=$asset.url;'background-size'='cover';'background-position'='center';'ai-detect'='off';contrast=1.05;saturate=.96},
 [ordered]@{id='panel';name='panel';type='rectangle';left=0;top=970;width=1080;height=950;'background-color'='#0A3D62'},
 [ordered]@{id='gold_top';name='gold_top';type='rectangle';left=72;top=72;width=54;height=4;'background-color'='#C5A253'},
 [ordered]@{id='label_bg';name='label_bg';type='rectangle';left=72;top=98;width=210;height=45;'background-color'='#1A1A1A';opacity=.94},
 [ordered]@{id='label';name='label';type='text';left=88;top=108;width=185;height=28;text=$method;color='#FFFFFF';'font-family'='Inter';'font-size'=18;'font-weight'=700;'letter-spacing'=1.8},
 [ordered]@{id='first_bg';name='first_bg';type='rectangle';left=72;top=154;width=720;height=105;'background-color'='#0A3D62';opacity=.93},
 [ordered]@{id='first';name='first';type='text';left=94;top=174;width=680;height=66;text=$first;color='#FFFFFF';'color-secondary'='#C5A253';'font-family'='Montserrat';'font-family-secondary'='Montserrat';'font-size'=42;'font-weight'=600;'font-weight-secondary'=700;'line-height'=1.08;'text-fit'='auto_fit'},
 [ordered]@{id='transition';name='transition';type='rectangle';left=72;top=970;width=936;height=2;'background-color'='#C5A253'},
 [ordered]@{id='second';name='second';type='text';left=72;top=1025;width=936;height=175;text=$second;color='#FFFFFF';'color-secondary'='#C5A253';'font-family'='Montserrat';'font-family-secondary'='Montserrat';'font-size'=66;'font-weight'=700;'font-weight-secondary'=700;'line-height'=1.01;'text-fit'='auto_fit'},
 [ordered]@{id='support';name='support';type='text';left=72;top=1240;width=860;height=125;text=$support;color='#FFFFFF';opacity=.82;'font-family'='Inter';'font-size'=28;'font-weight'=400;'line-height'=1.35},
 [ordered]@{id='terms_top';name='terms_top';type='rectangle';left=72;top=1415;width=936;height=1;'background-color'='#FFFFFF';opacity=.24},
 [ordered]@{id='terms';name='terms';type='text';left=72;top=1444;width=936;height=82;text=$terms;color='#FFFFFF';opacity=.94;'font-family'='Inter';'font-size'=18;'font-weight'=600;'letter-spacing'=1;'line-height'=1.7;'text-align'='left'},
 [ordered]@{id='terms_bottom';name='terms_bottom';type='rectangle';left=72;top=1545;width=936;height=1;'background-color'='#FFFFFF';opacity=.24},
 [ordered]@{id='closing';name='closing';type='text';left=72;top=1615;width=760;height=55;text=$close;color='#FFFFFF';'font-family'='Montserrat';'font-size'=36;'font-weight'=700},
 [ordered]@{id='stage';name='stage';type='text';left=72;top=1815;width=500;height=32;text=$stage;color='#FFFFFF';opacity=.62;'font-family'='Inter';'font-size'=21;'font-weight'=400},
 [ordered]@{id='brand';name='brand';type='text';left=730;top=1808;width=278;height=40;text='B2A Engenharia';color='#FFFFFF';'font-family'='Montserrat';'font-size'=28;'font-weight'=700;'text-align'='right'}
)
$template=Bb Post '/image_templates' ([ordered]@{name=$name;description='Execu' + [char]0x00E7 + [char]0x00E3 + 'o fiel ao Art Direction Package B2A-STORY-003';tags=@('b2a','story-003');width=1080;height=1920;config=[ordered]@{objects=$objects}})
$render=Bb Post '/images' ([ordered]@{template=$template.uid;formats=@('png');scale=1;metadata='B2A-STORY-003 DRAFT';modifications=[ordered]@{template=[ordered]@{width=1080;height=1920;transparent=$false};objects=@([ordered]@{name='photo';'background-image'=$asset.url;'background-size'='cover';'background-position'='center';'ai-detect'='off'})}})
$deadline=(Get-Date).AddSeconds(90);while($render.status-eq'pending'-and(Get-Date)-lt$deadline){Start-Sleep 2;$render=Bb Get "/images/$($render.uid)"};if($render.status-ne'completed'){throw "Render: $($render.status)"}
New-Item -ItemType Directory -Force (Split-Path $OutputPath -Parent)|Out-Null;Invoke-WebRequest $render.files.png -OutFile $OutputPath
[ordered]@{template_uid=$template.uid;asset_uid=$asset.uid;image_uid=$render.uid;output=$OutputPath}|ConvertTo-Json
