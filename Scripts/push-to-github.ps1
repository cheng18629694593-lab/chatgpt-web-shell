[CmdletBinding()]
param(
    [string]$CommitMessage = "Publish ChatGPT web shell",
    [string]$RepositoryUrl = "https://github.com/cheng18629694593-lab/chatgpt-web-shell.git",
    [string]$ProxyUrl = "http://127.0.0.1:7900"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$gitProxyOptions = @()
if (-not [string]::IsNullOrWhiteSpace($ProxyUrl)) {
    # Apply the proxy only to Git processes launched by this script. It does not
    # write to global or repository Git configuration.
    $gitProxyOptions = @("-c", "http.proxy=$ProxyUrl", "-c", "https.proxy=$ProxyUrl")
}

function Invoke-Git {
    param(
        [Parameter(ValueFromRemainingArguments = $true)]
        [string[]]$Arguments
    )

    & git @gitProxyOptions @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Git command failed: git $($Arguments -join ' ')"
    }
}

function Get-GitOutput {
    param(
        [Parameter(ValueFromRemainingArguments = $true)]
        [string[]]$Arguments
    )

    $output = & git @gitProxyOptions @Arguments 2>$null
    return [PSCustomObject]@{
        ExitCode = $LASTEXITCODE
        Lines = @($output)
    }
}

function Invoke-GitNetworkWithRetry {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Description,

        [Parameter(Mandatory = $true)]
        [string[]]$Arguments
    )

    $maximumAttempts = 3
    for ($attempt = 1; $attempt -le $maximumAttempts; $attempt++) {
        try {
            Invoke-Git @Arguments
            return
        } catch {
            if ($attempt -eq $maximumAttempts) {
                throw
            }

            Write-Host "$Description failed (attempt $attempt of $maximumAttempts). Retrying in 3 seconds..."
            Start-Sleep -Seconds 3
        }
    }
}

function Test-RebaseInProgress {
    $mergePath = (Get-GitOutput rev-parse --git-path rebase-merge).Lines | Select-Object -First 1
    $applyPath = (Get-GitOutput rev-parse --git-path rebase-apply).Lines | Select-Object -First 1
    return (Test-Path -LiteralPath $mergePath) -or (Test-Path -LiteralPath $applyPath)
}

function Save-UncommittedChanges {
    $changes = (Get-GitOutput status --porcelain).Lines
    if ($changes.Count -eq 0) {
        return $false
    }

    Invoke-Git stash push --include-untracked --message "push-to-github temporary recovery"
    return $true
}

$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$repositoryCheck = Get-GitOutput -C $projectRoot rev-parse --show-toplevel
if ($repositoryCheck.ExitCode -ne 0) {
    throw "This script must stay in the ChatGPT Web Shell repository. Expected project root: $projectRoot"
}
$repositoryRoot = (Resolve-Path -LiteralPath $repositoryCheck.Lines[0].Trim()).Path
if ($repositoryRoot -ne $projectRoot) {
    throw "This script must stay in the ChatGPT Web Shell repository. Expected project root: $projectRoot"
}

Push-Location $projectRoot
try {
    # An unfinished rebase has no branch checked out. Preserve uncommitted files,
    # abort only that interrupted operation, then restore the files before publishing.
    if (Test-RebaseInProgress) {
        Write-Host "Recovering an interrupted rebase..."
        $stashedForRecovery = Save-UncommittedChanges
        Invoke-Git rebase --abort
        if ($stashedForRecovery) {
            Invoke-Git stash pop
        }
    }

    $branch = (Get-GitOutput branch --show-current).Lines | Select-Object -First 1
    if ($branch -ne "main") {
        throw "Expected branch 'main' after recovery, found '$branch'. Switch to main and run this script again."
    }

    $authorName = (Get-GitOutput config --get user.name).Lines | Select-Object -First 1
    $authorEmail = (Get-GitOutput config --get user.email).Lines | Select-Object -First 1
    if ([string]::IsNullOrWhiteSpace($authorName) -or [string]::IsNullOrWhiteSpace($authorEmail)) {
        throw "Set your Git identity once: git config user.name '<name>'; git config user.email '<verified GitHub email>'"
    }

    $originCheck = Get-GitOutput remote get-url origin
    if ($originCheck.ExitCode -ne 0) {
        Invoke-Git remote add origin $RepositoryUrl
    } elseif ($originCheck.Lines[0].Trim() -ne $RepositoryUrl) {
        Invoke-Git remote set-url origin $RepositoryUrl
    }

    Invoke-Git add --all
    & git diff --cached --quiet
    if ($LASTEXITCODE -gt 1) {
        throw "Git could not inspect staged changes."
    }
    if ($LASTEXITCODE -eq 1) {
        Invoke-Git commit -m $CommitMessage
    } else {
        Write-Host "No new file changes to commit."
    }

    Invoke-GitNetworkWithRetry -Description "GitHub fetch through $ProxyUrl" -Arguments @("fetch", "origin", "main")
    $remoteBranch = Get-GitOutput rev-parse --verify origin/main
    if ($remoteBranch.ExitCode -ne 0) {
        throw "The GitHub repository has no main branch. Create the repository on GitHub first, then run this script again."
    }

    $mergeBase = Get-GitOutput merge-base HEAD origin/main
    if ($mergeBase.ExitCode -ne 0) {
        # A newly created GitHub repository may contain only its generated README.
        # Preserve that history but deliberately keep this project's complete README.
        $remoteFiles = (Get-GitOutput ls-tree -r --name-only origin/main).Lines
        $bootstrapFiles = @("README.md", ".gitignore", "LICENSE", "LICENSE.md")
        $unexpectedFiles = @($remoteFiles | Where-Object { $_ -notin $bootstrapFiles })
        if ($unexpectedFiles.Count -gt 0) {
            throw "Remote main contains files this first-push script will not overwrite: $($unexpectedFiles -join ', ')"
        }

        Write-Host "Combining the GitHub initialization commit with the local project..."
        Invoke-Git merge --allow-unrelated-histories -X ours --no-edit origin/main
    } else {
        $behind = [int]((Get-GitOutput rev-list --count "HEAD..origin/main").Lines[0].Trim())
        if ($behind -gt 0) {
            Write-Host "Merging newer remote commits without rewriting history..."
            Invoke-Git merge --no-edit origin/main
        }
    }

    Invoke-GitNetworkWithRetry -Description "GitHub push through $ProxyUrl" -Arguments @("push", "-u", "origin", "main")
    Write-Host "Success. Open GitHub Actions and run 'Build iOS IPA'."
} finally {
    Pop-Location
}
