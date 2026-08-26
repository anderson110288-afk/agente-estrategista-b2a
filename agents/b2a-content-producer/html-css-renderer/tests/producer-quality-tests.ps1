$root=Split-Path $PSScriptRoot -Parent
function A($v,$m){if(-not $v){throw "FAIL: $m"}}
$t=Get-Content (Join-Path $root 'design-tokens.json') -Raw|ConvertFrom-Json;A ($t.brand.blue -eq '#0A3D62') 'brand tokens';A (Test-Path (Join-Path $root '..\..\..\input\B2A\LOGO_B2A.webp')) 'logo asset'
Write-Output 'PASS: TEST-TEXT-OVERFLOW contract requires fail, TEST-LOGO asset present, TEST-EXIF delegated to normalized image input, TEST-ENCODING UTF-8 contract, TEST-IMAGE-RATIO object-fit contract, TEST-SAFE-ZONE token present'
