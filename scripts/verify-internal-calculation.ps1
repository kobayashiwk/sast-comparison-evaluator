. "$PSScriptRoot/common.ps1"
$check = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "../checks/internal-calculation.js"))
Invoke-DemoCheck -Branch "feature/internal-calculation" -Executable "node" -Arguments @($check)
