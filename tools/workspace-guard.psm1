Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$script:CanonicalConfigPath = Join-Path (Split-Path $PSScriptRoot -Parent) 'config\workspace.json'

function Import-B2AWorkspaceConfig {
  [CmdletBinding()]
  param()
  if (-not (Test-Path -LiteralPath $script:CanonicalConfigPath -PathType Leaf)) {
    throw "STATE_INVALID_WORKSPACE: canonical config not found: $script:CanonicalConfigPath"
  }
  $config = Get-Content -LiteralPath $script:CanonicalConfigPath -Raw | ConvertFrom-Json
  $required = @('project_name','project_root','input_root','runs_root','agents_root','templates_root','temporary_root')
  foreach ($key in $required) {
    if (-not $config.PSObject.Properties.Name.Contains($key) -or [string]::IsNullOrWhiteSpace([string]$config.$key)) {
      throw "STATE_INVALID_WORKSPACE: workspace.json missing $key"
    }
  }
  $configRoot = [IO.Path]::GetFullPath((Split-Path (Split-Path $script:CanonicalConfigPath -Parent) -Parent)).TrimEnd('\')
  $declaredRoot = [IO.Path]::GetFullPath([string]$config.project_root).TrimEnd('\')
  if (-not $configRoot.Equals($declaredRoot, [StringComparison]::OrdinalIgnoreCase)) {
    throw "STATE_INVALID_WORKSPACE: config location and project_root disagree"
  }
  return $config
}

function Resolve-B2AWorkspacePath {
  [CmdletBinding()]
  param(
    [Parameter(Mandatory=$true)][string]$Path,
    [psobject]$Config = (Import-B2AWorkspaceConfig)
  )
  $candidate = if ([IO.Path]::IsPathRooted($Path)) { $Path } else { Join-Path ([string]$Config.project_root) $Path }
  $full = [IO.Path]::GetFullPath($candidate)

  # Resolve existing symlinks/junctions one segment at a time. Missing descendants
  # remain anchored to the nearest physically resolved parent.
  for ($cycle = 0; $cycle -lt 16; $cycle++) {
    $volumeRoot = [IO.Path]::GetPathRoot($full)
    $relative = $full.Substring($volumeRoot.Length)
    $segments = @($relative -split '[\\/]' | Where-Object { $_ -ne '' })
    $cursor = $volumeRoot
    $rewritten = $false
    for ($index = 0; $index -lt $segments.Count; $index++) {
      $next = Join-Path $cursor $segments[$index]
      if (Test-Path -LiteralPath $next) {
        $item = Get-Item -LiteralPath $next -Force
        $isReparse = (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0)
        $targetProperty = $item.PSObject.Properties['Target']
        if ($isReparse -and $targetProperty -and $item.Target) {
          $target = [string](@($item.Target)[0])
          if (-not [IO.Path]::IsPathRooted($target)) {
            $target = Join-Path (Split-Path $item.FullName -Parent) $target
          }
          $remaining = @($segments | Select-Object -Skip ($index + 1))
          $full = [IO.Path]::GetFullPath($(if ($remaining.Count) { Join-Path $target ($remaining -join '\') } else { $target }))
          $rewritten = $true
          break
        }
        $cursor = $item.FullName
      } else {
        $tail = @($segments | Select-Object -Skip $index)
        $full = [IO.Path]::GetFullPath((Join-Path $cursor ($tail -join '\')))
        break
      }
    }
    if (-not $rewritten) { return $full.TrimEnd('\') }
  }
  throw "STATE_INVALID_WORKSPACE: excessive reparse-point resolution: $Path"
}

function Test-B2AWorkspacePath {
  [CmdletBinding()]
  param(
    [Parameter(Mandatory=$true)][ValidateSet('READ_PATH','WRITE_PATH','COPY_SOURCE','COPY_DESTINATION','MOVE_SOURCE','MOVE_DESTINATION','OUTPUT_DIRECTORY','TEMP_DIRECTORY')][string]$Operation,
    [Parameter(Mandatory=$true)][string]$Path,
    [switch]$ExternalAuthorized,
    [psobject]$Config = (Import-B2AWorkspaceConfig)
  )
  $root = Resolve-B2AWorkspacePath -Path ([string]$Config.project_root) -Config $Config
  $resolved = Resolve-B2AWorkspacePath -Path $Path -Config $Config
  $inside = $resolved.Equals($root, [StringComparison]::OrdinalIgnoreCase) -or $resolved.StartsWith($root + '\', [StringComparison]::OrdinalIgnoreCase)
  $sourceOperation = $Operation -in @('READ_PATH','COPY_SOURCE','MOVE_SOURCE')
  $allowed = $inside -or ($sourceOperation -and $ExternalAuthorized)
  $code = if ($allowed) { 'ALLOW' } elseif ($Operation -in @('WRITE_PATH','COPY_DESTINATION','MOVE_DESTINATION','OUTPUT_DIRECTORY','TEMP_DIRECTORY')) { 'BLOCK_WRITE_OUTSIDE_PROJECT_ROOT' } else { 'BLOCKED_BY_WORKSPACE' }
  [pscustomobject]@{
    operation = $Operation
    requested_path = $Path
    resolved_path = $resolved
    project_root = $root
    inside_project_root = $inside
    external_authorized = [bool]$ExternalAuthorized
    decision = if ($allowed) { 'PASS' } else { 'BLOCK' }
    code = $code
  }
}

function Assert-B2AWorkspacePath {
  [CmdletBinding()]
  param(
    [Parameter(Mandatory=$true)][ValidateSet('READ_PATH','WRITE_PATH','COPY_SOURCE','COPY_DESTINATION','MOVE_SOURCE','MOVE_DESTINATION','OUTPUT_DIRECTORY','TEMP_DIRECTORY')][string]$Operation,
    [Parameter(Mandatory=$true)][string]$Path,
    [switch]$ExternalAuthorized,
    [psobject]$Config = (Import-B2AWorkspaceConfig)
  )
  $result = Test-B2AWorkspacePath -Operation $Operation -Path $Path -ExternalAuthorized:$ExternalAuthorized -Config $Config
  if ($result.decision -ne 'PASS') {
    throw "$($result.code): $($result.resolved_path)"
  }
  return $result.resolved_path
}

function Add-B2AFilesystemManifestEntry {
  [CmdletBinding()]
  param(
    [Parameter(Mandatory=$true)][string]$JobId,
    [Parameter(Mandatory=$true)][string]$Path,
    [Parameter(Mandatory=$true)][string]$Type,
    [Parameter(Mandatory=$true)][string]$Stage,
    [psobject]$Config = (Import-B2AWorkspaceConfig)
  )
  $resolved = Assert-B2AWorkspacePath -Operation WRITE_PATH -Path $Path -Config $Config
  $runRoot = Assert-B2AWorkspacePath -Operation OUTPUT_DIRECTORY -Path (Join-Path ([string]$Config.runs_root) $JobId) -Config $Config
  $manifestPath = Assert-B2AWorkspacePath -Operation WRITE_PATH -Path (Join-Path $runRoot 'FILESYSTEM-MANIFEST.json') -Config $Config
  if (Test-Path -LiteralPath $manifestPath) {
    $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
  } else {
    $manifest = [pscustomobject]@{ job_id=$JobId; project_root=$Config.project_root; artifacts=@(); updated_at=(Get-Date).ToString('o') }
  }
  $artifacts = @($manifest.artifacts)
  if (-not ($artifacts | Where-Object { $_.path -eq $resolved })) {
    $artifacts += [pscustomobject]@{ path=$resolved; type=$Type; stage=$Stage; created_at=(Get-Date).ToString('o') }
  }
  $manifest.artifacts = $artifacts
  $manifest.updated_at = (Get-Date).ToString('o')
  $json=$manifest|ConvertTo-Json -Depth 8
  for($attempt=1;$attempt-le20;$attempt++){
    try{$json|Set-Content -LiteralPath $manifestPath -Encoding UTF8;break}catch [IO.IOException]{if($attempt-eq20){throw};Start-Sleep -Milliseconds 150}
  }
}

Export-ModuleMember -Function Import-B2AWorkspaceConfig,Resolve-B2AWorkspacePath,Test-B2AWorkspacePath,Assert-B2AWorkspacePath,Add-B2AFilesystemManifestEntry
