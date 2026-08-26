param(
    [string]$EnvFile=(Join-Path $PSScriptRoot '..\.env'),
    [string]$PhotoPath='C:\Users\USER\Downloads\1000744922.jpg',
    [string]$OutputDir=(Join-Path $PSScriptRoot '..\outputs\B2A-STORY-002'),
    [string]$TemplateUid=''
)
$ErrorActionPreference='Stop'; $api='https://api.bannerbear.com/v5'
function Key { if($env:BANNERBEAR_API_KEY){return $env:BANNERBEAR_API_KEY}; $l=Get-Content $EnvFile|?{$_ -match '^\s*BANNERBEAR_API_KEY\s*='}|select -First 1; if(!$l){throw 'BANNERBEAR_API_KEY ausente'}; (($l-split '=',2)[1].Trim().Trim('"').Trim("'")) }
$script:key=Key
function Bb([string]$Method,[string]$Path,$Body=$null){$p=@{Uri="$api$Path";Method=$Method;Headers=@{Authorization="Bearer $script:key"}};if($null-ne$Body){$j=$Body|ConvertTo-Json -Depth 20 -Compress;$p.ContentType='application/json; charset=utf-8';$p.Body=[Text.Encoding]::UTF8.GetBytes($j)};Invoke-RestMethod @p}
function O([string]$n,[hashtable]$v){$r=[ordered]@{name=$n};$v.GetEnumerator()|%{$r[$_.Key]=$_.Value};$r}

if(!(Test-Path $PhotoPath)){throw "Foto ausente: $PhotoPath"}
$asset=Invoke-RestMethod -Uri "$api/assets" -Method Post -Headers @{Authorization="Bearer $script:key"} -ContentType 'image/jpeg' -InFile $PhotoPath

$voce='O QUE VOC' + [char]0x00CA + ' V' + [char]0x00CA
$engenharia='O QUE A ENGENHARIA V' + [char]0x00CA
$parede='Uma parede sendo constru' + [char]0x00ED + 'da.'
$virada='Uma etapa que precisa estar preparada' + "`n" + 'para tudo o que vem depois.'
$niveis='N' + [char]0x00CD + 'VEIS'; $inst='INSTALA' + [char]0x00C7 + [char]0x00D5 + 'ES'
$close='Engenharia tamb' + [char]0x00E9 + 'm ' + [char]0x00E9 + ' antecipar.'
$stage='Obra C.R. ' + [char]0x2022 + ' Alvenaria'
$name='B2A-STORY-002 ' + [char]0x2014 + ' Benchmark'

$objects=@(
 [ordered]@{id='photo';name='photo';type='rectangle_image_container';left=0;top=0;width=1080;height=1080;'background-image'=$asset.url;'background-size'='cover';'background-position'='center';'ai-detect'='off';contrast=1.04;saturate=.94},
 [ordered]@{id='panel';name='panel';type='rectangle';left=0;top=930;width=1080;height=990;'background-color'='#0A3D62'},
 [ordered]@{id='gold';name='gold';type='rectangle';left=72;top=76;width=54;height=5;'background-color'='#C5A253'},
 [ordered]@{id='see_label_bg';name='see_label_bg';type='rectangle';left=72;top=102;width=250;height=46;'background-color'='#1A1A1A';opacity=.86},
 [ordered]@{id='see_label';name='see_label';type='text';left=88;top=112;width=220;height=28;text=$voce;color='#FFFFFF';'font-family'='Inter';'font-size'=18;'font-weight'=700;'letter-spacing'=1.4},
 [ordered]@{id='see_text_bg';name='see_text_bg';type='rectangle';left=72;top=157;width=650;height=78;'background-color'='#0A3D62';opacity=.9},
 [ordered]@{id='see_text';name='see_text';type='text';left=92;top=172;width=620;height=48;text=$parede;color='#FFFFFF';'font-family'='Montserrat';'font-size'=34;'font-weight'=650},
 [ordered]@{id='turn_rule';name='turn_rule';type='rectangle';left=72;top=930;width=936;height=1;'background-color'='#C5A253'},
 [ordered]@{id='eng_label';name='eng_label';type='text';left=72;top=998;width=500;height=30;text=$engenharia;color='#C5A253';'font-family'='Inter';'font-size'=19;'font-weight'=700;'letter-spacing'=1.8},
 [ordered]@{id='eng_text';name='eng_text';type='text';left=72;top=1050;width=920;height=160;text=$virada;color='#FFFFFF';'font-family'='Montserrat';'font-size'=55;'font-weight'=700;'line-height'=1.05;'white-space'='pre-wrap';'text-fit'='auto_fit'},
 [ordered]@{id='grid_top';name='grid_top';type='rectangle';left=72;top=1290;width=936;height=1;'background-color'='#FFFFFF';opacity=.24},
 [ordered]@{id='grid_bottom';name='grid_bottom';type='rectangle';left=72;top=1405;width=936;height=1;'background-color'='#FFFFFF';opacity=.24},
 [ordered]@{id='d1';name='d1';type='rectangle';left=72;top=1338;width=7;height=7;'background-color'='#C5A253'},
 [ordered]@{id='d2';name='d2';type='rectangle';left=300;top=1338;width=7;height=7;'background-color'='#C5A253'},
 [ordered]@{id='d3';name='d3';type='rectangle';left=500;top=1338;width=7;height=7;'background-color'='#C5A253'},
 [ordered]@{id='d4';name='d4';type='rectangle';left=730;top=1338;width=7;height=7;'background-color'='#C5A253'},
 [ordered]@{id='alignment';name='alignment';type='text';left=92;top=1328;width=200;height=30;text='ALINHAMENTO';color='#FFFFFF';'font-family'='Inter';'font-size'=19;'font-weight'=700;'letter-spacing'=1},
 [ordered]@{id='openings';name='openings';type='text';left=320;top=1328;width=160;height=30;text='V' + [char]0x00C3 + 'OS';color='#FFFFFF';'font-family'='Inter';'font-size'=19;'font-weight'=700;'letter-spacing'=1},
 [ordered]@{id='levels';name='levels';type='text';left=520;top=1328;width=180;height=30;text=$niveis;color='#FFFFFF';'font-family'='Inter';'font-size'=19;'font-weight'=700;'letter-spacing'=1},
 [ordered]@{id='installations';name='installations';type='text';left=750;top=1328;width=250;height=30;text=$inst;color='#FFFFFF';'font-family'='Inter';'font-size'=19;'font-weight'=700;'letter-spacing'=1},
 [ordered]@{id='closing';name='closing';type='text';left=72;top=1480;width=780;height=60;text=$close;color='#FFFFFF';'font-family'='Montserrat';'font-size'=38;'font-weight'=700},
 [ordered]@{id='stage';name='stage';type='text';left=72;top=1815;width=480;height=32;text=$stage;color='#FFFFFF';opacity=.62;'font-family'='Inter';'font-size'=21},
 [ordered]@{id='brand';name='brand';type='text';left=730;top=1808;width=278;height=40;text='B2A Engenharia';color='#FFFFFF';'font-family'='Montserrat';'font-size'=28;'font-weight'=700;'text-align'='right'}
)
$tb=[ordered]@{name=$name;description='Benchmark B2A-STORY-002';tags=@('b2a','benchmark','story-002');width=1080;height=1920;config=[ordered]@{objects=$objects}}
if($TemplateUid){$tpl=Bb Patch "/image_templates/$TemplateUid" $tb}else{$tpl=Bb Post '/image_templates' $tb;$TemplateUid=$tpl.uid}

function V([string]$n,[array]$mods){[ordered]@{template=$TemplateUid;formats=@('png');scale=1;metadata="B2A-STORY-002 variant:$n";modifications=[ordered]@{template=[ordered]@{width=1080;height=1920;transparent=$false};objects=$mods}}}
$vs=[ordered]@{}
$vs['01-editorial-reveal']=@(O 'photo' @{top=0;height=1080};O 'panel' @{top=930;height=990})
$vs['02-photo-dominant']=@(O 'photo' @{top=0;height=1240};O 'panel' @{top=1090;height=830};O 'turn_rule' @{top=1090};O 'eng_label' @{top=1140};O 'eng_text' @{top=1185;height=140;'font-size'=48};O 'grid_top' @{top=1370};O 'grid_bottom' @{top=1460};O 'd1' @{top=1408};O 'd2' @{top=1408};O 'd3' @{top=1408};O 'd4' @{top=1408};O 'alignment' @{top=1398};O 'openings' @{top=1398};O 'levels' @{top=1398};O 'installations' @{top=1398};O 'closing' @{top=1510;'font-size'=35})
$vs['03-full-bleed']=@(O 'photo' @{top=0;height=1920};O 'panel' @{top=870;height=1050;opacity=.91};O 'turn_rule' @{top=870};O 'eng_label' @{top=940};O 'eng_text' @{top=990};O 'grid_top' @{top=1240};O 'grid_bottom' @{top=1360};O 'd1' @{top=1290};O 'd2' @{top=1290};O 'd3' @{top=1290};O 'd4' @{top=1290};O 'alignment' @{top=1280};O 'openings' @{top=1280};O 'levels' @{top=1280};O 'installations' @{top=1280};O 'closing' @{top=1430})
$vs['04-split-perspective']=@(O 'photo' @{left=430;top=0;width=650;height=1920;'background-position'='center'};O 'panel' @{left=0;top=0;width=650;height=1920;opacity=.96};O 'gold' @{left=58};O 'see_label_bg' @{left=58};O 'see_label' @{left=74};O 'see_text_bg' @{left=58;top=170;width=530;height=120};O 'see_text' @{left=78;top=190;width=490;height=90;'font-size'=32};O 'turn_rule' @{left=58;top=420;width=530};O 'eng_label' @{left=58;top=480;width=530};O 'eng_text' @{left=58;top=535;width=530;height=260;'font-size'=48};O 'grid_top' @{left=58;top=860;width=530};O 'grid_bottom' @{left=58;top=1110;width=530};O 'd1' @{left=58;top=910};O 'd2' @{left=320;top=910};O 'd3' @{left=58;top=1020};O 'd4' @{left=320;top=1020};O 'alignment' @{left=80;top=900;width=220};O 'openings' @{left=342;top=900;width=180};O 'levels' @{left=80;top=1010;width=200};O 'installations' @{left=342;top=1010;width=230};O 'closing' @{left=58;top=1210;width=530;height=100;'font-size'=32};O 'brand' @{left=58;top=1745;width=400;'text-align'='left'};O 'stage' @{left=58;top=1815})
$vs['05-minimal-documental']=@(O 'photo' @{left=72;top=245;width=936;height=700;'background-position'='center';'border-style'='solid';'border-color'='#C5A253';'border-width'=2};O 'panel' @{top=1010;height=910};O 'gold' @{top=75};O 'see_label_bg' @{top=105};O 'see_label' @{top=115};O 'see_text_bg' @{top=160;width=700};O 'see_text' @{top=175;width=660};O 'turn_rule' @{top=1010};O 'eng_label' @{top=1065};O 'eng_text' @{top=1110;height=150;'font-size'=50};O 'grid_top' @{top=1300};O 'grid_bottom' @{top=1410};O 'd1' @{top=1346};O 'd2' @{top=1346};O 'd3' @{top=1346};O 'd4' @{top=1346};O 'alignment' @{top=1336};O 'openings' @{top=1336};O 'levels' @{top=1336};O 'installations' @{top=1336};O 'closing' @{top=1480})

$items=@();$vs.GetEnumerator()|%{$items+=V $_.Key $_.Value};$batch=Bb Post '/batches' ([ordered]@{type='images';items=$items});$limit=(Get-Date).AddSeconds(150);while($batch.status-eq'pending'-and(Get-Date)-lt$limit){Start-Sleep 3;$batch=Bb Get "/batches/$($batch.uid)"};if($batch.status-ne'completed'){throw "Lote: $($batch.status)"}
New-Item -ItemType Directory -Force $OutputDir|Out-Null;$names=@($vs.Keys);$res=@();for($i=0;$i-lt$batch.items.Count;$i++){$it=$batch.items[$i];if($it.status-ne'completed'){throw "Falha $($names[$i])"};$path=Join-Path $OutputDir "$($names[$i]).png";Invoke-WebRequest $it.files.png -OutFile $path;$res+=[ordered]@{name=$names[$i];image_uid=$it.uid;output=$path}}
[ordered]@{template_uid=$TemplateUid;asset_uid=$asset.uid;batch_uid=$batch.uid;count=$res.Count;results=$res}|ConvertTo-Json -Depth 5
