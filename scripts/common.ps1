Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Invoke-DemoCheck {
    param(
        [Parameter(Mandatory = $true)][string]$Branch,
        [Parameter(Mandatory = $true)][string]$Executable,
        [Parameter(Mandatory = $true)][string[]]$Arguments
    )

    $demoPath = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "..\..\sast-comparison-demo"))
    $safePath = $demoPath.Replace("\", "/")
    if (-not (Test-Path -LiteralPath (Join-Path $demoPath ".git"))) {
        throw "Sibling demo repository was not found: $demoPath"
    }

    $changes = & git -c "safe.directory=$safePath" -C $demoPath status --porcelain
    if ($LASTEXITCODE -ne 0 -or $changes) {
        throw "The demo worktree must be clean before verification."
    }

    $originalBranch = (& git -c "safe.directory=$safePath" -C $demoPath branch --show-current).Trim()
    if (-not $originalBranch) {
        throw "Verification requires a named branch to be checked out."
    }

    try {
        & git -c "safe.directory=$safePath" -C $demoPath switch --quiet $Branch
        if ($LASTEXITCODE -ne 0) {
            throw "Could not switch to $Branch"
        }

        $resolvedExecutable = (Get-Command $Executable -ErrorAction Stop).Source
        $startInfo = [Diagnostics.ProcessStartInfo]::new()
        $startInfo.FileName = $resolvedExecutable
        $startInfo.WorkingDirectory = $demoPath
        $startInfo.UseShellExecute = $false
        $startInfo.RedirectStandardOutput = $true
        $startInfo.RedirectStandardError = $true
        $startInfo.EnvironmentVariables["DEMO_REPO"] = $demoPath
        $startInfo.Arguments = (($Arguments | ForEach-Object { '"' + ($_ -replace '"', '\"') + '"' }) -join " ")

        $process = [Diagnostics.Process]::new()
        $process.StartInfo = $startInfo
        [void]$process.Start()
        if (-not $process.WaitForExit(60000)) {
            $process.Kill()
            throw "Verification timed out after 60 seconds."
        }

        $stdout = $process.StandardOutput.ReadToEnd()
        $stderr = $process.StandardError.ReadToEnd()
        if ($stdout) { Write-Host $stdout.TrimEnd() }
        if ($stderr) { Write-Error $stderr.TrimEnd() }
        if ($process.ExitCode -ne 0) {
            throw "Verification failed with exit code $($process.ExitCode)."
        }
    }
    finally {
        & git -c "safe.directory=$safePath" -C $demoPath switch --quiet $originalBranch
        if ($LASTEXITCODE -ne 0) {
            Write-Warning "Could not restore branch $originalBranch"
        }
    }
}
