# Import the upstream CatUserBot source into the independent Navvora repository.
# Run from a clean local clone of https://github.com/ben10brevis/navvora-userbot
# Requires Git for Windows and permission to push to the Navvora repository.

$ErrorActionPreference = "Stop"

function Invoke-Git {
    param([Parameter(ValueFromRemainingArguments = $true)][string[]]$GitArgs)
    & git @GitArgs
    if ($LASTEXITCODE -ne 0) {
        throw "Git command failed: git $($GitArgs -join ' ')"
    }
}

$root = (& git rev-parse --show-toplevel 2>$null)
if ($LASTEXITCODE -ne 0 -or -not $root) {
    throw "Run this script from inside a cloned Git repository."
}
Set-Location $root

$origin = (& git remote get-url origin 2>$null)
if ($LASTEXITCODE -ne 0 -or $origin -notmatch "github\.com[:/]ben10brevis/navvora-userbot(?:\.git)?$") {
    throw "The origin remote must point to ben10brevis/navvora-userbot."
}

$branch = (& git branch --show-current)
if ($branch -ne "main") {
    throw "Switch to the main branch before running this import."
}

$status = (& git status --porcelain)
if ($status) {
    throw "Working tree is not clean. Commit or stash your changes, then rerun."
}

$upstream = (& git remote get-url upstream 2>$null)
if ($LASTEXITCODE -eq 0 -and $upstream) {
    Invoke-Git remote set-url upstream https://github.com/TgCatUB/catuserbot.git
} else {
    Invoke-Git remote add upstream https://github.com/TgCatUB/catuserbot.git
}

Invoke-Git fetch upstream master

try {
    Invoke-Git merge --allow-unrelated-histories --no-commit --no-ff upstream/master

    # Keep Navvora's deployment-focused README rather than replacing it
    # with the upstream project's README.
    Invoke-Git checkout --ours -- README.md
    Invoke-Git add README.md

    # Remove upstream editor settings, stale CI workflows and an OS metadata file.
    Invoke-Git rm -r --ignore-unmatch .github/workflows .vscode userbot/sql_helper/DS_Store
    Invoke-Git add -A

    $unmerged = (& git diff --name-only --diff-filter=U)
    if ($unmerged) {
        throw "Unexpected merge conflicts remain: $($unmerged -join ', ')"
    }

    Invoke-Git commit -m "Import CatUserBot source into Navvora (AGPL-3.0)"
    Invoke-Git push origin main
    Write-Host "Source import pushed successfully. Review the GitHub Actions and deployment setup before deploying."
}
catch {
    & git merge --abort 2>$null
    throw
}
