[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$JobId)
$ErrorActionPreference='Stop'
Import-Module (Join-Path $PSScriptRoot 'workspace-guard.psm1') -Force
Import-Module (Join-Path $PSScriptRoot 'state-manager.psm1') -Force
$config=Import-B2AWorkspaceConfig;$state=Get-B2AJobState -JobId $JobId -Config $config
$producerRoot=Assert-B2AWorkspacePath OUTPUT_DIRECTORY (Split-Path $state.output_root -Parent) -Config $config
$specPath=Assert-B2AWorkspacePath READ_PATH (Join-Path $producerRoot 'source\RENDER-SPEC.json') -Config $config
$manifestPath=Assert-B2AWorkspacePath WRITE_PATH (Join-Path $producerRoot 'PRODUCTION-MANIFEST.json') -Config $config
if(-not(Test-Path $specPath)){throw "MISSING_RENDER_SPEC: $specPath"}
$spec=Get-Content $specPath -Raw|ConvertFrom-Json
if(-not(Resolve-B2AWorkspacePath $spec.output_directory -Config $config).Equals((Resolve-B2AWorkspacePath $state.output_root -Config $config),[StringComparison]::OrdinalIgnoreCase)){throw 'STATE_INVALID_WORKSPACE: render output diverges from canonical output_root'}
foreach($path in @($spec.editorial_package,$spec.art_direction_package)+@($spec.slides|ForEach-Object{$_.source_html})+@($spec.assets)){
  if($path){Assert-B2AWorkspacePath READ_PATH ([string]$path) -Config $config|Out-Null}
}
$renderer=Assert-B2AWorkspacePath READ_PATH (Join-Path $config.agents_root 'b2a-content-producer\html-css-renderer\render.js') -Config $config
$renderOutput=& node $renderer --spec $specPath --manifest $manifestPath
if($LASTEXITCODE -ne 0){throw 'PRODUCTION_RENDER_FAILED'}
$manifest=Get-Content $manifestPath -Raw|ConvertFrom-Json
if($manifest.render_status -ne 'PASS'){throw 'PRODUCTION_MANIFEST_FAILED'}
foreach($output in $manifest.outputs){Assert-B2AWorkspacePath WRITE_PATH ([string]$output) -Config $config|Out-Null;Add-B2AFilesystemManifestEntry -JobId $JobId -Path $output -Type 'final_output' -Stage 'PRODUCTION' -Config $config}
Add-B2AFilesystemManifestEntry -JobId $JobId -Path $manifestPath -Type 'production_manifest' -Stage 'PRODUCTION' -Config $config
$manifest
