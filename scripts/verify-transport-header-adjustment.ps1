. "$PSScriptRoot/common.ps1"
$check = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "../checks/transport-header-adjustment.js"))
Invoke-DemoCheck -Branch "feature/transport-header-adjustment" -Executable "node" -Arguments @($check)
