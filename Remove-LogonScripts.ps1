#Requires -Modules ActiveDirectory

param(
    [Parameter(Mandatory=$true)]
    [string]$OUDistinguishedName,

    [switch]$WhatIfMode
)

$users = Get-ADUser -Filter * -SearchBase $OUDistinguishedName -Properties ScriptPath

if (-not $users) {
    Write-Warning "No users found in OU: $OUDistinguishedName"
    return
}

foreach ($user in $users) {
    if ([string]::IsNullOrEmpty($user.ScriptPath)) {
        Write-Host "$($user.SamAccountName): no logon script set, skipping" -ForegroundColor DarkGray
        continue
    }

    Write-Host "$($user.SamAccountName): removing logon script '$($user.ScriptPath)'" -ForegroundColor Yellow

    if ($WhatIfMode) {
        continue
    }

    Set-ADUser -Identity $user.DistinguishedName -ScriptPath $null
}

Write-Host "Done." -ForegroundColor Green
