$root=Split-Path $PSScriptRoot -Parent
function Assert($x,$m){if(-not $x){throw "FAIL: $m"}}
Assert ((Test-Path (Join-Path $root 'runs/B2A-REFORMA-CONCLUIDA-001-v2/STATE.json')),'STATE persistente')
$s=Get-Content (Join-Path $root 'runs/B2A-REFORMA-CONCLUIDA-001-v2/STATE.json') -Raw|ConvertFrom-Json
Assert ($s.current_stage -eq 'FINAL_REVIEW'),'stage final'
Assert ($s.feedback_targets.Count -eq 3),'targets'
Assert ((Test-Path (Join-Path $root 'runs/B2A-REFORMA-CONCLUIDA-001-v2/FEEDBACK.md')),'feedback persistido')
Write-Output 'PASS: persistência, gate final e feedback por camada'
