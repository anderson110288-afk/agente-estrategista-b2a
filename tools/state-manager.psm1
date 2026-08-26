$ErrorActionPreference='Stop'
Import-Module (Join-Path $PSScriptRoot 'workspace-guard.psm1')

function Write-B2AStateFile {
  param([Parameter(Mandatory=$true)][string]$Path,[Parameter(Mandatory=$true)]$State)
  $json=$State|ConvertTo-Json -Depth 12
  for($attempt=1;$attempt-le20;$attempt++){
    try{$json|Set-Content -LiteralPath $Path -Encoding UTF8;return}catch [IO.IOException]{if($attempt-eq20){throw};Start-Sleep -Milliseconds 150}
  }
}

function Get-B2AStatePath {
  param([Parameter(Mandatory=$true)][string]$JobId,[psobject]$Config=(Import-B2AWorkspaceConfig))
  Assert-B2AWorkspacePath WRITE_PATH (Join-Path ([string]$Config.runs_root) "$JobId\STATE.json") -Config $Config
}

function Get-B2AJobState {
  [CmdletBinding()]
  param([Parameter(Mandatory=$true)][string]$JobId,[psobject]$Config=(Import-B2AWorkspaceConfig))
  $path=Get-B2AStatePath -JobId $JobId -Config $Config
  if(-not(Test-Path -LiteralPath $path)){throw "STATE_NOT_FOUND: $JobId"}
  $state=Get-Content -LiteralPath $path -Raw|ConvertFrom-Json
  $canonical=Resolve-B2AWorkspacePath $Config.project_root -Config $Config
  if(-not(Resolve-B2AWorkspacePath $state.project_root -Config $Config).Equals($canonical,[StringComparison]::OrdinalIgnoreCase)){throw 'STATE_INVALID_WORKSPACE: project_root changed'}
  Assert-B2AWorkspacePath OUTPUT_DIRECTORY $state.output_root -Config $Config|Out-Null
  $state
}

function Initialize-B2AJobState {
  [CmdletBinding()]
  param(
    [Parameter(Mandatory=$true)][string]$JobId,
    [Parameter(Mandatory=$true)][string]$InputRoot,
    [Parameter(Mandatory=$true)][string]$OutputRoot,
    [Parameter(Mandatory=$true)][string]$WorkRoot,
    [psobject]$Config=(Import-B2AWorkspaceConfig)
  )
  $path=Get-B2AStatePath -JobId $JobId -Config $Config
  if(Test-Path -LiteralPath $path){throw "STATE_INVALID_WORKSPACE: job already exists: $JobId"}
  $now=(Get-Date).ToString('o')
  $state=[ordered]@{
    job_id=$JobId;project_root=[string]$Config.project_root;input_root=(Assert-B2AWorkspacePath OUTPUT_DIRECTORY $InputRoot -Config $Config);output_root=(Assert-B2AWorkspacePath OUTPUT_DIRECTORY $OutputRoot -Config $Config);work_root=(Assert-B2AWorkspacePath TEMP_DIRECTORY $WorkRoot -Config $Config)
    current_stage='JOB_CREATED';operation_mode='UNSET';marketing_status='NOT_STARTED';editorial_status='NOT_STARTED';art_direction_status='NOT_STARTED';production_status='NOT_STARTED';technical_qa_status='NOT_STARTED';visual_qa_status='NOT_STARTED';human_review_status='NOT_STARTED';final_status='NOT_READY';next_action='WORKSPACE_PREFLIGHT';refinement_count=0;last_error=$null;created_at=$now;updated_at=$now
    stage_history=@([ordered]@{stage='JOB_CREATED';status='PASS';at=$now})
  }
  Write-B2AStateFile -Path $path -State $state
  [pscustomobject]$state
}

function Update-B2AJobState {
  [CmdletBinding()]
  param(
    [Parameter(Mandatory=$true)][string]$JobId,
    [Parameter(Mandatory=$true)][hashtable]$Changes,
    [string]$EventStatus,
    [psobject]$Config=(Import-B2AWorkspaceConfig)
  )
  $state=Get-B2AJobState -JobId $JobId -Config $Config
  $immutable=@('job_id','project_root','input_root','output_root','work_root','created_at')
  $allowed=@('current_stage','operation_mode','marketing_status','editorial_status','art_direction_status','production_status','technical_qa_status','visual_qa_status','human_review_status','final_status','next_action','refinement_count','last_error','feedback_status','feedback','refinement_owner')
  foreach($key in $Changes.Keys){
    if($key -in $immutable){throw "STATE_IMMUTABLE_FIELD: $key"}
    if($key -notin $allowed){throw "STATE_UNKNOWN_FIELD: $key"}
    if($state.PSObject.Properties.Name -contains $key){$state.$key=$Changes[$key]}else{$state|Add-Member -NotePropertyName $key -NotePropertyValue $Changes[$key]}
  }
  $now=(Get-Date).ToString('o');$state.updated_at=$now
  if($Changes.ContainsKey('current_stage')){
    $history=@($state.stage_history)
    $history+=[pscustomobject]@{stage=[string]$Changes.current_stage;status=if($EventStatus){$EventStatus}else{'ENTERED'};at=$now}
    $state.stage_history=$history
  }
  $path=Get-B2AStatePath -JobId $JobId -Config $Config
  Write-B2AStateFile -Path $path -State $state
  $state
}

Export-ModuleMember -Function Get-B2AJobState,Initialize-B2AJobState,Update-B2AJobState
