[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)][string]$CommandText,
  [string[]]$MediaPath=@(),
  [string]$Context,
  [string]$JobId,
  [ValidateSet('STANDARD','DETAILED')][string]$Mode='STANDARD',
  [string]$Feedback,
  [ValidateSet('Codex','Mock')][string]$Runner='Codex',
  [switch]$Simulation
)
$ErrorActionPreference='Stop'
Import-Module (Join-Path $PSScriptRoot 'workspace-guard.psm1') -Force
Import-Module (Join-Path $PSScriptRoot 'state-manager.psm1') -Force
Import-Module (Join-Path $PSScriptRoot 'content-command-router.psm1') -Force
$config=Import-B2AWorkspaceConfig;$route=Resolve-B2AContentCommand $CommandText
if(-not$route.recognized){throw 'COMMAND_NOT_RECOGNIZED'}
if($route.action -in @('APPROVE','REMAKE','REJECT','CONTINUE')){
  $stateCommand=switch($route.action){'APPROVE'{'approve'}'REMAKE'{'feedback'}'REJECT'{'reject'}'CONTINUE'{'continue'}}
  & (Join-Path $PSScriptRoot 'pipeline-state.ps1') -Command $stateCommand -JobId $JobId -Feedback $Feedback
  return
}
if($Simulation){$Runner='Mock'}
if($route.mode-eq'DETAILED'){$Mode='DETAILED'}
if(-not$JobId){$JobId=New-B2AReadableJobId -Context "$CommandText $Context" -Config $config}
$mediaFiles=@()
foreach($candidate in $MediaPath){
  $resolved=Assert-B2AWorkspacePath READ_PATH $candidate -ExternalAuthorized -Config $config
  if(Test-Path $resolved -PathType Container){$mediaFiles+=@(Get-ChildItem $resolved -File|Where-Object{$_.Extension.ToLowerInvariant()-in @('.png','.jpg','.jpeg','.webp','.mp4','.mov')}|ForEach-Object{$_.FullName})}
  elseif(Test-Path $resolved -PathType Leaf){if([IO.Path]::GetExtension($resolved).ToLowerInvariant()-notin @('.png','.jpg','.jpeg','.webp','.mp4','.mov')){throw "UNSUPPORTED_MEDIA: $resolved"};$mediaFiles+=$resolved}
  else{throw "MEDIA_NOT_FOUND: $resolved"}
}
$mediaFiles=@($mediaFiles|Select-Object -Unique)
if($route.action-eq'PRODUCE' -and -not$mediaFiles.Count){throw 'MEDIA_REQUIRED'}
$state=& (Join-Path $PSScriptRoot 'create-job.ps1') -JobId $JobId -ExternalInputPath $mediaFiles -EditorialContext $Context
$runRoot=Assert-B2AWorkspacePath OUTPUT_DIRECTORY (Join-Path $config.runs_root $JobId) -Config $config
$requestPath=Assert-B2AWorkspacePath WRITE_PATH (Join-Path $runRoot 'JOB-REQUEST.json') -Config $config
$request=[ordered]@{job_id=$JobId;command=$CommandText;route=$route.action;pipeline='B2A_OFFICIAL_CONTENT_PIPELINE';mode=$Mode;runner=$Runner;context=$Context;context_role='JOB_CONTEXT_NOT_LAYOUT';media_count=$mediaFiles.Count;media=$mediaFiles;marketing_decides_need_and_opportunity=$true;editor_decides_final_format=$true;format_intent=$null;opportunity_policy=$(if($route.all_opportunities){'PRODUCE_ALL_VIABLE'}else{'SELECT_BEST_OPPORTUNITY'});output_contract=(Get-B2AFinalOutputContract);created_at=(Get-Date).ToString('o')}
$request|ConvertTo-Json -Depth 10|Set-Content $requestPath -Encoding UTF8
Add-B2AFilesystemManifestEntry -JobId $JobId -Path $requestPath -Type 'job_request' -Stage 'ROUTING' -Config $config
Update-B2AJobState -JobId $JobId -Changes @{operation_mode=$route.action} -EventStatus 'ROUTED' -Config $config|Out-Null
$preflight=& (Join-Path $PSScriptRoot 'workspace-preflight.ps1') -JobId $JobId;if($preflight.workspace_guard-ne'PASS'){throw 'BLOCKED_BY_WORKSPACE'}
$result=& (Join-Path $PSScriptRoot 'run-b2a-orchestration.ps1') -JobId $JobId -Runner $Runner
[pscustomobject]@{job_id=$JobId;entrypoint='invoke-b2a-content.ps1';route=$route.action;orchestration='FULLY_AUTOMATED';runner=$Runner;status=$result.status;marketing_output=$result.marketing_output;output_root=$result.output_root;technical_qa=$result.technical_qa;visual_qa=$result.visual_qa;state=(Get-B2AJobState -JobId $JobId -Config $config)}
