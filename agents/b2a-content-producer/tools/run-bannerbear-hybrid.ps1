$ErrorActionPreference='Stop';$api='https://api.bannerbear.com/v5';$envFile='agents/.env';$line=Get-Content $envFile|Where-Object{$_ -match '^\s*BANNERBEAR_API_KEY\s*='}|Select-Object -First 1;$key=($line-split '=',2)[1].Trim().Trim('"').Trim("'");$h=@{Authorization="Bearer $key"};$out='agents/b2a-content-producer/outputs/B2A-INTEGRATED-TEST-001';New-Item -ItemType Directory -Force $out|Out-Null
$a1=(Invoke-RestMethod -Uri "$api/assets" -Method Post -Headers $h -ContentType 'image/jpeg' -InFile 'input/CR/alvenaria/foto01.jpg').url
$a2=(Invoke-RestMethod -Uri "$api/assets" -Method Post -Headers $h -ContentType 'image/jpeg' -InFile 'input/CR/alvenaria/foto02.jpg').url
function Render($n,$asset,$first,$second,$support,$close){$body=[ordered]@{template='ax9mYepjJlOpg8bAnB';formats=@('png');scale=1;metadata="B2A-INTEGRATED-TEST-001 Bannerbear slide $n";modifications=[ordered]@{objects=@([ordered]@{name='photo';'background-image'=$asset;'background-size'='cover';'background-position'='center'},[ordered]@{name='first';text=$first},[ordered]@{name='second';text=$second},[ordered]@{name='support';text=$support},[ordered]@{name='closing';text=$close},[ordered]@{name='stage';text=$stage},[ordered]@{name='brand';text='B2A Engenharia'})}};$json=$body|ConvertTo-Json -Depth 20 -Compress;$r=Invoke-RestMethod -Uri "$api/images" -Method Post -Headers $h -ContentType 'application/json' -Body ([Text.Encoding]::UTF8.GetBytes($json));$d=(Get-Date).AddSeconds(90);while($r.status-eq'pending'-and(Get-Date)-lt$d){Start-Sleep 2;$r=Invoke-RestMethod -Uri "$api/images/$($r.uid)" -Headers $h};if($r.status-ne'completed'){throw "Bannerbear $n $($r.status)"};$p=Join-Path $out "slide-$n-bannerbear.png";Invoke-WebRequest $r.files.png -OutFile $p;return $p}
$stage='Obra C.R. ' + [char]0x2022 + ' Alvenaria'
$c1='O que vem depois da alvenaria come' + [char]0x00E7 + 'a a ser decidido agora.'
$c2='Primeiro, voc' + [char]0x00EA + ' v' + [char]0x00EA + ' as paredes subindo e os ambientes come' + [char]0x00E7 + 'ando a tomar forma.'
$c3='Mas essa etapa n' + [char]0x00E3 + 'o termina na parede.'
$c3b='Ela prepara o caminho para instala' + [char]0x00E7 + [char]0x00F5 + 'es, esquadrias e acabamentos.'
Render '01' $a2 $c1 '' '' ''|Out-Null
Render '02' $a1 $c2 '' '' ''|Out-Null
Render '03' $a1 $c3 $c3b '' ''|Out-Null
Write-Output 'Bannerbear slides 01-03 concluídos'
