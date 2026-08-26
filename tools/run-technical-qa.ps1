[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$JobId)
$ErrorActionPreference='Stop'
Import-Module (Join-Path $PSScriptRoot 'workspace-guard.psm1') -Force
Import-Module (Join-Path $PSScriptRoot 'state-manager.psm1') -Force
$config=Import-B2AWorkspaceConfig;$state=Get-B2AJobState -JobId $JobId -Config $config
$producerRoot=Split-Path $state.output_root -Parent
$manifest=Assert-B2AWorkspacePath READ_PATH (Join-Path $producerRoot 'PRODUCTION-MANIFEST.json') -Config $config
$report=Assert-B2AWorkspacePath WRITE_PATH (Join-Path $config.runs_root "$JobId\TECHNICAL-QA.json") -Config $config
$executor=Assert-B2AWorkspacePath READ_PATH (Join-Path $config.agents_root 'b2a-content-producer\html-css-renderer\technical-qa.js') -Config $config
$executorOutput=& node $executor --manifest $manifest --report $report
$exit=$LASTEXITCODE
if(-not(Test-Path $report)){throw 'TECHNICAL_QA_EXECUTOR_FAILED'}
Add-B2AFilesystemManifestEntry -JobId $JobId -Path $report -Type 'technical_qa' -Stage 'TECHNICAL_QA' -Config $config
$result=Get-Content $report -Raw|ConvertFrom-Json
if($exit -notin @(0,2)){throw 'TECHNICAL_QA_EXECUTOR_FAILED'}
$result
