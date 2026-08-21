. "$PSScriptRoot/common.ps1"
$check = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "../checks/transport-defaults.js"))
Invoke-DemoCheck -Branch "feature/transport-defaults" -Executable "node" -Arguments @($check)
