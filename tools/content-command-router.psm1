$ErrorActionPreference='Stop'

function ConvertTo-B2ANormalizedText {
  param([Parameter(Mandatory=$true)][string]$Text)
  $formD=$Text.Normalize([Text.NormalizationForm]::FormD)
  $builder=New-Object Text.StringBuilder
  foreach($character in $formD.ToCharArray()){
    if([Globalization.CharUnicodeInfo]::GetUnicodeCategory($character) -ne [Globalization.UnicodeCategory]::NonSpacingMark){
      [void]$builder.Append($character)
    }
  }
  $builder.ToString().Normalize([Text.NormalizationForm]::FormC).ToLowerInvariant().Trim()
}

function Resolve-B2AContentCommand {
  [CmdletBinding()]
  param([Parameter(Mandatory=$true)][string]$CommandText)
  $normalized=ConvertTo-B2ANormalizedText $CommandText
  $control=if($normalized -match '^aprovad[oa][.!\s]*$'){'APPROVE'}
    elseif($normalized -match '^refazer\b'){'REMAKE'}
    elseif($normalized -match '^rejeitad[oa][.!\s]*$'){'REJECT'}
    elseif($normalized -match '^continuar[.!\s]*$'){'CONTINUE'}
    else{$null}
  if($control){
    return [pscustomobject]@{recognized=$true;action=$control;mode='STANDARD';all_opportunities=$false;normalized_text=$normalized}
  }
  $hasPlanVerb=$normalized -match '\b(planeje|planejar|planejamento|monte|montar|organize|organizar|defina|definir|sugira|sugerir)\b'
  $hasPlanObject=$normalized -match '\b(semana|mes|proximos?\s+\d+\s+dias|conteudo|conteudos|calendario|pauta|pautas|publicar|publicacao|publicacoes|plano editorial)\b'
  $hasPlanQuestion=($normalized -match '\bo que\b.*\b(devemos|deveriamos)\b.*\b(publicar|produzir)\b') -or ($normalized -match '\bqual\b.*\bpauta\b')
  $isPlan=($hasPlanVerb -and $hasPlanObject) -or $hasPlanQuestion
  if($isPlan){
    return [pscustomobject]@{recognized=$true;action='PLAN_ONLY';mode=if($normalized -match 'modo detalhado'){'DETAILED'}else{'STANDARD'};all_opportunities=$false;normalized_text=$normalized}
  }
  $hasVerb=$normalized -match '\b(produza|produzir|crie|criar|faca|fazer|use|usar)\b'
  $hasContent=$normalized -match '\b(conteudo|conteudos|post|posts)\b'
  $hasMaterial=$normalized -match '\b(imagem|imagens|foto|fotos|midia|midias|material|obra)\b'
  $recognized=($hasVerb -and $hasContent) -or (($normalized -match '\b(use|usar)\b') -and $hasMaterial)
  [pscustomobject]@{
    recognized=$recognized
    action=if($recognized){'PRODUCE'}else{'UNKNOWN'}
    mode=if($normalized -match 'modo detalhado'){'DETAILED'}else{'STANDARD'}
    all_opportunities=($normalized -match 'todos os conteudos possiveis')
    normalized_text=$normalized
  }
}

function New-B2AReadableJobId {
  [CmdletBinding()]
  param([string]$Context,[psobject]$Config,[datetime]$Date=(Get-Date))
  if(-not $Config){
    Import-Module (Join-Path $PSScriptRoot 'workspace-guard.psm1') -Force
    $Config=Import-B2AWorkspaceConfig
  }
  $text=if($Context){ConvertTo-B2ANormalizedText $Context}else{''}
  $subject=if($text -match '\breforma\b'){'REFORMA'}elseif($text -match '\bresidencia\b|\bcasa\b'){'RESIDENCIA'}elseif($text -match '\bobra\b'){'OBRA'}else{'CONTEUDO'}
  $prefix="B2A-$subject-$($Date.ToString('yyyy-MM-dd'))"
  $runsRoot=[string]$Config.runs_root
  $used=@()
  if(Test-Path -LiteralPath $runsRoot){
    $used=@(Get-ChildItem -LiteralPath $runsRoot -Directory -Filter "$prefix-*" | ForEach-Object {
      if($_.Name -match '-(\d{3})$'){[int]$Matches[1]}
    })
  }
  $next=if($used.Count){($used|Measure-Object -Maximum).Maximum+1}else{1}
  '{0}-{1:D3}' -f $prefix,([int]$next)
}

function Get-B2AFinalOutputContract {
  [CmdletBinding()]
  param()
  [pscustomobject]@{
    POST=@('png','jpg')
    CAROUSEL=@('png','jpg')
    STORY=@('png','jpg')
    STORY_SEQUENCE=@('png','jpg')
    REEL=@('mp4')
    CASE=@('png','jpg','mp4')
    html_css_role='EDITABLE_SOURCE_AND_RENDER_ENGINE'
    final_root_pattern='agents/b2a-content-producer/outputs/[JOB-ID]/final/'
  }
}

Export-ModuleMember -Function Resolve-B2AContentCommand,New-B2AReadableJobId,Get-B2AFinalOutputContract
