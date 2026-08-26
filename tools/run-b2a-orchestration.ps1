[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$JobId,[ValidateSet('Codex','Mock')][string]$Runner='Codex')
$ErrorActionPreference='Stop'
Import-Module (Join-Path $PSScriptRoot 'workspace-guard.psm1') -Force
Import-Module (Join-Path $PSScriptRoot 'state-manager.psm1') -Force
$config=Import-B2AWorkspaceConfig;$runRoot=Assert-B2AWorkspacePath OUTPUT_DIRECTORY (Join-Path $config.runs_root $JobId) -Config $config
$requestPath=Assert-B2AWorkspacePath READ_PATH (Join-Path $runRoot 'JOB-REQUEST.json') -Config $config
$request=Get-Content -LiteralPath $requestPath -Raw -Encoding UTF8|ConvertFrom-Json
$operationMode=if($request.route -eq 'PLAN_ONLY'){'PLAN_ONLY'}else{'PRODUCE'}
$stageLog=New-Object Collections.Generic.List[object]
function Transition([string]$Stage,[string]$Status,[string]$Next,[hashtable]$Extra=@{}){
  $changes=@{current_stage=$Stage;next_action=$Next};foreach($key in $Extra.Keys){$changes[$key]=$Extra[$key]}
  Update-B2AJobState -JobId $JobId -Changes $changes -EventStatus $Status -Config $config|Out-Null
}
function Record([string]$Stage,$Inputs,$Outputs,[string]$Status,[string]$Next,[string]$Failure=$null){$stageLog.Add([pscustomobject]@{stage=$Stage;inputs=$Inputs;outputs=$Outputs;status=$Status;next_action=$Next;failure=$Failure;at=(Get-Date).ToString('o')})}
function RunAgent([string]$Stage,[string]$Refinement=$null){& (Join-Path $PSScriptRoot 'run-agent-stage.ps1') -Stage $Stage -JobId $JobId -Runner $Runner -RefinementReport $Refinement}
function WriteReport([string]$Status,[bool]$ManualHandoffRequired=$false){
  $reportPath=Assert-B2AWorkspacePath WRITE_PATH (Join-Path $runRoot 'ORCHESTRATION-REPORT.json') -Config $config
  [ordered]@{job_id=$JobId;runner=$Runner;operation_mode=$operationMode;status=$Status;manual_handoff_required=$ManualHandoffRequired;stages=$stageLog;created_at=(Get-Date).ToString('o')}|ConvertTo-Json -Depth 12|Set-Content $reportPath -Encoding UTF8
  $reportStage=if($Status -eq 'DRAFT_READY_FOR_HUMAN_REVIEW'){'HUMAN_REVIEW'}else{'MARKETING'}
  Add-B2AFilesystemManifestEntry -JobId $JobId -Path $reportPath -Type 'orchestration_report' -Stage $reportStage -Config $config
  $reportPath
}
try{
  $state=Get-B2AJobState -JobId $JobId -Config $config
  Transition 'INGESTION' 'PASS' 'MARKETING'
  Record 'INGESTION' @($state.input_root) @((Join-Path $runRoot 'INPUT-MANIFEST.json')) 'PASS' 'MARKETING'

  Transition 'MARKETING' 'RUNNING' 'MARKETING'
  $marketing=RunAgent 'MARKETING'
  $marketingContent=Get-Content -LiteralPath $marketing.output -Raw -Encoding UTF8
  $marketingDecision=if($marketingContent -match '(?im)^\s*STATUS\s*:\s*([A-Z_]+)\s*$'){$Matches[1]}else{'INVALID'}
  if($operationMode -eq 'PLAN_ONLY'){
    if($marketingDecision -ne 'PLAN_READY'){throw "MARKETING_PLAN_INVALID_STATUS: $marketingDecision"}
    Transition 'MARKETING' 'PLAN_READY' 'HUMAN' @{marketing_status='PLAN_READY';human_review_status='WAITING_PLAN_REVIEW';final_status='PLAN_READY'}
    Record 'MARKETING' @($requestPath,(Join-Path $config.input_root 'B2A\CONTEXT-INDEX.md')) @($marketing.output) 'PLAN_READY' 'HUMAN'
    $reportPath=WriteReport 'PLAN_READY' $true
    return [pscustomobject]@{job_id=$JobId;status='PLAN_READY';marketing_output=$marketing.output;output_root=(Split-Path $marketing.output -Parent);technical_qa=$null;visual_qa=$null;report=$reportPath}
  }
  if($marketingDecision -notin @('READY_FOR_EDITOR','DO_NOT_PRIORITIZE')){throw "MARKETING_DEMAND_INVALID_STATUS: $marketingDecision"}
  if($marketingDecision -eq 'DO_NOT_PRIORITIZE'){
    Transition 'MARKETING' 'DO_NOT_PRIORITIZE' 'HUMAN' @{marketing_status='DO_NOT_PRIORITIZE';human_review_status='WAITING_MARKETING_DECISION_REVIEW';final_status='DO_NOT_PRIORITIZE'}
    Record 'MARKETING' @($state.input_root,$requestPath,(Join-Path $config.input_root 'B2A\CONTEXT-INDEX.md')) @($marketing.output) 'DO_NOT_PRIORITIZE' 'HUMAN'
    $reportPath=WriteReport 'DO_NOT_PRIORITIZE' $true
    return [pscustomobject]@{job_id=$JobId;status='DO_NOT_PRIORITIZE';marketing_output=$marketing.output;output_root=(Split-Path $marketing.output -Parent);technical_qa=$null;visual_qa=$null;report=$reportPath}
  }
  Transition 'MARKETING' 'PASS' 'EDITORIAL' @{marketing_status='READY_FOR_EDITOR'}
  Record 'MARKETING' @($state.input_root,$requestPath,(Join-Path $config.input_root 'B2A\CONTEXT-INDEX.md')) @($marketing.output) 'READY_FOR_EDITOR' 'EDITORIAL'

  Transition 'EDITORIAL' 'RUNNING' 'EDITORIAL'
  $editor=RunAgent 'EDITORIAL';Transition 'EDITORIAL' 'PASS' 'ART_DIRECTION' @{editorial_status='PASS'}
  Record 'EDITORIAL' @($state.input_root,(Join-Path $runRoot 'JOB-REQUEST.json')) @($editor.output) 'PASS' 'ART_DIRECTION'

  Transition 'ART_DIRECTION' 'RUNNING' 'ART_DIRECTION'
  $director=RunAgent 'ART_DIRECTION';Transition 'ART_DIRECTION' 'PASS' 'PRODUCTION' @{art_direction_status='PASS'}
  Record 'ART_DIRECTION' @($editor.output) @($director.output) 'PASS' 'PRODUCTION'

  $refinementCount=0
  function ExecuteProduction([string]$Refinement=$null){
    Transition 'PRODUCTION' 'RUNNING' 'PRODUCTION'
    $producer=RunAgent 'PRODUCTION' $Refinement
    $manifest=& (Join-Path $PSScriptRoot 'run-production.ps1') -JobId $JobId
    Transition 'PRODUCTION' 'PASS' 'TECHNICAL_QA' @{production_status='PASS'}
    Record 'PRODUCTION' @($editor.output,$director.output,$producer.output) @($manifest.outputs) 'PASS' 'TECHNICAL_QA'
  }
  ExecuteProduction

  function ExecuteTechnicalQa {
    Transition 'TECHNICAL_QA' 'RUNNING' 'TECHNICAL_QA'
    $qa=& (Join-Path $PSScriptRoot 'run-technical-qa.ps1') -JobId $JobId
    if($qa.status-eq'PASS'){
      Transition 'TECHNICAL_QA' 'PASS' 'VISUAL_QA' @{technical_qa_status='PASS'};Record 'TECHNICAL_QA' @((Join-Path (Split-Path $state.output_root -Parent) 'PRODUCTION-MANIFEST.json')) @((Join-Path $runRoot 'TECHNICAL-QA.json')) 'PASS' 'VISUAL_QA';return $true
    }
    Transition 'TECHNICAL_QA' 'FAIL' 'PRODUCTION' @{technical_qa_status='FAIL'};Record 'TECHNICAL_QA' @() @((Join-Path $runRoot 'TECHNICAL-QA.json')) 'FAIL' 'PRODUCTION' ($qa.failures-join ',');return $false
  }
  $technicalPass=ExecuteTechnicalQa
  if(-not$technicalPass){
    $refinementCount++;Update-B2AJobState -JobId $JobId -Changes @{refinement_count=$refinementCount;refinement_owner='PRODUCER'} -Config $config|Out-Null
    ExecuteProduction (Join-Path $runRoot 'TECHNICAL-QA.json')
    if(-not(ExecuteTechnicalQa)){throw 'TECHNICAL_QA_FAILED_AFTER_REFINEMENT'}
  }

  function ExecuteVisualQa {
    Transition 'VISUAL_QA' 'RUNNING' 'VISUAL_QA'
    $qa=& (Join-Path $PSScriptRoot 'run-visual-qa.ps1') -JobId $JobId -Runner $Runner
    Transition 'VISUAL_QA' $qa.status $(if($qa.status-eq'PASS'){'POSTFLIGHT'}else{'REFINEMENT'}) @{visual_qa_status=$qa.status;refinement_owner=$qa.refinement_owner}
    Record 'VISUAL_QA' @($state.output_root,(Join-Path $runRoot 'TECHNICAL-QA.json')) @((Join-Path $runRoot 'VISUAL-QA.json')) $qa.status $(if($qa.status-eq'PASS'){'POSTFLIGHT'}else{'REFINEMENT'}) ($qa.findings-join '; ')
    $qa
  }
  $visual=ExecuteVisualQa
  if($visual.status-eq'NEEDS_REFINEMENT'-and$refinementCount-lt1){
    $refinementCount++;Update-B2AJobState -JobId $JobId -Changes @{refinement_count=$refinementCount;refinement_owner=$visual.refinement_owner} -Config $config|Out-Null
    if($visual.refinement_owner-eq'ART_DIRECTOR'){$director=RunAgent 'ART_DIRECTION' (Join-Path $runRoot 'VISUAL-QA.json');Transition 'ART_DIRECTION' 'REFINED' 'PRODUCTION' @{art_direction_status='PASS'}}
    ExecuteProduction (Join-Path $runRoot 'VISUAL-QA.json')
    if(-not(ExecuteTechnicalQa)){throw 'TECHNICAL_QA_FAILED_AFTER_VISUAL_REFINEMENT'}
    $visual=ExecuteVisualQa
  }

  Transition 'POSTFLIGHT' 'RUNNING' 'POSTFLIGHT'
  $post=& (Join-Path $PSScriptRoot 'workspace-postflight.ps1') -JobId $JobId
  if($post.workspace_guard-ne'PASS'){throw 'JOB_WORKSPACE_VIOLATION'}
  Record 'POSTFLIGHT' @((Join-Path $runRoot 'FILESYSTEM-MANIFEST.json')) @((Join-Path $runRoot 'WORKSPACE-POSTFLIGHT.json')) 'PASS' 'HUMAN_REVIEW'
  Transition 'HUMAN_REVIEW' 'WAITING' 'HUMAN_REVIEW' @{human_review_status='WAITING_HUMAN_APPROVAL';final_status='DRAFT_READY_FOR_HUMAN_REVIEW'}
  Record 'HUMAN_REVIEW' @($state.output_root,(Join-Path $runRoot 'VISUAL-QA.json')) @($state.output_root) 'DRAFT_READY_FOR_HUMAN_REVIEW' 'HUMAN_REVIEW'
  $reportPath=WriteReport 'DRAFT_READY_FOR_HUMAN_REVIEW' $false
  [pscustomobject]@{job_id=$JobId;status='DRAFT_READY_FOR_HUMAN_REVIEW';marketing_output=$marketing.output;output_root=$state.output_root;technical_qa=(Join-Path $runRoot 'TECHNICAL-QA.json');visual_qa=(Join-Path $runRoot 'VISUAL-QA.json');report=$reportPath}
}catch{
  try{Update-B2AJobState -JobId $JobId -Changes @{current_stage='FAILED';next_action='DIAGNOSE_FAILURE';last_error=$_.Exception.Message;final_status='FAILED'} -EventStatus 'FAIL' -Config $config|Out-Null}catch{}
  throw
}
