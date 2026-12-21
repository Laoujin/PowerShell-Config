$script:HomelabPath = "C:\Users\woute\Dropbox\Personal\Programming\UnixCode\_personal\Home\homelab"

function Edit-HomeSecrets {
    param([string]$Folder = "apps-01\coolify")

    # sops finds .sops.yaml by walking up from the working directory, not from the file.
    Push-Location (Join-Path $script:HomelabPath $Folder)
    try { sops secrets.env } finally { Pop-Location }
}

Register-ArgumentCompleter -CommandName Edit-HomeSecrets -ParameterName Folder -ScriptBlock {
    param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)
    Get-ChildItem $script:HomelabPath -Filter secrets.env -Recurse -Depth 2 |
        ForEach-Object { $_.DirectoryName.Substring($script:HomelabPath.Length + 1) } |
        Where-Object { $_ -like "$wordToComplete*" } | Sort-Object | ForEach-Object {
            [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_)
        }
}

Set-Alias homesecrets Edit-HomeSecrets
