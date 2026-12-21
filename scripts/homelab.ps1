$script:HomeRepoPath = "C:\Users\woute\Dropbox\Personal\Programming\UnixCode\_personal\Home"
$script:HomelabPath = Join-Path $script:HomeRepoPath "homelab"
$script:DefaultSecretsFolder = "apps-01\coolify"

function Get-HomeSecretsFolders {
    Get-ChildItem $script:HomelabPath -Filter secrets.env -Recurse -Depth 2 |
        ForEach-Object { $_.DirectoryName.Substring($script:HomelabPath.Length + 1) } |
        Sort-Object
}

function Edit-HomeSecrets {
    param(
        [string]$Folder = $script:DefaultSecretsFolder,
        [Alias("h")][switch]$Help
    )

    if ($Help -or $Folder -eq "--help") {
        Write-Host "Home repo: $script:HomeRepoPath"
        Get-HomeSecretsFolders | ForEach-Object {
            [pscustomobject]@{
                Command = if ($_ -eq $script:DefaultSecretsFolder) { "homesecrets" } else { "homesecrets $_" }
                Opens   = "homelab\$_\secrets.env"
            }
        } | Format-Table -AutoSize
        return
    }

    # sops finds .sops.yaml by walking up from the working directory, not from the file.
    Push-Location (Join-Path $script:HomelabPath $Folder)
    try { sops secrets.env } finally { Pop-Location }
}

Register-ArgumentCompleter -CommandName Edit-HomeSecrets -ParameterName Folder -ScriptBlock {
    param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)
    Get-HomeSecretsFolders | Where-Object { $_ -like "$wordToComplete*" } | ForEach-Object {
        [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_)
    }
}

Set-Alias homesecrets Edit-HomeSecrets

function Invoke-HomeDeploy {
    # -t: deploy.sh's Coolify [y/N] prompt auto-skips without a terminal.
    ssh -t -lroot lab-01.lan.sangu.be 'cd ~/Home && bash homelab/deploy.sh'
}

Set-Alias homedeploy Invoke-HomeDeploy
