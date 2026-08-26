[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$JobId,[ValidateSet('Codex','Mock')][string]$Runner='Codex')
$ErrorActionPreference='Stop'
Import-Module (Join-Path $PSScriptRoot 'workspace-guard.psm1') -Force
Import-Module (Join-Path $PSScriptRoot 'state-manager.psm1') -Force
$config=Import-B2AWorkspaceConfig;$state=Get-B2AJobState -JobId $JobId -Config $config
$technicalPath=Assert-B2AWorkspacePath READ_PATH (Join-Path $config.runs_root "$JobId\TECHNICAL-QA.json") -Config $config
$reportPath=Assert-B2AWorkspacePath WRITE_PATH (Join-Path $config.runs_root "$JobId\VISUAL-QA.json") -Config $config
if(-not(Test-Path $technicalPath)){throw 'TECHNICAL_QA_REQUIRED'}
$technical=Get-Content $technicalPath -Raw|ConvertFrom-Json;if($technical.status-ne'PASS'){throw 'TECHNICAL_QA_FAILED'}
$outputs=@(Get-ChildItem -LiteralPath $state.output_root -File|Where-Object{$_.Extension.ToLowerInvariant()-in @('.png','.jpg','.jpeg')})
if(-not $outputs.Count){throw 'VISUAL_QA_NO_OUTPUTS'}
if($Runner-eq'Mock'){
  [ordered]@{job_id=$JobId;status='PASS';refinement_owner='NONE';criteria=[ordered]@{hierarchy='PASS';legibility='PASS';crop='PASS';contrast='PASS';consistency='PASS';rhythm='PASS';art_direction_fidelity='PASS';branding='PASS';obvious_visual_errors='PASS'};findings=@('Technical runtime fixture inspected by deterministic mock adapter; not a commercial quality approval.');summary='Technical fixture is visually coherent and ready for human review.';runner='MOCK_TECHNICAL_TEST';checked_at=(Get-Date).ToString('o')}|ConvertTo-Json -Depth 8|Set-Content $reportPath -Encoding UTF8
}else{
  $schema=Assert-B2AWorkspacePath READ_PATH (Join-Path $config.project_root 'config\visual-qa.schema.json') -Config $config
  $direction=Assert-B2AWorkspacePath READ_PATH (Join-Path $config.agents_root "b2a-art-director\outputs\$JobId\ART-DIRECTION.md") -Config $config
  $prompt="Perform strict visual QA for B2A job $JobId. Read art direction at $direction and inspect every attached final image. Evaluate hierarchy, legibility, crop, contrast, consistency, rhythm, fidelity to direction, branding, and obvious visual errors. Do not inflate results. PASS only if publication draft quality is coherent. NEEDS_REFINEMENT must assign ART_DIRECTOR or PRODUCER. BLOCKED for an uninspectable or fundamentally invalid result. Return only the JSON matching the schema."
  $arguments=@('exec','--ephemeral','--skip-git-repo-check','--ignore-rules','-s','read-only','-C',[string]$config.project_root,'--output-schema',$schema,'-o',$reportPath,$prompt)
  foreach($output in $outputs){$arguments+=@('-i',$output.FullName)}
  & codex @arguments|Out-Host;if($LASTEXITCODE-ne0){throw 'VISUAL_QA_EXECUTOR_FAILED'}
}
if(-not(Test-Path $reportPath)){throw 'VISUAL_QA_REPORT_MISSING'}
$result=Get-Content $reportPath -Raw|ConvertFrom-Json
if($result.status-notin@('PASS','NEEDS_REFINEMENT','BLOCKED')){throw 'VISUAL_QA_INVALID_STATUS'}
Add-B2AFilesystemManifestEntry -JobId $JobId -Path $reportPath -Type 'visual_qa' -Stage 'VISUAL_QA' -Config $config
$result
