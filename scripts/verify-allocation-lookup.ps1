. "$PSScriptRoot/common.ps1"
$check = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "../checks/allocation-lookup.js"))
Invoke-DemoCheck -Branch "feature/allocation-lookup" -Executable "node" -Arguments @($check)
