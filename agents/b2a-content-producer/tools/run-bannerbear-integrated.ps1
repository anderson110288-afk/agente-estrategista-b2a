param(
 [string]$EnvFile=(Join-Path $PSScriptRoot '..\.env'),
 [string]$Photo01=(Join-Path $PSScriptRoot '..\..\..\input\CR\alvenaria\foto01.jpg'),
 [string]$Photo02=(Join-Path $PSScriptRoot '..\..\..\input\CR\alvenaria\foto02.jpg'),
 [string]$OutputDir=(Join-Path $PSScriptRoot '..\outputs\B2A-INTEGRATED-TEST-001')
)
$ErrorActionPreference='Stop'; $api='https://api.bannerbear.com/v5'
$line=Get-Content -LiteralPath $EnvFile|Where-Object{$_ -match '^\s*BANNERBEAR_API_KEY\s*='}|Select-Object -First 1
if(!$line){throw 'BANNERBEAR_API_KEY ausente'}
$key=($line-split '=',2)[1].Trim().Trim('"').Trim("'"); $headers=@{Authorization="Bearer $key"}
function Bb([string]$Method,[string]$Path,$Body=$null){$p=@{Uri="$api$Path";Method=$Method;Headers=$headers};if($null-ne$Body){$json=$Body|ConvertTo-Json -Depth 30 -Compress;$p.ContentType='application/json; charset=utf-8';$p.Body=[Text.Encoding]::UTF8.GetBytes($json)};Invoke-RestMethod @p}
if(!(Test-Path $Photo01)){throw "Mídia ausente: $Photo01"}; if(!(Test-Path $Photo02)){throw "Mídia ausente: $Photo02"}
$a1=Invoke-RestMethod -Uri "$api/assets" -Method Post -Headers $headers -ContentType 'image/jpeg' -InFile $Photo01
$a2=Invoke-RestMethod -Uri "$api/assets" -Method Post -Headers $headers -ContentType 'image/jpeg' -InFile $Photo02
$blue='#0A3D62';$graphite='#1A1A1A';$white='#FFFFFF';$gray='#6B6B6B';$gold='#C5A253'
$slides=@(
 [ordered]@{n='01';asset=$a2.url;bg=$blue;copy='O que vem depois da alvenaria começa a ser decidido agora.';sub='B2A Engenharia  •  Obra C.R. · Alvenaria';mode='cover'},
 [ordered]@{n='02';asset=$a1.url;bg=$white;copy='Primeiro, você vê as paredes subindo e os ambientes começando a tomar forma.';sub='';mode='cover'},
 [ordered]@{n='03';asset=$a1.url;bg=$blue;copy='Mas essa etapa não termina na parede. Ela prepara o caminho para instalações, esquadrias e acabamentos.';sub='';mode='split'},
 [ordered]@{n='04';asset=$a2.url;bg=$white;copy='Alinhamento, prumo, níveis e dimensões dos vãos precisam conversar com o que ainda será executado.';sub='';mode='technical'},
 [ordered]@{n='05';asset=$a1.url;bg=$blue;copy='Conferir antes de avançar ajuda a evitar ajustes, retrabalhos e incompatibilidades nas próximas fases.';sub='';mode='cover'},
 [ordered]@{n='06';asset=$a2.url;bg=$white;copy='Construir bem também é acompanhar cada etapa pensando na próxima.';sub='B2A Engenharia  •  Obra C.R. · Alvenaria';mode='cover'}
)
New-Item -ItemType Directory -Force -Path $OutputDir|Out-Null;$meta=@()
foreach($s in $slides){
 $objs=@()
 if($s.mode -eq 'technical'){
  $objs+=,[ordered]@{id='photo';name='photo';type='rectangle_image_container';left=72;top=72;width=936;height=470;'background-image'=$s.asset;'background-size'='cover';'background-position'='center';'ai-detect'='off'}
  $objs+=,[ordered]@{id='line';name='line';type='rectangle';left=72;top=570;width=56;height=4;'background-color'=$gold}
  $objs+=,[ordered]@{id='label';name='label';type='text';left=72;top=612;width=850;height=40;text='MÉTODO B2A';color=$blue;'font-family'='Inter';'font-size'=22;'font-weight'=700;'letter-spacing'=2}
  $objs+=,[ordered]@{id='copy';name='copy';type='text';left=72;top=690;width=860;height=230;text=$s.copy;color=$graphite;'font-family'='Montserrat';'font-size'=42;'font-weight'=700;'line-height'=1.08;'text-fit'='auto_fit'}
  $objs+=,[ordered]@{id='rule';name='rule';type='rectangle';left=72;top=1000;width=936;height=2;'background-color'=$blue}
 } elseif($s.mode -eq 'split') {
  $objs+=,[ordered]@{id='photo';name='photo';type='rectangle_image_container';left=0;top=0;width=1080;height=650;'background-image'=$s.asset;'background-size'='cover';'background-position'='center';'ai-detect'='off'}
  $objs+=,[ordered]@{id='panel';name='panel';type='rectangle';left=0;top=610;width=1080;height=740;'background-color'=$blue}
  $objs+=,[ordered]@{id='line';name='line';type='rectangle';left=72;top=682;width=56;height=4;'background-color'=$gold}
  $objs+=,[ordered]@{id='copy';name='copy';type='text';left=72;top=750;width=900;height=350;text=$s.copy;color=$white;'font-family'='Montserrat';'font-size'=45;'font-weight'=700;'line-height'=1.08;'text-fit'='auto_fit'}
 } else {
  $objs+=,[ordered]@{id='photo';name='photo';type='rectangle_image_container';left=0;top=0;width=1080;height=850;'background-image'=$s.asset;'background-size'='cover';'background-position'='center';'ai-detect'='off'}
  $panelColor=if($s.bg -eq $blue){$blue}else{$white}
  $textColor=if($s.bg -eq $blue){$white}else{$graphite}
  $objs+=,[ordered]@{id='panel';name='panel';type='rectangle';left=0;top=790;width=1080;height=560;'background-color'=$panelColor}
  $objs+=,[ordered]@{id='line';name='line';type='rectangle';left=72;top=852;width=56;height=4;'background-color'=$gold}
  $objs+=,[ordered]@{id='copy';name='copy';type='text';left=72;top=920;width=900;height=250;text=$s.copy;color=$textColor;'font-family'='Montserrat';'font-size'=46;'font-weight'=700;'line-height'=1.08;'text-fit'='auto_fit'}
  if($s.sub){$objs+=,[ordered]@{id='sub';name='sub';type='text';left=72;top=1260;width=900;height=36;text=$s.sub;color=$gray;'font-family'='Inter';'font-size'=20;'font-weight'=500}}
 }
 $tpl=Bb Post '/image_templates' ([ordered]@{name="B2A-INTEGRATED-TEST-001-$($s.n)";description='Integrated B2A editorial test slide';tags=@('b2a','integrated-test-001');width=1080;height=1350;config=[ordered]@{objects=$objs}})
 $render=Bb Post '/images' ([ordered]@{template=$tpl.uid;formats=@('png');scale=1;metadata="B2A-INTEGRATED-TEST-001 slide $($s.n)"})
 $deadline=(Get-Date).AddSeconds(90);while($render.status-eq'pending'-and(Get-Date)-lt$deadline){Start-Sleep 2;$render=Bb Get "/images/$($render.uid)"};if($render.status-ne'completed'){throw "Render slide $($s.n): $($render.status)"}
 $out=Join-Path $OutputDir "slide-$($s.n).png";Invoke-WebRequest $render.files.png -OutFile $out
 $meta+=,[ordered]@{slide=$s.n;template_uid=$tpl.uid;image_uid=$render.uid;output=$out}
}
$meta|ConvertTo-Json -Depth 5
