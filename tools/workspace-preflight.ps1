[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$JobId)
$ErrorActionPreference='Stop'
Import-Module (Join-Path $PSScriptRoot 'workspace-guard.psm1') -Force
Import-Module (Join-Path $PSScriptRoot 'state-manager.psm1') -Force
$config=Import-B2AWorkspaceConfig
$runRoot=Assert-B2AWorkspacePath OUTPUT_DIRECTORY (Join-Path $config.runs_root $JobId) -Config $config
$statePath=Assert-B2AWorkspacePath READ_PATH (Join-Path $runRoot 'STATE.json') -Config $config
if(-not(Test-Path -LiteralPath $statePath -PathType Leaf)){throw "STATE_INVALID_WORKSPACE: STATE.json not found: $JobId"}
$state=Get-B2AJobState -JobId $JobId -Config $config
$canonical=Resolve-B2AWorkspacePath $config.project_root -Config $config
$persisted=Resolve-B2AWorkspacePath $state.project_root -Config $config
if(-not $persisted.Equals($canonical,[StringComparison]::OrdinalIgnoreCase)){throw 'STATE_INVALID_WORKSPACE: project_root is immutable'}
foreach($field in @('input_root','output_root','work_root')){[void](Assert-B2AWorkspacePath OUTPUT_DIRECTORY ([string]$state.$field) -Config $config)}
$result=[ordered]@{project_root=$canonical;job_id=$JobId;input_root=$state.input_root;output_root=$state.output_root;work_root=$state.work_root;write_boundary=$canonical;workspace_guard='PASS';checked_at=(Get-Date).ToString('o')}
$reportPath=Assert-B2AWorkspacePath WRITE_PATH (Join-Path $runRoot 'WORKSPACE-PREFLIGHT.json') -Config $config
$result|ConvertTo-Json -Depth 6|Set-Content -LiteralPath $reportPath -Encoding UTF8
$state=Update-B2AJobState -JobId $JobId -Changes @{current_stage='WORKSPACE_PREFLIGHT';next_action='INGESTION'} -EventStatus 'PASS' -Config $config
Add-B2AFilesystemManifestEntry -JobId $JobId -Path $reportPath -Type 'preflight_report' -Stage 'WORKSPACE_PREFLIGHT' -Config $config
[pscustomobject]$result
