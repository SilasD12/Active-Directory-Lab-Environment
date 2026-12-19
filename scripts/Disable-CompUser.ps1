<#
.SYNOPSIS
    Offboards an Active Directory user in company.local (COMPANY).

.DESCRIPTION
    Disables the target account, removes and logs all non-default group memberships,
    randomizes the password, updates the account Description with the ticket number
    and date, moves the object to OU=Disabled Users, and writes a log file.

.EXAMPLE
    .\Disable-CompUser.ps1 -SamAccountName daniel.ortiz -TicketId INC-1001 -WhatIf

.EXAMPLE
    .\Disable-CompUser.ps1 -SamAccountName daniel.ortiz -TicketId INC-1001
#>

#Requires -Modules ActiveDirectory

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [string]$SamAccountName,

    [Parameter(Mandatory = $true)]
    [string]$TicketId,

    [string]$DisabledOu = "OU=Disabled Users,DC=company,DC=local",

    [string]$LogPath = (Join-Path $PSScriptRoot ("offboarding-{0}-{1}.log" -f $SamAccountName, (Get-Date -Format "yyyyMMdd-HHmmss")))
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Write-Log {
    param(
        [string]$Message,
        [ValidateSet("INFO", "WARN", "ERROR", "SUCCESS")]
        [string]$Level = "INFO"
    )
    $entry = "[{0}] [{1}] {2}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Level, $Message
    Add-Content -Path $LogPath -Value $entry
    Write-Host $entry
}

function New-RandomPassword {
    param([int]$Length = 24)
    $chars = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789!@#$%^&*()-_=+"
    $bytes = New-Object byte[] $Length
    $rng   = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try {
        $rng.GetBytes($bytes)
    }
    finally {
        $rng.Dispose()
    }

    $passwordPlain = -join ($bytes | ForEach-Object { $chars[$_ % $chars.Length] })
    return ConvertTo-SecureString -String $passwordPlain -AsPlainText -Force
}

Write-Log "Starting offboarding for '$SamAccountName' (Ticket: $TicketId)"

$user = Get-ADUser -Identity $SamAccountName -Properties MemberOf, Description, Enabled -ErrorAction SilentlyContinue
if (-not $user) {
    Write-Log "User '$SamAccountName' not found in Active Directory." -Level ERROR
    throw "User not found: $SamAccountName"
}

try {
    $null = Get-ADOrganizationalUnit -Identity $DisabledOu -ErrorAction Stop
}
catch {
    Write-Log "Target OU not found: '$DisabledOu'. Create it first." -Level ERROR
    throw "Disabled Users OU not found: $DisabledOu"
}

Write-Log "Found user: $($user.Name) | Current DN: $($user.DistinguishedName) | Enabled: $($user.Enabled)"

# Domain Users is the PrimaryGroup, so MemberOf only includes secondary groups
$removedGroups = @()

foreach ($groupDn in @($user.MemberOf)) {
    $groupObj = Get-ADGroup -Identity $groupDn
    if ($PSCmdlet.ShouldProcess($groupObj.Name, "Remove '$SamAccountName' from group")) {
        Remove-ADGroupMember -Identity $groupObj -Members $user -Confirm:$false
        $removedGroups += $groupObj.Name
        Write-Log "Removed '$SamAccountName' from group '$($groupObj.Name)'." -Level INFO
    }
    else {
        $removedGroups += $groupObj.Name
    }
}

$removedSummary = if ($removedGroups.Count -gt 0) { $removedGroups -join ", " } else { "None" }

if ($PSCmdlet.ShouldProcess($SamAccountName, "Reset password to a random 24-character string")) {
    $randomPwd = New-RandomPassword
    Set-ADAccountPassword -Identity $user -Reset -NewPassword $randomPwd
    Write-Log "Password randomized for '$SamAccountName'." -Level INFO
}

if ($PSCmdlet.ShouldProcess($SamAccountName, "Disable AD account")) {
    Disable-ADAccount -Identity $user
    Write-Log "Account '$SamAccountName' disabled." -Level INFO
}

$today = Get-Date -Format "yyyy-MM-dd"
$newDescription = "Disabled $today | Ticket: $TicketId | Removed groups: $removedSummary"

if ($PSCmdlet.ShouldProcess($SamAccountName, "Set Description to '$newDescription'")) {
    Set-ADUser -Identity $user -Description $newDescription
    Write-Log "Updated Description: $newDescription" -Level INFO
}

if ($user.DistinguishedName -notlike "*,$DisabledOu") {
    if ($PSCmdlet.ShouldProcess($user.DistinguishedName, "Move user to '$DisabledOu'")) {
        Move-ADObject -Identity $user.DistinguishedName -TargetPath $DisabledOu
        Write-Log "Moved '$SamAccountName' to '$DisabledOu'." -Level INFO
    }
}
else {
    Write-Log "User '$SamAccountName' is already in '$DisabledOu'." -Level INFO
}

Write-Log "Offboarding complete for '$SamAccountName'. Log saved to: $LogPath" -Level SUCCESS
