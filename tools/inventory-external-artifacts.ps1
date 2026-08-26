[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)][string]$SourceDirectory,
  [string]$OutputDirectory='runs\workspace-recovery'
)

$ErrorActionPreference='Stop'
Import-Module (Join-Path $PSScriptRoot 'workspace-guard.psm1') -Force
$config=Import-B2AWorkspaceConfig
$source=Assert-B2AWorkspacePath READ_PATH $SourceDirectory -ExternalAuthorized -Config $config
$destination=Assert-B2AWorkspacePath OUTPUT_DIRECTORY $OutputDirectory -Config $config
if(-not(Test-Path -LiteralPath $source -PathType Container)){throw "Diretório externo não encontrado: $source"}
New-Item -ItemType Directory -Path $destination -Force | Out-Null
$outputPath=Assert-B2AWorkspacePath WRITE_PATH (Join-Path $destination 'EXTERNAL-ARTIFACTS.json') -Config $config

function Get-LikelyRole([System.IO.FileInfo]$File){
  $extension=$File.Extension.ToLowerInvariant()
  $name=$File.Name.ToLowerInvariant()
  if($name -match '^slide-\d+\.png$'){'final_social_artifact'}
  elseif($extension -in @('.html','.css','.js','.mjs')){'render_source'}
  elseif($extension -in @('.jpg','.jpeg','.webp','.gif','.svg','.mp4','.mov')){'source_media'}
  elseif($extension -eq '.png' -and $name -match 'qa|preview|contact|sheet'){'qa_evidence'}
  elseif($extension -in @('.md','.txt','.json')){'documentation_or_metadata'}
  else{'supporting_artifact'}
}

function Get-Dependency([System.IO.FileInfo]$File){
  switch($File.Extension.ToLowerInvariant()){
    '.html' {'CSS, JavaScript e assets referenciados no documento'}
    '.css' {'fontes e assets referenciados por URL'}
    '.js' {'DOM e estrutura HTML correspondente'}
    '.mjs' {'Node.js e dependências declaradas pelo projeto'}
    '.png' {'nenhuma dependência de runtime; preservar perfil de cor e dimensões'}
    '.jpg' {'nenhuma dependência de runtime; preservar bytes e metadados'}
    '.jpeg' {'nenhuma dependência de runtime; preservar bytes e metadados'}
    '.mp4' {'codec compatível no ambiente de produção'}
    default {'verificação manual antes de eventual recuperação'}
  }
}

$items=@(Get-ChildItem -LiteralPath $source -Recurse -File | Sort-Object FullName | ForEach-Object {
  [pscustomobject][ordered]@{
    absolute_path=$_.FullName
    relative_path=$_.FullName.Substring($source.Length).TrimStart('\')
    type=$_.Extension.TrimStart('.').ToLowerInvariant()
    size=$_.Length
    sha256=(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    likely_role=Get-LikelyRole $_
    safe_to_copy=$true
    possible_dependency=Get-Dependency $_
  }
})

$inventory=[pscustomobject][ordered]@{
  schema_version='1.0'
  generated_at=(Get-Date).ToString('o')
  source_directory=$source
  policy='READ_ONLY_INVENTORY; NOTHING_COPIED'
  item_count=$items.Count
  total_size=($items | Measure-Object -Property size -Sum).Sum
  items=$items
}
$inventory | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $outputPath -Encoding UTF8
Add-B2AFilesystemManifestEntry -JobId 'workspace-recovery' -Path $outputPath -Type 'external_artifact_inventory' -Stage 'RECOVERY_PLANNING' -Config $config
$inventory
