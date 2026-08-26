[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)][ValidateSet('show','feedback','approve','reject','continue')][string]$Command,
  [string]$JobId,
  [string]$Feedback
)
$ErrorActionPreference='Stop'
Import-Module (Join-Path $PSScriptRoot 'workspace-guard.psm1') -Force
Import-Module (Join-Path $PSScriptRoot 'state-manager.psm1') -Force
$config=Import-B2AWorkspaceConfig
$runsRoot=Assert-B2AWorkspacePath READ_PATH $config.runs_root -Config $config

if(-not $JobId){
  $candidates=@(Get-ChildItem -LiteralPath $runsRoot -Directory|ForEach-Object{if(Test-Path (Join-Path $_.FullName 'STATE.json')){$candidate=Get-B2AJobState -JobId $_.Name -Config $config;if($candidate.human_review_status -in @('WAITING_HUMAN_APPROVAL','NEEDS_REVISION')){$candidate}}})
  if($candidates.Count -ne 1){throw 'Informe -JobId; nenhum ou mais de um job ativo foi encontrado.'}
  $JobId=$candidates[0].job_id
}
$state=Get-B2AJobState -JobId $JobId -Config $config
switch($Command){
  'show' {$state|ConvertTo-Json -Depth 12}
  'feedback' {
    if($state.current_stage -notin @('FINAL_REVIEW','HUMAN_REVIEW')){throw 'REFAZER so e aplicavel na revisao humana.'}
    Update-B2AJobState -JobId $JobId -Changes @{human_review_status='NEEDS_REVISION';feedback_status='RECORDED';feedback=$Feedback;final_status='DRAFT_NEEDS_REVISION';next_action='REFINEMENT'} -EventStatus 'NEEDS_REVISION' -Config $config|ConvertTo-Json -Depth 12
  }
  'approve' {
    if($state.current_stage -notin @('FINAL_REVIEW','HUMAN_REVIEW')){throw 'APROVADO so e aplicavel na revisao humana.'}
    Update-B2AJobState -JobId $JobId -Changes @{human_review_status='APPROVED';current_stage='COMPLETED';next_action='ARCHIVE_JOB';final_status='FINAL_APPROVED'} -EventStatus 'PASS' -Config $config|ConvertTo-Json -Depth 12
  }
  'reject' {
    if($state.current_stage -notin @('FINAL_REVIEW','HUMAN_REVIEW')){throw 'REJEITADO so e aplicavel na revisao humana.'}
    Update-B2AJobState -JobId $JobId -Changes @{human_review_status='REJECTED';feedback_status='RECORDED';feedback=$Feedback;final_status='FINAL_REJECTED';current_stage='COMPLETED';next_action='ARCHIVE_REJECTED_JOB'} -EventStatus 'REJECTED' -Config $config|ConvertTo-Json -Depth 12
  }
  'continue' {
    if([string]::IsNullOrWhiteSpace([string]$state.next_action)){throw 'STATE_INVALID: next_action ausente.'}
    if($state.current_stage -eq 'VISUAL_QA' -and $state.technical_qa_status -eq 'PASS'){
      $requestPath=Assert-B2AWorkspacePath READ_PATH (Join-Path $runsRoot "$JobId\JOB-REQUEST.json") -Config $config
      $request=Get-Content -Raw -LiteralPath $requestPath|ConvertFrom-Json
      $runner=if($request.runner -in @('Codex','Mock')){[string]$request.runner}else{'Codex'}
      $existingVisualPath=Join-Path $runsRoot "$JobId\VISUAL-QA.json"
      if(Test-Path -LiteralPath $existingVisualPath){
        $existingVisual=Get-Content -Raw -LiteralPath $existingVisualPath|ConvertFrom-Json
        if($existingVisual.status -eq 'NEEDS_REFINEMENT'){
          & (Join-Path $PSScriptRoot 'run-production.ps1') -JobId $JobId|Out-Null
          $technical=& (Join-Path $PSScriptRoot 'run-technical-qa.ps1') -JobId $JobId
          if($technical.status -ne 'PASS'){throw 'TECHNICAL_QA_FAILED_AFTER_HUMAN_REFINEMENT'}
        }
      }
      $visual=& (Join-Path $PSScriptRoot 'run-visual-qa.ps1') -JobId $JobId -Runner $runner
      if($visual.status -ne 'PASS'){throw "VISUAL_QA_$($visual.status)_ON_CONTINUE"}
      Update-B2AJobState -JobId $JobId -Changes @{current_stage='POSTFLIGHT';visual_qa_status='PASS';next_action='POSTFLIGHT'} -EventStatus 'PASS' -Config $config|Out-Null
      $post=& (Join-Path $PSScriptRoot 'workspace-postflight.ps1') -JobId $JobId
      if($post.workspace_guard -ne 'PASS'){throw 'JOB_WORKSPACE_VIOLATION'}
      Update-B2AJobState -JobId $JobId -Changes @{current_stage='HUMAN_REVIEW';human_review_status='WAITING_HUMAN_APPROVAL';final_status='DRAFT_READY_FOR_HUMAN_REVIEW';next_action='HUMAN_REVIEW'} -EventStatus 'WAITING' -Config $config|Out-Null
      [pscustomobject]@{job_id=$JobId;status='DRAFT_READY_FOR_HUMAN_REVIEW';output_root=$state.output_root;technical_qa='PASS';visual_qa='PASS';continued_from='VISUAL_QA'}
    } elseif($state.current_stage -eq 'FAILED' -and $state.last_error -eq 'TECHNICAL_QA_FAILED_AFTER_REFINEMENT'){
      $requestPath=Assert-B2AWorkspacePath READ_PATH (Join-Path $runsRoot "$JobId\JOB-REQUEST.json") -Config $config
      $request=Get-Content -Raw -LiteralPath $requestPath|ConvertFrom-Json
      $runner=if($request.runner -in @('Codex','Mock')){[string]$request.runner}else{'Codex'}

      Update-B2AJobState -JobId $JobId -Changes @{current_stage='PRODUCTION';next_action='TECHNICAL_QA';last_error=$null} -EventStatus 'RUNTIME_FIX_RERENDER' -Config $config|Out-Null
      & (Join-Path $PSScriptRoot 'run-production.ps1') -JobId $JobId|Out-Null
      $technical=& (Join-Path $PSScriptRoot 'run-technical-qa.ps1') -JobId $JobId
      if($technical.status -ne 'PASS'){throw 'TECHNICAL_QA_FAILED_AFTER_RUNTIME_FIX'}
      Update-B2AJobState -JobId $JobId -Changes @{current_stage='VISUAL_QA';technical_qa_status='PASS';next_action='VISUAL_QA'} -EventStatus 'PASS' -Config $config|Out-Null

      $visual=& (Join-Path $PSScriptRoot 'run-visual-qa.ps1') -JobId $JobId -Runner $runner
      if($visual.status -ne 'PASS'){throw "VISUAL_QA_$($visual.status)_AFTER_RUNTIME_FIX"}
      Update-B2AJobState -JobId $JobId -Changes @{current_stage='POSTFLIGHT';visual_qa_status='PASS';next_action='POSTFLIGHT'} -EventStatus 'PASS' -Config $config|Out-Null

      $post=& (Join-Path $PSScriptRoot 'workspace-postflight.ps1') -JobId $JobId
      if($post.workspace_guard -ne 'PASS'){throw 'JOB_WORKSPACE_VIOLATION'}
      Update-B2AJobState -JobId $JobId -Changes @{current_stage='HUMAN_REVIEW';human_review_status='WAITING_HUMAN_APPROVAL';final_status='DRAFT_READY_FOR_HUMAN_REVIEW';next_action='HUMAN_REVIEW';production_status='PASS'} -EventStatus 'WAITING' -Config $config|Out-Null
      [pscustomobject]@{job_id=$JobId;status='DRAFT_READY_FOR_HUMAN_REVIEW';output_root=$state.output_root;technical_qa=$technical.status;visual_qa=$visual.status;recovered_after_runtime_fix=$true}
    } elseif($state.current_stage -eq 'FAILED' -and $state.next_action -eq 'DIAGNOSE_FAILURE'){
      $requestPath=Assert-B2AWorkspacePath READ_PATH (Join-Path $runsRoot "$JobId\JOB-REQUEST.json") -Config $config
      $request=Get-Content -Raw -LiteralPath $requestPath|ConvertFrom-Json
      $runner=if($request.runner -in @('Codex','Mock')){[string]$request.runner}else{'Codex'}
      & (Join-Path $PSScriptRoot 'run-b2a-orchestration.ps1') -JobId $JobId -Runner $runner
    } else {
      $state|ConvertTo-Json -Depth 12
    }
  }
}
