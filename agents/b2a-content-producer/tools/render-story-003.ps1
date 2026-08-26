Add-Type -AssemblyName System.Drawing
$W=1080;$H=1920;$bmp=New-Object Drawing.Bitmap($W,$H);$g=[Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode='HighQuality';$g.InterpolationMode='HighQualityBicubic';$g.TextRenderingHint='AntiAliasGridFit'
function B($h){New-Object Drawing.SolidBrush([Drawing.ColorTranslator]::FromHtml($h))};function F($s,$bold=$false){$st=if($bold){[Drawing.FontStyle]::Bold}else{[Drawing.FontStyle]::Regular};New-Object Drawing.Font('Segoe UI',$s,$st,[Drawing.GraphicsUnit]::Pixel)}
$navy=B '#0A3D62';$white=B '#FFFFFF';$gold=B '#C5A253';$graphite=B '#1A1A1A';$muted=New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(210,255,255,255));$soft=New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(158,255,255,255));$line=New-Object Drawing.Pen([Drawing.Color]::FromArgb(62,255,255,255),1)
$photoPath='C:\Users\USER\Documents\MARKETING\input\CR\alvenaria\foto01.jpg';$photo=[Drawing.Image]::FromFile($photoPath);$photoH=1080;$scale=[Math]::Max($W/$photo.Width,$photoH/$photo.Height);$sw=$W/$scale;$sh=$photoH/$scale;$sx=($photo.Width-$sw)*.56;$sy=($photo.Height-$sh)/2;$g.DrawImage($photo,[Drawing.RectangleF]::new(0,0,$W,$photoH),[Drawing.RectangleF]::new($sx,$sy,$sw,$sh),[Drawing.GraphicsUnit]::Pixel);$photo.Dispose()
$g.FillRectangle($navy,0,970,1080,950);$g.FillRectangle($gold,72,72,54,4);$g.FillRectangle($graphite,72,98,210,45)
$method='M'+[char]0x00C9+'TODO B2A';$g.DrawString($method,(F 18 $true),$white,88,108)
$plate=New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(238,10,61,98));$g.FillRectangle($plate,72,154,720,105)
$first='O problema que voc'+[char]0x00EA+' evita hoje';$g.DrawString($first,(F 42 $true),$white,[Drawing.RectangleF]::new(94,174,680,66))
$g.FillRectangle($gold,72,970,936,2)
$second='n'+[char]0x00E3+'o aparece no acabamento amanh'+[char]0x00E3+'.';$g.DrawString($second,(F 66 $true),$white,[Drawing.RectangleF]::new(72,1025,936,175))
$support='Na etapa de alvenaria, confer'+[char]0x00EA+'ncias simples ajudam a evitar ajustes, retrabalhos e incompatibilidades nas pr'+[char]0x00F3+'ximas fases da obra.';$g.DrawString($support,(F 28),$muted,[Drawing.RectangleF]::new(72,1240,860,130))
$g.DrawLine($line,72,1415,1008,1415);$terms='ALINHAMENTO  '+[char]0x2022+'  PRUMO  '+[char]0x2022+'  DIMENS'+[char]0x00D5+'ES DOS V'+[char]0x00C3+'OS'+"`n"+'N'+[char]0x00CD+'VEIS  '+[char]0x2022+'  COMPATIBILIDADE COM INSTALA'+[char]0x00C7+[char]0x00D5+'ES';$g.DrawString($terms,(F 18 $true),$white,[Drawing.RectangleF]::new(72,1444,936,82));$g.DrawLine($line,72,1545,1008,1545)
$close='Construir bem tamb'+[char]0x00E9+'m '+[char]0x00E9+' antecipar.';$g.DrawString($close,(F 36 $true),$white,72,1615)
$stage='Obra C.R. '+[char]0x2022+' Etapa de Alvenaria';$g.DrawString($stage,(F 21),$soft,72,1815);$g.DrawString('B2A Engenharia',(F 28 $true),$white,790,1808)
$out='C:\Users\USER\Documents\MARKETING\agents\b2a-content-producer\outputs\B2A-STORY-003\B2A-STORY-003.png';New-Item -ItemType Directory -Force (Split-Path $out -Parent)|Out-Null;$bmp.Save($out,[Drawing.Imaging.ImageFormat]::Png);$g.Dispose();$bmp.Dispose();$out
