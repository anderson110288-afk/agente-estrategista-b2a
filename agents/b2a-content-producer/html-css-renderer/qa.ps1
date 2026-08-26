param([Parameter(Mandatory=$true)][string]$OutputDir,[string]$Logo='input/B2A/LOGO_B2A.webp')
$ErrorActionPreference='Stop';Add-Type -AssemblyName System.Drawing
$files=@(Get-ChildItem $OutputDir -File -Filter *.png);if($files.Count -eq 0){throw 'MISSING_OUTPUT'}
$issues=@();foreach($f in $files){$im=[Drawing.Image]::FromFile($f.FullName);if($im.Width -ne 1080 -or $im.Height -ne 1350){$issues+='INVALID_DIMENSIONS:'+ $f.Name};$im.Dispose()}
if(-not(Test-Path $Logo)){$issues+='MISSING_LOGO_ASSET'}
if($issues.Count){$issues|ForEach-Object{Write-Output $_};exit 1};Write-Output "TECHNICAL_QA PASS ($($files.Count) files; dimensions and logo asset checked)"
