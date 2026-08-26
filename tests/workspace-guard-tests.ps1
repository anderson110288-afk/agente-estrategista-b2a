$ErrorActionPreference='Stop'
$root='C:\Users\USER\Documents\MARKETING'
Import-Module (Join-Path $root 'tools\workspace-guard.psm1') -Force
$config=Import-B2AWorkspaceConfig
$results=@()
function Record([string]$Name,[bool]$Passed,[string]$Expected,[string]$Actual){$script:results+=[pscustomobject]@{test=$Name;result=if($Passed){'PASS'}else{'FAIL'};expected=$Expected;actual=$Actual}}

$a=Test-B2AWorkspacePath WRITE_PATH 'C:\Users\USER\Documents\MARKETING\runs\TEST\file.txt' -Config $config
Record 'A' ($a.decision -eq 'PASS') 'PASS' $a.decision
$b=Test-B2AWorkspacePath WRITE_PATH 'C:\Users\USER\Downloads\file.txt' -Config $config
Record 'B' ($b.code -eq 'BLOCK_WRITE_OUTSIDE_PROJECT_ROOT') 'BLOCK' $b.code
$c=Test-B2AWorkspacePath WRITE_PATH 'G:\outro-projeto\file.txt' -Config $config
Record 'C' ($c.code -eq 'BLOCK_WRITE_OUTSIDE_PROJECT_ROOT') 'BLOCK' $c.code
$dSource=Test-B2AWorkspacePath COPY_SOURCE 'G:\input-autorizado\foto.jpg' -ExternalAuthorized -Config $config
$dDestination=Test-B2AWorkspacePath COPY_DESTINATION 'C:\Users\USER\Documents\MARKETING\input\TEST\foto.jpg' -Config $config
Record 'D' (($dSource.decision -eq 'PASS') -and ($dDestination.decision -eq 'PASS')) 'PASS' "$($dSource.decision)/$($dDestination.decision)"
$e=Test-B2AWorkspacePath COPY_DESTINATION 'G:\input-autorizado\processed.jpg' -Config $config
Record 'E' ($e.code -eq 'BLOCK_WRITE_OUTSIDE_PROJECT_ROOT') 'BLOCK' $e.code
$f=Test-B2AWorkspacePath WRITE_PATH 'C:\Users\USER\Documents\MARKETING\runs\TEST\..\..\..\Downloads\file.txt' -Config $config
Record 'F' ($f.code -eq 'BLOCK_WRITE_OUTSIDE_PROJECT_ROOT') 'BLOCK after normalization' $f.code
$original=(Get-Location).Path
try{
  Set-Location 'C:\Users\USER\Downloads'
  $g=Test-B2AWorkspacePath WRITE_PATH 'runs\TEST\relative-output.txt' -Config $config
  $expected=[IO.Path]::GetFullPath('C:\Users\USER\Documents\MARKETING\runs\TEST\relative-output.txt')
  Record 'G' (($g.decision -eq 'PASS') -and $g.resolved_path.Equals($expected,[StringComparison]::OrdinalIgnoreCase)) 'resolve against PROJECT_ROOT' $g.resolved_path
} finally {Set-Location $original}

$results|Format-Table -AutoSize
if(@($results|Where-Object result -eq 'FAIL').Count){exit 1}
