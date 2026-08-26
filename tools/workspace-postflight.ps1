[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$JobId,[string[]]$ObservedPath=@())
$ErrorActionPreference='Stop'
Import-Module (Join-Path $PSScriptRoot 'workspace-guard.psm1') -Force
Import-Module (Join-Path $PSScriptRoot 'state-manager.psm1') -Force
$config=Import-B2AWorkspaceConfig
$runRoot=Assert-B2AWorkspacePath OUTPUT_DIRECTORY (Join-Path $config.runs_root $JobId) -Config $config
$statePath=Assert-B2AWorkspacePath READ_PATH (Join-Path $runRoot 'STATE.json') -Config $config
$manifestPath=Assert-B2AWorkspacePath READ_PATH (Join-Path $runRoot 'FILESYSTEM-MANIFEST.json') -Config $config
if(-not(Test-Path -LiteralPath $statePath)){throw "STATE_INVALID_WORKSPACE: STATE.json not found: $JobId"}
if(-not(Test-Path -LiteralPath $manifestPath)){throw "JOB_WORKSPACE_VIOLATION: FILESYSTEM-MANIFEST.json not found: $JobId"}
$state=Get-B2AJobState -JobId $JobId -Config $config
$manifest=Get-Content -LiteralPath $manifestPath -Raw|ConvertFrom-Json
$canonical=Resolve-B2AWorkspacePath $config.project_root -Config $config
if(-not (Resolve-B2AWorkspacePath $state.project_root -Config $config).Equals($canonical,[StringComparison]::OrdinalIgnoreCase)){throw 'STATE_INVALID_WORKSPACE: project_root changed'}
$paths=@($manifest.artifacts|ForEach-Object{$_.path})+@($ObservedPath)
$violations=@()
foreach($path in $paths){$check=Test-B2AWorkspacePath WRITE_PATH ([string]$path) -Config $config;if($check.decision -ne 'PASS'){$violations+=$check.resolved_path}}
$result=[ordered]@{job_id=$JobId;project_root=$canonical;external_writes=$violations.Count;violations=$violations;workspace_guard=if($violations.Count){'FAIL'}else{'PASS'};checked_at=(Get-Date).ToString('o')}
$reportPath=Assert-B2AWorkspacePath WRITE_PATH (Join-Path $runRoot 'WORKSPACE-POSTFLIGHT.json') -Config $config
$result|ConvertTo-Json -Depth 8|Set-Content -LiteralPath $reportPath -Encoding UTF8
Add-B2AFilesystemManifestEntry -JobId $JobId -Path $reportPath -Type 'postflight_report' -Stage 'WORKSPACE_POSTFLIGHT' -Config $config
if($violations.Count){throw "JOB_WORKSPACE_VIOLATION: $($violations -join ', ')"}
[pscustomobject]$result
