[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)][ValidateSet('MARKETING','EDITORIAL','ART_DIRECTION','PRODUCTION')][string]$Stage,
  [Parameter(Mandatory=$true)][string]$JobId,
  [ValidateSet('Codex','Mock')][string]$Runner='Codex',
  [string]$RefinementReport
)
$ErrorActionPreference='Stop'
Import-Module (Join-Path $PSScriptRoot 'workspace-guard.psm1') -Force
Import-Module (Join-Path $PSScriptRoot 'state-manager.psm1') -Force
$config=Import-B2AWorkspaceConfig
$state=Get-B2AJobState -JobId $JobId -Config $config
$requestPath=Assert-B2AWorkspacePath READ_PATH (Join-Path $config.runs_root "$JobId\JOB-REQUEST.json") -Config $config
$request=Get-Content -LiteralPath $requestPath -Raw -Encoding UTF8|ConvertFrom-Json
$marketingRoot=Assert-B2AWorkspacePath OUTPUT_DIRECTORY (Join-Path $config.agents_root "b2a-content-marketing\outputs\$JobId") -Config $config
$marketingDemand=Assert-B2AWorkspacePath WRITE_PATH (Join-Path $marketingRoot 'MARKETING-DEMAND.md') -Config $config
$marketingPlan=Assert-B2AWorkspacePath WRITE_PATH (Join-Path $marketingRoot 'MARKETING-PLAN.md') -Config $config
$editorial=Assert-B2AWorkspacePath WRITE_PATH (Join-Path $config.agents_root "b2a-content-editor\outputs\$JobId\EDITORIAL-PACKAGE.md") -Config $config
$direction=Assert-B2AWorkspacePath WRITE_PATH (Join-Path $config.agents_root "b2a-art-director\outputs\$JobId\ART-DIRECTION.md") -Config $config
$producerRoot=Assert-B2AWorkspacePath OUTPUT_DIRECTORY (Split-Path $state.output_root -Parent) -Config $config
$sourceRoot=Assert-B2AWorkspacePath OUTPUT_DIRECTORY (Join-Path $producerRoot 'source') -Config $config
$specPath=Assert-B2AWorkspacePath WRITE_PATH (Join-Path $sourceRoot 'RENDER-SPEC.json') -Config $config
New-Item -ItemType Directory -Force -Path $marketingRoot,(Split-Path $editorial -Parent),(Split-Path $direction -Parent),$sourceRoot|Out-Null

function Get-ContractField([string]$Content,[string]$Name){
  $match=[regex]::Match($Content,"(?im)^\s*"+[regex]::Escape($Name)+"\s*:\s*(.+?)\s*$")
  if($match.Success){return $match.Groups[1].Value.Trim()}
  return $null
}

if($Runner -eq 'Mock'){
  switch($Stage){
    'MARKETING' {
      $combined="$($request.command) $($request.context)"
      if($request.route -eq 'PLAN_ONLY'){
        @("# MARKETING PLAN - $JobId",'','STATUS: PLAN_READY','MODE: PLAN_ONLY','HYPOTHESIS: O teste usa contexto tecnico e nao representa calendario comercial aprovado.','','## PRIORITY 1','AUDIENCE: Proprietarios que pretendem construir uma residencia.','MARKETING_OBJECTIVE: Validar o handoff de planejamento sem iniciar producao.','JOURNEY_STAGE: Consideracao.','OPPORTUNITY: Planejamento editorial tecnico de integracao.','CHANNEL: Instagram.','TIMING: Proximos 7 dias.','PRIORITY: Alta.','PILLAR: Metodo B2A.','CONTENT_FUNCTION: Gerar confianca.','FORMAT_INTENT: Editor decide se a demanda for aprovada para producao.','AVAILABLE_ASSETS: Acervo existente, condicionado a selecao posterior.','HANDOFF: Plano aguarda decisao humana; nenhuma peca deve ser produzida.')|Set-Content -LiteralPath $marketingPlan -Encoding UTF8
      } elseif($combined -match '(?i)sem relev.ncia estrat.gica|irrelevante|do_not_prioritize'){
        @("# MARKETING DEMAND - $JobId",'',("ID: "+$JobId),'MODE: PRODUCE','BUSINESS_OBJECTIVE: Nao estabelecido para esta midia simulada.','MARKETING_OBJECTIVE: Evitar producao sem funcao estrategica.','AUDIENCE: Nao definida porque a midia nao sustenta uma demanda.','JOURNEY_STAGE: Nao aplicavel.','OPPORTUNITY: Nenhuma oportunidade estrategica comprovada.','WHY_NOW: Nao ha razao temporal suficiente.','CHANNEL: Nao definido.','TIMING: Nao priorizar agora.','PRIORITY: Baixa.','PILLAR: Nao atribuido.','CONTENT_FUNCTION: Protecao de foco editorial.','FORMAT_INTENT: Nenhum.','AVAILABLE_ASSETS: Midia simulada sem relevancia estrategica.','RESEARCH_EVIDENCE: Contexto explicito do teste.','CONSTRAINTS: Nao transformar disponibilidade de midia em pauta.','HANDOFF_TO_EDITOR: Nao executar o Editor.','STATUS: DO_NOT_PRIORITIZE')|Set-Content -LiteralPath $marketingDemand -Encoding UTF8
      } else {
        @("# MARKETING DEMAND - $JobId",'',("ID: "+$JobId),'MODE: PRODUCE','BUSINESS_OBJECTIVE: Validar a integracao dos quatro agentes B2A.','MARKETING_OBJECTIVE: Confirmar o fluxo estrategico antes da producao.','AUDIENCE: Equipe tecnica B2A responsavel pelo benchmark.','JOURNEY_STAGE: Validacao interna.','OPPORTUNITY: Teste tecnico do pipeline unico com midia simulada.','WHY_NOW: A integracao V1 precisa ser comprovada antes de benchmark real.','CHANNEL: Ambiente interno de validacao.','TIMING: Agora.','PRIORITY: Alta.','PILLAR: Metodo B2A.','CONTENT_FUNCTION: Provar funcionamento do runtime.','FORMAT_INTENT: POST.','AVAILABLE_ASSETS: Midia de teste ingerida no job.','RESEARCH_EVIDENCE: Solicitacao e contexto do teste; sem alegacoes comerciais.','CONSTRAINTS: Nao publicar como conteudo comercial e nao alterar o objetivo estrategico.','HANDOFF_TO_EDITOR: Criar uma peca tecnica de validacao, preservando objetivo, audiencia e limites; decidir o formato editorial final.','STATUS: READY_FOR_EDITOR')|Set-Content -LiteralPath $marketingDemand -Encoding UTF8
      }
    }
    'EDITORIAL' {
      @("# EDITORIAL PACKAGE - $JobId",'',("MARKETING_DEMAND: "+$marketingDemand),'BUSINESS_OBJECTIVE: Validar a integracao dos quatro agentes B2A.','MARKETING_OBJECTIVE: Confirmar o fluxo estrategico antes da producao.','AUDIENCE: Equipe tecnica B2A responsavel pelo benchmark.','JOURNEY_STAGE: Validacao interna.','PILLAR: Metodo B2A.','FORMAT_INTENT: POST.','FINAL_FORMAT: POST.','FORMAT_DIVERGENCE_JUSTIFICATION: Nao ha divergencia.','STATUS: EDITORIAL_READY_FOR_ART_DIRECTION','INSIGHT: teste tecnico de runtime, sem conteudo comercial.','ANGLE: a passagem explicita entre as quatro responsabilidades.','HOOK: Runtime B2A validado.','SELECTED_MEDIA: nenhuma midia comercial; composicao tecnica abstrata.','FACTUAL_CONSTRAINTS: nao publicar como conteudo comercial.','NARRATIVE_STRUCTURE: identificacao, fluxo, status.','FINAL_COPY: B2A Runtime Test - validacao tecnica.')|Set-Content -LiteralPath $editorial -Encoding UTF8
    }
    'ART_DIRECTION' {
      @("# ART DIRECTION PACKAGE - $JobId",'','STATUS: READY_FOR_PRODUCTION','STRATEGIC_OVERRIDES: NONE','FORMAT: POST 1080 x 1350','CONCEPT: painel tecnico abstrato sem fotografia comercial.','HIERARCHY: headline, fluxo, status, assinatura tecnica.','HEADLINE: B2A Runtime Test','PHOTOGRAPHY: nao aplicavel; usar formas geometricas abstratas.','TYPOGRAPHY: Arial/Inter fallback, alto contraste.','GRID: margem segura de 72 px; uma coluna.','COLORS: azul B2A, branco e dourado como microacento.','RISK: nao parecer peca comercial nem benchmark visual.')|Set-Content -LiteralPath $direction -Encoding UTF8
    }
    'PRODUCTION' {
      $htmlPath=Assert-B2AWorkspacePath WRITE_PATH (Join-Path $sourceRoot 'slide-01.html') -Config $config
      @('<!doctype html>','<html lang="pt-BR"><head><meta charset="utf-8"><style>','*{box-sizing:border-box}html,body{margin:0;width:1080px;height:1350px;overflow:hidden}body{background:#0A3D62;color:#fff;font-family:Arial,sans-serif;padding:72px;display:flex;flex-direction:column;justify-content:space-between}.rule{width:64px;height:6px;background:#C5A253}.eyebrow{font-size:24px;letter-spacing:3px}.hero{font-size:76px;line-height:1.1;max-width:900px;margin:24px 0}.flow{font-size:30px;line-height:1.5;color:#dce8f1}.status{font-size:26px;border-top:1px solid rgba(255,255,255,.35);padding-top:28px}</style></head>','<body><div><div class="rule"></div><p class="eyebrow" data-text>VALIDACAO TECNICA</p><h1 class="hero" data-text>B2A Runtime Test</h1><p class="flow" data-text>Editor &gt; Diretor &gt; Produtor &gt; QA</p></div><p class="status" data-text>Sem conteudo comercial - Execucao automatizada</p></body></html>')|Set-Content -LiteralPath $htmlPath -Encoding UTF8
      [ordered]@{job_id=$JobId;editorial_package=$editorial;art_direction_package=$direction;strategic_overrides='NONE';editorial_overrides='NONE';art_direction_overrides='NONE';format='POST';canvas=[ordered]@{width=1080;height=1350};output_directory=$state.output_root;slides=@([ordered]@{source_html=$htmlPath;output_file='slide-01.png'});assets=@();fonts=@('Arial');logo=[ordered]@{required=$false;path=$null};safe_zone=[ordered]@{top=64;right=64;bottom=64;left=64};refinement_report=$RefinementReport}|ConvertTo-Json -Depth 10|Set-Content -LiteralPath $specPath -Encoding UTF8
    }
  }
} else {
  $outputReceipt=Assert-B2AWorkspacePath WRITE_PATH (Join-Path $config.runs_root "$JobId\$Stage-AGENT-RESULT.md") -Config $config
  $common="You are one stage adapter in the B2A runtime. PROJECT_ROOT is $($config.project_root). JOB_ID is $JobId. Do not invoke the orchestrator, do not edit STATE.json, and do not touch files outside PROJECT_ROOT. Read the named SOUL/SKILL files completely. Write only the expected stage artifacts."
  $prompt=switch($Stage){
    'MARKETING' {if($request.route -eq 'PLAN_ONLY'){"$common Execute Marketing in PLAN_ONLY mode. Read agents/b2a-content-marketing/ROLE.md, agents/b2a-content-marketing/SKILL.md, input/B2A/CONTEXT-INDEX.md, only the canonical sources and references needed, and $requestPath. Do not require media. Write a prioritized seven-day plan to $marketingPlan with STATUS: PLAN_READY. Do not call or prepare downstream stages and do not write canonical context."}else{"$common Execute the Marketing stage for PRODUCE. Read agents/b2a-content-marketing/ROLE.md, agents/b2a-content-marketing/SKILL.md, input/B2A/CONTEXT-INDEX.md, only relevant canonical sources, $requestPath, and media under $($state.input_root). Decide whether production is strategically justified. Write $marketingDemand using every required field from the MARKETING DEMAND contract. End with exactly STATUS: READY_FOR_EDITOR or STATUS: DO_NOT_PRIORITIZE. Do not write the post or canonical context."}}
    'EDITORIAL' {"$common Execute the Editor stage. Read agents/b2a-content-editor/SOUL.md, agents/b2a-content-editor/SKILL.md, $marketingDemand, then only the relevant local context/subskills, $requestPath, and selected media under $($state.input_root). Marketing owns need, objective, audience, journey, priority, channel and pillar. Preserve BUSINESS_OBJECTIVE, MARKETING_OBJECTIVE, AUDIENCE, JOURNEY_STAGE and PILLAR exactly. Decide FINAL_FORMAT editorially; when it differs from FORMAT_INTENT, write a specific FORMAT_DIVERGENCE_JUSTIFICATION. Write the complete package to $editorial. Do not redefine strategy."}
    'ART_DIRECTION' {"$common Execute the Art Director stage. Read agents/b2a-art-director/SOUL.md, agents/b2a-art-director/SKILL.md, $editorial, input/B2A/CONTEXT-INDEX.md, only the canonical VISUAL BRAND sources named there, $requestPath, and selected media. Write the complete package to $direction. Preserve editorial content and include STRATEGIC_OVERRIDES: NONE. Return conceptual conflicts to the Editor; never correct strategy silently."}
    'PRODUCTION' {"$common Execute the Producer specification stage. Read agents/b2a-content-producer/SOUL.md, agents/b2a-content-producer/SKILL.md, $editorial and $direction. Do not read the complete marketing strategy. Generate editable HTML/CSS sources under $sourceRoot and a machine-readable render spec at $specPath. The spec must contain job_id, editorial_package, art_direction_package, strategic_overrides NONE, editorial_overrides NONE, art_direction_overrides NONE, format, canvas width/height, output_directory exactly $($state.output_root), slides with source_html/output_file, assets, fonts, logo required/path, and safe_zone. Do not change message or direction for layout convenience; return technical impossibility to the Art Director. Do not render; the orchestrator calls Playwright. Refinement report: $RefinementReport"}
  }
  $images=@(Get-ChildItem -LiteralPath $state.input_root -File|Where-Object{$_.Extension.ToLowerInvariant()-in @('.png','.jpg','.jpeg','.webp')}|ForEach-Object{$_.FullName})
  $arguments=@('exec','--ephemeral','--skip-git-repo-check','--ignore-rules','-s','workspace-write','-C',[string]$config.project_root,'-o',$outputReceipt,$prompt)
  foreach($image in $images){$arguments+=@('-i',$image)}
  & codex @arguments|Out-Host
  if($LASTEXITCODE -ne 0){throw "AGENT_STAGE_FAILED: $Stage"}
}

$expected=switch($Stage){'MARKETING'{if($request.route -eq 'PLAN_ONLY'){$marketingPlan}else{$marketingDemand}}'EDITORIAL'{$editorial}'ART_DIRECTION'{$direction}'PRODUCTION'{$specPath}}
if(-not(Test-Path -LiteralPath $expected -PathType Leaf)){throw "MISSING_STAGE_OUTPUT: $expected"}
if($Stage -eq 'MARKETING'){
  $content=Get-Content -LiteralPath $expected -Raw -Encoding UTF8
  if($request.route -eq 'PLAN_ONLY'){
    if((Get-ContractField $content 'STATUS') -ne 'PLAN_READY'){throw 'MARKETING_PLAN_INVALID_STATUS'}
    Add-B2AFilesystemManifestEntry -JobId $JobId -Path $expected -Type 'marketing_plan' -Stage 'MARKETING' -Config $config
  } else {
    foreach($field in @('ID','MODE','BUSINESS_OBJECTIVE','MARKETING_OBJECTIVE','AUDIENCE','JOURNEY_STAGE','OPPORTUNITY','WHY_NOW','CHANNEL','TIMING','PRIORITY','PILLAR','CONTENT_FUNCTION','FORMAT_INTENT','AVAILABLE_ASSETS','RESEARCH_EVIDENCE','CONSTRAINTS','HANDOFF_TO_EDITOR','STATUS')){if([string]::IsNullOrWhiteSpace((Get-ContractField $content $field))){throw "MARKETING_DEMAND_MISSING_FIELD: $field"}}
    $status=Get-ContractField $content 'STATUS'
    if($status -notin @('READY_FOR_EDITOR','DO_NOT_PRIORITIZE')){throw "MARKETING_DEMAND_INVALID_STATUS: $status"}
    Add-B2AFilesystemManifestEntry -JobId $JobId -Path $expected -Type 'marketing_demand' -Stage 'MARKETING' -Config $config
  }
}
if($Stage -eq 'EDITORIAL'){
  $demandContent=Get-Content -LiteralPath $marketingDemand -Raw -Encoding UTF8
  $editorContent=Get-Content -LiteralPath $editorial -Raw -Encoding UTF8
  foreach($field in @('BUSINESS_OBJECTIVE','MARKETING_OBJECTIVE','AUDIENCE','JOURNEY_STAGE','PILLAR')){
    $expectedValue=Get-ContractField $demandContent $field
    $actualValue=Get-ContractField $editorContent $field
    if([string]::IsNullOrWhiteSpace($actualValue) -or -not $actualValue.Equals($expectedValue,[StringComparison]::OrdinalIgnoreCase)){throw "EDITOR_STRATEGY_OVERRIDE: $field"}
  }
  $formatIntent=Get-ContractField $demandContent 'FORMAT_INTENT'
  $finalFormat=Get-ContractField $editorContent 'FINAL_FORMAT'
  if([string]::IsNullOrWhiteSpace($finalFormat)){throw 'EDITORIAL_PACKAGE_MISSING_FIELD: FINAL_FORMAT'}
  if(-not $finalFormat.Equals($formatIntent,[StringComparison]::OrdinalIgnoreCase) -and [string]::IsNullOrWhiteSpace((Get-ContractField $editorContent 'FORMAT_DIVERGENCE_JUSTIFICATION'))){throw 'EDITOR_FORMAT_DIVERGENCE_WITHOUT_JUSTIFICATION'}
}
if($Stage -eq 'ART_DIRECTION'){
  $editorContent=Get-Content -LiteralPath $editorial -Raw -Encoding UTF8
  $artContent=Get-Content -LiteralPath $direction -Raw -Encoding UTF8
  if((Get-ContractField $artContent 'STRATEGIC_OVERRIDES') -ne 'NONE'){throw 'ART_DIRECTION_STRATEGY_OVERRIDE'}
  foreach($field in @('BUSINESS_OBJECTIVE','MARKETING_OBJECTIVE','AUDIENCE','JOURNEY_STAGE','PILLAR')){
    $artValue=Get-ContractField $artContent $field
    if(-not [string]::IsNullOrWhiteSpace($artValue)){
      $editorValue=Get-ContractField $editorContent $field
      if(-not $artValue.Equals($editorValue,[StringComparison]::OrdinalIgnoreCase)){throw "ART_DIRECTION_STRATEGY_OVERRIDE: $field"}
    }
  }
}
if($Stage -eq 'PRODUCTION'){
  $spec=Get-Content -LiteralPath $specPath -Raw -Encoding UTF8|ConvertFrom-Json
  foreach($field in @('strategic_overrides','editorial_overrides','art_direction_overrides')){
    if(-not($spec.PSObject.Properties.Name -contains $field) -or [string]$spec.$field -ne 'NONE'){throw "PRODUCER_SCOPE_OVERRIDE: $field"}
  }
}
[pscustomobject]@{stage=$Stage;runner=$Runner;status='PASS';output=$expected}
