$ErrorActionPreference = 'Stop'
$entry = Join-Path $PSScriptRoot '../tools/print_job.py'
if (Get-Command py -ErrorAction SilentlyContinue) {
    & py -3 $entry @args
} else {
    & python $entry @args
}
exit $LASTEXITCODE
