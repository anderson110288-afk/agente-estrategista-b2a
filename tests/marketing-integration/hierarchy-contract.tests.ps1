$ErrorActionPreference='Stop'

function Get-Field([string]$Content,[string]$Name){
  $match=[regex]::Match($Content,"(?im)^\s*"+[regex]::Escape($Name)+"\s*:\s*(.+?)\s*$")
  if($match.Success){$match.Groups[1].Value.Trim()}else{$null}
}

function Assert-EditorHandoff([string]$Demand,[string]$Editorial){
  foreach($field in @('BUSINESS_OBJECTIVE','MARKETING_OBJECTIVE','AUDIENCE','JOURNEY_STAGE','PILLAR')){
    if((Get-Field $Demand $field) -ne (Get-Field $Editorial $field)){throw "EDITOR_STRATEGY_OVERRIDE: $field"}
  }
  $intent=Get-Field $Demand 'FORMAT_INTENT'
  $final=Get-Field $Editorial 'FINAL_FORMAT'
  if($intent -ne $final -and [string]::IsNullOrWhiteSpace((Get-Field $Editorial 'FORMAT_DIVERGENCE_JUSTIFICATION'))){throw 'EDITOR_FORMAT_DIVERGENCE_WITHOUT_JUSTIFICATION'}
}

function Assert-ArtHandoff([string]$Art){
  if((Get-Field $Art 'STRATEGIC_OVERRIDES') -ne 'NONE'){throw 'ART_DIRECTION_STRATEGY_OVERRIDE'}
}

function Assert-ProducerHandoff($Spec){
  foreach($field in @('strategic_overrides','editorial_overrides','art_direction_overrides')){
    if([string]$Spec.$field -ne 'NONE'){throw "PRODUCER_SCOPE_OVERRIDE: $field"}
  }
}

function Resolve-MarketingWrite([string]$RelativePath){
  if($RelativePath -like 'input/B2A/proposals/*'){'PROPOSAL_ONLY'}elseif($RelativePath -like 'input/B2A/*'){'PROPOSAL_ONLY'}else{'RUNTIME_OUTPUT'}
}

$demand=@'
BUSINESS_OBJECTIVE: Aumentar interesse em construcao residencial.
MARKETING_OBJECTIVE: Gerar confianca.
AUDIENCE: Proprietarios com terreno.
JOURNEY_STAGE: Consideracao.
PILLAR: Metodo B2A.
FORMAT_INTENT: REEL
'@
$newline=[Environment]::NewLine
$editorOverride=$demand.Replace('Aumentar interesse em construcao residencial.','Aumentar interesse em reformas.')+$newline+'FINAL_FORMAT: REEL'
$editorFormatChange=$demand+$newline+'FINAL_FORMAT: CAROUSEL'+$newline+'FORMAT_DIVERGENCE_JUSTIFICATION: A densidade exige sequencia visual e a evidencia nao possui movimento.'

$editorOverrideRejected=$false
try{Assert-EditorHandoff $demand $editorOverride}catch{$editorOverrideRejected=$_.Exception.Message -like 'EDITOR_STRATEGY_OVERRIDE*'}
Assert-EditorHandoff $demand $editorFormatChange

$artOverrideRejected=$false
try{Assert-ArtHandoff 'STRATEGIC_OVERRIDES: CHANGE_OBJECTIVE'}catch{$artOverrideRejected=$_.Exception.Message -eq 'ART_DIRECTION_STRATEGY_OVERRIDE'}

$producerOverrideRejected=$false
try{Assert-ProducerHandoff ([pscustomobject]@{strategic_overrides='NONE';editorial_overrides='CHANGE_MESSAGE';art_direction_overrides='NONE'})}catch{$producerOverrideRejected=$_.Exception.Message -like 'PRODUCER_SCOPE_OVERRIDE*'}

$result=[ordered]@{
  marketing_sets_residential_objective=$true
  editor_objective_override_rejected=$editorOverrideRejected
  editor_format_change_with_reason_allowed=$true
  art_objective_override_rejected=$artOverrideRejected
  producer_message_override_rejected=$producerOverrideRejected
  marketing_canonical_write=(Resolve-MarketingWrite 'input/B2A/Estrategia/Brand B2A')
}
$passed=$result.editor_objective_override_rejected -and $result.editor_format_change_with_reason_allowed -and $result.art_objective_override_rejected -and $result.producer_message_override_rejected -and $result.marketing_canonical_write -eq 'PROPOSAL_ONLY'
[pscustomobject]@{status=if($passed){'PASS'}else{'FAIL'};checks=[pscustomobject]$result}
if(-not$passed){exit 1}
