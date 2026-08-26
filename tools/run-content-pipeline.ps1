[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)][string]$JobId,
  [Parameter(Mandatory=$true)][string]$Origin,
  [Parameter(Mandatory=$true)][string]$MediaDir,
  [string]$ContextPath,
  [string]$EditorialPackage,
  [string]$ArtDirectionPackage,
  [string]$ProducerOutput,
  [ValidateSet('auto','bannerbear','local','none')][string]$Engine='auto'
)
$ErrorActionPreference='Stop'
Import-Module (Join-Path $PSScriptRoot 'workspace-guard.psm1') -Force
Import-Module (Join-Path $PSScriptRoot 'state-manager.psm1') -Force
$config=Import-B2AWorkspaceConfig

function Fail([string]$Reason,[string]$Code='FAILED'){$script:status=$Code;$script:reason=$Reason;throw "$Code`: $Reason"}
function NeedInternal([string]$Path,[string]$Label){$resolved=Assert-B2AWorkspacePath READ_PATH $Path -Config $config;if(-not(Test-Path -LiteralPath $resolved)){Fail "$Label não encontrado: $resolved"};$resolved}
function NeedExplicitInput([string]$Path,[string]$Label){$resolved=Assert-B2AWorkspacePath READ_PATH $Path -ExternalAuthorized -Config $config;if(-not(Test-Path -LiteralPath $resolved)){Fail "$Label não encontrado: $resolved"};$resolved}

$runRoot=Assert-B2AWorkspacePath OUTPUT_DIRECTORY (Join-Path $config.runs_root $JobId) -Config $config
try {
  $sourceMedia=NeedExplicitInput $MediaDir 'Pasta de mídia'
  $sourceFiles=@(Get-ChildItem -LiteralPath $sourceMedia -File)
  if($sourceFiles.Count -eq 0){Fail 'Pasta de mídia vazia.'}
  $externalInputs=@($sourceFiles.FullName)
  if($ContextPath){$externalInputs+=NeedExplicitInput $ContextPath 'Contexto'}

  $state=& (Join-Path $PSScriptRoot 'create-job.ps1') -JobId $JobId -ExternalInputPath $externalInputs -AllowExisting
  $preflight=& (Join-Path $PSScriptRoot 'workspace-preflight.ps1') -JobId $JobId
  if($preflight.workspace_guard -ne 'PASS'){Fail 'Workspace preflight failed.' 'BLOCKED_BY_WORKSPACE'}

  $statePath=Assert-B2AWorkspacePath WRITE_PATH (Join-Path $runRoot 'STATE.json') -Config $config
  $state=Get-B2AJobState -JobId $JobId -Config $config
  $media=NeedInternal $state.input_root 'Input interno do job'
  $files=@(Get-ChildItem -LiteralPath $media -File)
  if($files.Count -eq 0){Fail 'Input interno do job vazio.'}

  $editorSoul=NeedInternal (Join-Path $config.agents_root 'b2a-content-editor\SOUL.md') 'Editor SOUL.md'
  $editorSkill=NeedInternal (Join-Path $config.agents_root 'b2a-content-editor\SKILL.md') 'Editor SKILL.md'
  $directorSoul=NeedInternal (Join-Path $config.agents_root 'b2a-art-director\SOUL.md') 'Diretor SOUL.md'
  $directorSkill=NeedInternal (Join-Path $config.agents_root 'b2a-art-director\SKILL.md') 'Diretor SKILL.md'
  $producerSoul=NeedInternal (Join-Path $config.agents_root 'b2a-content-producer\SOUL.md') 'Produtor SOUL.md'
  $producerSkill=NeedInternal (Join-Path $config.agents_root 'b2a-content-producer\SKILL.md') 'Produtor SKILL.md'

  $editorDefault=Join-Path $config.agents_root "b2a-content-editor\outputs\$JobId\EDITORIAL-PACKAGE.md"
  $ep=if($EditorialPackage){NeedInternal $EditorialPackage 'Editorial Package'}else{NeedInternal $editorDefault 'Editorial Package'}
  $et=Get-Content -LiteralPath $ep -Raw
  $required=@('INSIGHT','AUDI','OBJETIVO','PILAR','JUSTIFICATIVA DO FORMATO','HOOK','MIDIA SELECIONADA','RESTRICOES FACTUAIS','ESTRUTURA NARRATIVA')
  $missing=@($required|Where-Object{$et -notmatch [regex]::Escape($_)})
  if($missing.Count){Fail "Gate editorial reprovado; campos ausentes: $($missing -join ', ')"}

  $directorDefault=Join-Path $config.agents_root "b2a-art-director\outputs\$JobId\ART-DIRECTION.md"
  $dp=if($ArtDirectionPackage){NeedInternal $ArtDirectionPackage 'Art Direction Package'}else{NeedInternal $directorDefault 'Art Direction Package'}
  $dt=Get-Content -LiteralPath $dp -Raw
  if($dt -notmatch '1080|9:16|9/16|dimens' -or $dt -notmatch 'headline|hierarquia|fotografia|tipografia'){Fail 'Gate visual reprovado; contrato de direção incompleto.'}

  $out=[string]$state.output_root
  if($ProducerOutput){
    $requestedOutput=Assert-B2AWorkspacePath OUTPUT_DIRECTORY $ProducerOutput -Config $config
    if(-not $requestedOutput.Equals($out,[StringComparison]::OrdinalIgnoreCase)){Fail 'ProducerOutput diverge do output_root canônico do job.' 'STATE_INVALID_WORKSPACE'}
  }
  $drafts=@();if(Test-Path -LiteralPath $out){$drafts=@(Get-ChildItem -LiteralPath $out -File -Recurse|Where-Object{$_.Extension -match '^\.(png|jpg|jpeg|mp4)$'})}
  if($drafts.Count -eq 0){Fail 'Nenhum draft existente; execute o Produtor com uma engine configurada.' 'PRODUCTION_BLOCKED_BY_ENGINE'}

  $jobRequestPath=Join-Path $runRoot 'JOB-REQUEST.json'
  $technicalQaPath=Join-Path $runRoot 'TECHNICAL-QA.json'
  $visualQaPath=Join-Path $runRoot 'VISUAL-QA.json'
  $technicalQa='LEGACY_NOT_REQUIRED';$visualQa='LEGACY_NOT_REQUIRED'
  if(Test-Path -LiteralPath $jobRequestPath){
    foreach($qaPath in @($technicalQaPath,$visualQaPath)){
      NeedInternal $qaPath 'Relatório obrigatório de QA'|Out-Null
      $qa=Get-Content -LiteralPath $qaPath -Raw|ConvertFrom-Json
      if($qa.status -ne 'PASS'){Fail "QA reprovado: $qaPath" 'QA_FAILED'}
    }
    $technicalQa='PASS';$visualQa='PASS'
  }
  $status='DRAFT_READY_FOR_HUMAN_REVIEW'
  $reason="$($drafts.Count) peça(s) final(is) pronta(s); Technical QA: $technicalQa; Visual QA: $visualQa."
  $state.production_status='COMPLETE'

  $pipelinePath=Assert-B2AWorkspacePath WRITE_PATH (Join-Path $runRoot 'pipeline.json') -Config $config
  $reportPath=Assert-B2AWorkspacePath WRITE_PATH (Join-Path $runRoot 'PIPELINE-REPORT.md') -Config $config
  $meta=[ordered]@{job_id=$JobId;project_root=$config.project_root;origin=$Origin;source_media_dir=$sourceMedia;input_root=$media;media_count=$files.Count;editorial_package=$ep;art_direction_package=$dp;producer_output=$out;final_files=@($drafts.FullName);work_root=$state.work_root;engine=$Engine;technical_qa=$technicalQa;visual_qa=$visualQa;status=$status;reason=$reason;generated_at=(Get-Date).ToString('o')}
  $meta|ConvertTo-Json -Depth 8|Set-Content -LiteralPath $pipelinePath -Encoding UTF8
  @("# PIPELINE REPORT - $JobId",'',"STATUS: $status",'', '## Workspace',"- Project root: $($config.project_root)","- Input root: $media","- Output root: $out","- Work root: $($state.work_root)",'','## Gates','- Workspace preflight: PASS','- Editorial: PASS','- Direção de arte: PASS',"- Technical QA: $technicalQa","- Visual QA: $visualQa","- Produção: $status",'', '## Resultado',$reason,'','## Revisão humana','Estados aceitos: APROVADO, REFAZER, REJEITADO. O pipeline para aqui e nunca declara FINAL_APPROVED sem comando humano.')|Set-Content -LiteralPath $reportPath -Encoding UTF8
  Add-B2AFilesystemManifestEntry -JobId $JobId -Path $pipelinePath -Type 'pipeline_state' -Stage 'ORCHESTRATOR' -Config $config
  Add-B2AFilesystemManifestEntry -JobId $JobId -Path $reportPath -Type 'pipeline_report' -Stage 'ORCHESTRATOR' -Config $config
  if(Test-Path -LiteralPath $jobRequestPath){
    Add-B2AFilesystemManifestEntry -JobId $JobId -Path $technicalQaPath -Type 'technical_qa' -Stage 'TECHNICAL_QA' -Config $config
    Add-B2AFilesystemManifestEntry -JobId $JobId -Path $visualQaPath -Type 'visual_qa' -Stage 'VISUAL_QA' -Config $config
  }
  foreach($draft in $drafts){Add-B2AFilesystemManifestEntry -JobId $JobId -Path $draft.FullName -Type 'final_output' -Stage 'PRODUCER' -Config $config}

  $state=Update-B2AJobState -JobId $JobId -Changes @{current_stage='WORKSPACE_POSTFLIGHT';editorial_status='PASS';art_direction_status='PASS';human_review_status='NOT_STARTED';final_status=$status;next_action='WORKSPACE_POSTFLIGHT'} -EventStatus 'RUNNING' -Config $config
  $postflight=& (Join-Path $PSScriptRoot 'workspace-postflight.ps1') -JobId $JobId
  if($postflight.workspace_guard -ne 'PASS'){Fail 'Workspace postflight failed.' 'JOB_WORKSPACE_VIOLATION'}
  $state=Update-B2AJobState -JobId $JobId -Changes @{current_stage='HUMAN_REVIEW';human_review_status='WAITING_HUMAN_APPROVAL';next_action='HUMAN_REVIEW'} -EventStatus 'WAITING' -Config $config
} catch {
  if(-not $script:status){$script:status='FAILED';$script:reason=$_.Exception.Message}
  if(Test-Path -LiteralPath $runRoot){
    $failurePath=Assert-B2AWorkspacePath WRITE_PATH (Join-Path $runRoot 'pipeline-failure.json') -Config $config
    [ordered]@{job_id=$JobId;project_root=$config.project_root;status=$script:status;reason=$script:reason;generated_at=(Get-Date).ToString('o')}|ConvertTo-Json|Set-Content -LiteralPath $failurePath -Encoding UTF8
  }
  throw
}
Write-Output "STATUS: $status"
Write-Output "REPORT: $reportPath"
