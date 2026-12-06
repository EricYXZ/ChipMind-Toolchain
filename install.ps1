# Download and run the authenticated ChipMind Agent installer.
& {
    $ErrorActionPreference = 'Stop'
    if (-not (Get-Command gh -CommandType Application -ErrorAction SilentlyContinue)) {
        throw 'Install GitHub CLI (https://cli.github.com/) and run gh auth login with a ChipMind collaborator account.'
    }
    $installer = gh api --hostname github.com -H 'Accept: application/vnd.github.raw+json' 'repos/EricYXZ/ChipMind-Agent/contents/install.ps1?ref=main'
    if ($LASTEXITCODE -ne 0) {
        throw 'Could not fetch the installer. Run gh auth login --hostname github.com with a ChipMind collaborator account.'
    }
    & ([scriptblock]::Create(($installer -join "`n")))
}
