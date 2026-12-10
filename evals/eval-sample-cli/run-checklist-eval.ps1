$ErrorActionPreference = 'Stop'

$evalPath = Join-Path $PSScriptRoot 'checklist.eval.yaml'
$repoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$previousCopilotHomeSetting = $env:EVALUATE_USE_HOST_COPILOT_HOME

Push-Location -LiteralPath $repoRoot
try {
    $env:EVALUATE_USE_HOST_COPILOT_HOME = '1'
    & vally eval --eval-spec $evalPath --model 'gpt-6-luna,claude-haiku-5.5' --max-retries 0
    $exitCode = $LASTEXITCODE
}
finally {
    $env:EVALUATE_USE_HOST_COPILOT_HOME = $previousCopilotHomeSetting
    Pop-Location
}

exit $exitCode
