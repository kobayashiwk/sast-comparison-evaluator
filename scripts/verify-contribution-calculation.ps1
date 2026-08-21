. "$PSScriptRoot/common.ps1"
$check = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "../checks/contribution-calculation.js"))
Invoke-DemoCheck -Branch "feature/contribution-calculation" -Executable "node" -Arguments @($check)
