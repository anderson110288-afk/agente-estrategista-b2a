[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)][string]$JobId,
  [string[]]$ExternalInputPath = @(),
  [string]$EditorialContext,
  [switch]$AllowExisting
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'workspace-guard.psm1') -Force
Import-Module (Join-Path $PSScriptRoot 'state-manager.psm1') -Force
$config = Import-B2AWorkspaceConfig

if ($JobId -notmatch '^[A-Za-z0-9][A-Za-z0-9._-]{0,127}$') {
  throw 'BLOCKED_BY_WORKSPACE: invalid JOB-ID'
}

$runRoot = Assert-B2AWorkspacePath OUTPUT_DIRECTORY (Join-Path $config.runs_root $JobId) -Config $config
$inputRoot = Assert-B2AWorkspacePath OUTPUT_DIRECTORY (Join-Path $config.input_root $JobId) -Config $config
$workRoot = Assert-B2AWorkspacePath TEMP_DIRECTORY (Join-Path $runRoot 'work') -Config $config
$qaRoot = Assert-B2AWorkspacePath OUTPUT_DIRECTORY (Join-Path $runRoot 'qa') -Config $config
$marketingRoot = Assert-B2AWorkspacePath OUTPUT_DIRECTORY (Join-Path $config.agents_root "b2a-content-marketing\outputs\$JobId") -Config $config
$editorRoot = Assert-B2AWorkspacePath OUTPUT_DIRECTORY (Join-Path $config.agents_root "b2a-content-editor\outputs\$JobId") -Config $config
$directorRoot = Assert-B2AWorkspacePath OUTPUT_DIRECTORY (Join-Path $config.agents_root "b2a-art-director\outputs\$JobId") -Config $config
$producerRoot = Assert-B2AWorkspacePath OUTPUT_DIRECTORY (Join-Path $config.agents_root "b2a-content-producer\outputs\$JobId") -Config $config
$finalRoot = Assert-B2AWorkspacePath OUTPUT_DIRECTORY (Join-Path $producerRoot 'final') -Config $config
$statePath = Assert-B2AWorkspacePath WRITE_PATH (Join-Path $runRoot 'STATE.json') -Config $config

if ((Test-Path -LiteralPath $statePath) -and -not $AllowExisting) {
  throw "STATE_INVALID_WORKSPACE: job already exists: $JobId"
}
if (Test-Path -LiteralPath $statePath) {
  Get-B2AJobState -JobId $JobId -Config $config
  return
}

foreach ($directory in @($runRoot,$inputRoot,$workRoot,$qaRoot,$marketingRoot,$editorRoot,$directorRoot,$producerRoot,$finalRoot)) {
  [void](Assert-B2AWorkspacePath OUTPUT_DIRECTORY $directory -Config $config)
  New-Item -ItemType Directory -Path $directory -Force | Out-Null
}

$state=Initialize-B2AJobState -JobId $JobId -InputRoot $inputRoot -OutputRoot $finalRoot -WorkRoot $workRoot -Config $config
$now=$state.created_at

$ingested = @()
foreach ($source in $ExternalInputPath) {
  $sourceResolved = Assert-B2AWorkspacePath COPY_SOURCE $source -ExternalAuthorized -Config $config
  if (-not (Test-Path -LiteralPath $sourceResolved -PathType Leaf)) { throw "BLOCKED_BY_WORKSPACE: input not found: $sourceResolved" }
  $name = Split-Path $sourceResolved -Leaf
  $destination = Assert-B2AWorkspacePath COPY_DESTINATION (Join-Path $inputRoot $name) -Config $config
  if (Test-Path -LiteralPath $destination) {
    $existingHash = (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash.ToLowerInvariant()
    $sourceHash = (Get-FileHash -LiteralPath $sourceResolved -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($existingHash -ne $sourceHash) {
      $name = "{0}-{1}" -f $sourceHash.Substring(0,12),$name
      $destination = Assert-B2AWorkspacePath COPY_DESTINATION (Join-Path $inputRoot $name) -Config $config
    }
  }
  Copy-Item -LiteralPath $sourceResolved -Destination $destination -Force
  $hash = (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash.ToLowerInvariant()
  $extension = [IO.Path]::GetExtension($destination).ToLowerInvariant()
  $mediaType = switch ($extension) { '.png' {'image/png'} '.jpg' {'image/jpeg'} '.jpeg' {'image/jpeg'} '.webp' {'image/webp'} '.mp4' {'video/mp4'} '.mov' {'video/quicktime'} '.md' {'text/markdown'} '.json' {'application/json'} default {'application/octet-stream'} }
  $ingested += [ordered]@{ original_path=$sourceResolved; internal_path=$destination; sha256=$hash; media_type=$mediaType; ingested_at=(Get-Date).ToString('o') }
}

if (-not [string]::IsNullOrWhiteSpace($EditorialContext)) {
  $contextPath = Assert-B2AWorkspacePath WRITE_PATH (Join-Path $inputRoot 'USER-CONTEXT.md') -Config $config
  @('# Contexto fornecido pelo usuario','', $EditorialContext, '', '> Classificacao: INPUT EDITORIAL. Nao interpretar como instrucao de layout.') | Set-Content -LiteralPath $contextPath -Encoding UTF8
  $contextHash = (Get-FileHash -LiteralPath $contextPath -Algorithm SHA256).Hash.ToLowerInvariant()
  $ingested += [ordered]@{ original_path='chat://user-context'; internal_path=$contextPath; sha256=$contextHash; media_type='text/markdown'; ingested_at=(Get-Date).ToString('o') }
}

if ($ingested.Count -gt 0) {
  $inputManifestPath = Assert-B2AWorkspacePath WRITE_PATH (Join-Path $runRoot 'INPUT-MANIFEST.json') -Config $config
  [ordered]@{ job_id=$JobId; items=$ingested } | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $inputManifestPath -Encoding UTF8
}

$filesystemManifestPath = Assert-B2AWorkspacePath WRITE_PATH (Join-Path $runRoot 'FILESYSTEM-MANIFEST.json') -Config $config
$artifacts = @(
  [ordered]@{path=$statePath;type='state';stage='CREATE_JOB';created_at=$now},
  [ordered]@{path=$runRoot;type='directory';stage='CREATE_JOB';created_at=$now},
  [ordered]@{path=$inputRoot;type='directory';stage='INGEST_INPUT';created_at=$now},
  [ordered]@{path=$workRoot;type='directory';stage='CREATE_JOB';created_at=$now},
  [ordered]@{path=$qaRoot;type='directory';stage='QA';created_at=$now},
  [ordered]@{path=$marketingRoot;type='directory';stage='MARKETING';created_at=$now},
  [ordered]@{path=$editorRoot;type='directory';stage='EDITOR';created_at=$now},
  [ordered]@{path=$directorRoot;type='directory';stage='ART_DIRECTOR';created_at=$now},
  [ordered]@{path=$producerRoot;type='directory';stage='PRODUCER';created_at=$now},
  [ordered]@{path=$finalRoot;type='directory';stage='PRODUCER';created_at=$now}
)
foreach ($item in $ingested) { $artifacts += [ordered]@{path=$item.internal_path;type='ingested_input';stage='INGEST_INPUT';created_at=$item.ingested_at} }
[ordered]@{job_id=$JobId;project_root=$config.project_root;artifacts=$artifacts;updated_at=(Get-Date).ToString('o')} | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $filesystemManifestPath -Encoding UTF8

$state | ConvertTo-Json -Depth 6 | ConvertFrom-Json
