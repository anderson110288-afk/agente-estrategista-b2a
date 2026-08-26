$ErrorActionPreference='Stop'
$projectRoot=Split-Path $PSScriptRoot -Parent
Import-Module (Join-Path $projectRoot 'tools\workspace-guard.psm1') -Force
Import-Module (Join-Path $projectRoot 'tools\content-command-router.psm1') -Force
$config=Import-B2AWorkspaceConfig

function Assert-Pass([bool]$Condition,[string]$Message){if(-not $Condition){throw "FAIL: $Message"}}

$content='conte'+[char]0x00FA+'do'
$contents='conte'+[char]0x00FA+'dos'
$doIt='Fa'+[char]0x00E7+'a'
$commands=@(
  "Produza $content com estas imagens.",
  "Crie $content com essas fotos.",
  "$doIt posts com essas imagens.",
  "Produza os $contents dessa obra.",
  "Use essas fotos para criar $content.",
  "Crie $content B2A com esse material."
)
$routes=@($commands|ForEach-Object{Resolve-B2AContentCommand $_})
Assert-Pass (-not($routes.recognized -contains $false)) 'uma variação natural não foi reconhecida'
Assert-Pass (-not($routes.action -contains 'UNKNOWN')) 'uma variação não roteou para PRODUCE'

$prefix='B2A-ONE-COMMAND-TEST'
$existing=@(Get-ChildItem -LiteralPath $config.runs_root -Directory -Filter "$prefix-*"|ForEach-Object{if($_.Name-match '-(\d{3})$'){[int]$Matches[1]}})
$number=if($existing.Count){($existing|Measure-Object -Maximum).Maximum+1}else{1}
$jobId='{0}-{1:D3}' -f $prefix,([int]$number)
$context='Reforma conclu'+[char]0x00ED+'da pela B2A; contexto editorial simulado para teste de roteamento.'
$logo=Join-Path $config.input_root 'B2A\LOGO_B2A.webp'
$result=& (Join-Path $projectRoot 'tools\invoke-b2a-content.ps1') -CommandText $commands[0] -MediaPath $logo -Context $context -JobId $jobId -Simulation

$runRoot=Join-Path $config.runs_root $jobId
$request=Get-Content -LiteralPath (Join-Path $runRoot 'JOB-REQUEST.json') -Raw|ConvertFrom-Json
$manifest=Get-Content -LiteralPath (Join-Path $runRoot 'INPUT-MANIFEST.json') -Raw|ConvertFrom-Json
$state=Get-Content -LiteralPath (Join-Path $runRoot 'STATE.json') -Raw|ConvertFrom-Json
$postflight=Get-Content -LiteralPath (Join-Path $runRoot 'WORKSPACE-POSTFLIGHT.json') -Raw|ConvertFrom-Json
$contract=Get-B2AFinalOutputContract

$checks=[ordered]@{
  A=($result.orchestration -eq 'FULLY_AUTOMATED' -and $request.media_count -eq 1)
  B=($request.context -eq $context -and @($manifest.items|Where-Object{$_.original_path -eq 'chat://user-context'}).Count -eq 1)
  C=($request.editor_decides_format -and $null -eq $request.requested_format)
  D=($contract.html_css_role -eq 'EDITABLE_SOURCE_AND_RENDER_ENGINE' -and $contract.CAROUSEL -contains 'png')
  E=($postflight.workspace_guard -eq 'PASS' -and $postflight.external_writes -eq 0)
  F=(Test-Path -LiteralPath (Join-Path $runRoot 'STATE.json'))
  G=($state.final_status -eq 'DRAFT_READY_FOR_HUMAN_REVIEW')
}
foreach($entry in $checks.GetEnumerator()){Assert-Pass $entry.Value "teste $($entry.Key)"}

$checks.GetEnumerator()|ForEach-Object{[pscustomobject]@{test=$_.Key;result='PASS'}}|Format-Table -AutoSize
Write-Output "JOB: $jobId"
Write-Output 'MEDIA INGESTION: PASS'
Write-Output 'NO COMMERCIAL CONTENT GENERATED: PASS'
