$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
Import-Module (Join-Path $root 'tools\workspace-guard.psm1') -Force
Import-Module (Join-Path $root 'tools\state-manager.psm1') -Force
$config=Import-B2AWorkspaceConfig
function Assert($condition,[string]$message){if(-not$condition){throw "FAIL: $message"}}
$prefix='B2A-RUNTIME-E2E'
$used=@(Get-ChildItem $config.runs_root -Directory -Filter "$prefix-*"|ForEach-Object{if($_.Name-match'-(\d{3})$'){[int]$Matches[1]}})
$number=if($used.Count){[int](($used|Measure-Object -Maximum).Maximum)+1}else{1};$jobId='{0}-{1:D3}'-f$prefix,$number
$media=Join-Path $config.input_root 'B2A\LOGO_B2A.webp'
$result=& (Join-Path $root 'tools\invoke-b2a-content.ps1') -CommandText 'Produza conteudo com estas imagens.' -MediaPath $media -Context 'Teste tecnico do runtime; nao produzir conteudo comercial.' -JobId $jobId -Runner Mock
$state=Get-B2AJobState -JobId $jobId -Config $config;$runRoot=Join-Path $config.runs_root $jobId
$production=Get-Content (Join-Path (Split-Path $state.output_root -Parent) 'PRODUCTION-MANIFEST.json') -Raw|ConvertFrom-Json
$technical=Get-Content (Join-Path $runRoot 'TECHNICAL-QA.json') -Raw|ConvertFrom-Json
$visual=Get-Content (Join-Path $runRoot 'VISUAL-QA.json') -Raw|ConvertFrom-Json
$post=Get-Content (Join-Path $runRoot 'WORKSPACE-POSTFLIGHT.json') -Raw|ConvertFrom-Json
$orchestration=Get-Content (Join-Path $runRoot 'ORCHESTRATION-REPORT.json') -Raw|ConvertFrom-Json
$stages=@($orchestration.stages.stage)
foreach($expected in @('INGESTION','EDITORIAL','ART_DIRECTION','PRODUCTION','TECHNICAL_QA','VISUAL_QA','POSTFLIGHT','HUMAN_REVIEW')){Assert ($stages-contains$expected) "missing stage $expected"}
Assert ($technical.status-eq'PASS') 'technical QA';Assert ($visual.status-eq'PASS') 'visual QA';Assert ($post.workspace_guard-eq'PASS'-and$post.external_writes-eq0) 'workspace postflight';Assert ($production.render_status-eq'PASS') 'production manifest';Assert (@($production.outputs).Count-eq1-and(Test-Path $production.outputs[0])) 'final output';Assert ($state.final_status-eq'DRAFT_READY_FOR_HUMAN_REVIEW') 'final state';Assert (-not$orchestration.manual_handoff_required) 'manual handoff';Assert ($result.orchestration-eq'FULLY_AUTOMATED') 'entrypoint orchestration'
[pscustomobject]@{job_id=$jobId;orchestration='PASS';state='PASS';render='PASS';technical_qa='PASS';visual_qa='PASS';postflight='PASS';final_output=$production.outputs[0];status=$state.final_status;manual_codex_handoff='NO'}|Format-List
