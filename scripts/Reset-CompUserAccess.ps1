<#
.SYNOPSIS
    Checks account lockout/expiry status, unlocks accounts, and resets passwords in company.local.

.DESCRIPTION
    Tier 1 help desk utility for common Active Directory login tickets. Displays
    account status (Enabled, LockedOut, PasswordExpired, BadLogonCount, LastLogonDate,
    group memberships) and optionally unlocks the account and/or sets a temporary
    password with ChangePasswordAtLogon enabled.

.EXAMPLE
    .\Reset-CompUserAccess.ps1 -SamAccountName george.brown

.EXAMPLE
    .\Reset-CompUserAccess.ps1 -SamAccountName george.brown -Unlock -TicketId INC-1002

.EXAMPLE
    .\Reset-CompUserAccess.ps1 -SamAccountName george.brown -Unlock -ResetPassword -TicketId INC-1003 -WhatIf
#>

#Requires -Modules ActiveDirectory

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [string]$SamAccountName,

    [switch]$Unlock,

    [switch]$ResetPassword,

    [string]$TicketId,

    [SecureString]$TempPassword,

    [string]$LogPath = (Join-Path $PSScriptRoot ("access-support-{0}.log" -f (Get-Date -Format "yyyyMMdd")))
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

if (($Unlock -or $ResetPassword) -and [string]::IsNullOrWhiteSpace($TicketId)) {
    throw "Provide -TicketId when unlocking an account or resetting a password."
}

$props = @(
    "DisplayName", "Enabled", "LockedOut", "AccountLockoutTime",
    "PasswordExpired", "PasswordLastSet", "BadLogonCount",
    "LastBadPasswordAttempt", "LastLogonDate", "AccountExpirationDate", "MemberOf"
)

$user = Get-ADUser -Identity $SamAccountName -Properties $props -ErrorAction SilentlyContinue
if (-not $user) {
    Write-Log "User '$SamAccountName' not found." -Level ERROR
    throw "User not found: $SamAccountName"
}

$groups = @(foreach ($dn in @($user.MemberOf)) { (Get-ADGroup -Identity $dn).Name })

# Print a concise status summary before making any changes
[PSCustomObject]@{
    SamAccountName         = $user.SamAccountName
    DisplayName            = $user.DisplayName
    Enabled                = $user.Enabled
    LockedOut              = $user.LockedOut
    AccountLockoutTime     = $user.AccountLockoutTime
    PasswordExpired        = $user.PasswordExpired
    PasswordLastSet        = $user.PasswordLastSet
    BadLogonCount          = $user.BadLogonCount
    LastBadPasswordAttempt = $user.LastBadPasswordAttempt
    LastLogonDate          = $user.LastLogonDate
    AccountExpirationDate  = $user.AccountExpirationDate
    Groups                 = ($groups -join ", ")
} | Format-List

if (-not $Unlock -and -not $ResetPassword) {
    return
}

if (-not $user.Enabled) {
    Write-Log "Account '$SamAccountName' is disabled. Confirm HR/ticket approval before re-enabling." -Level WARN
}

if ($Unlock) {
    if ($user.LockedOut) {
        if ($PSCmdlet.ShouldProcess($SamAccountName, "Unlock AD account (Ticket: $TicketId)")) {
            Unlock-ADAccount -Identity $user
            Write-Log "Unlocked '$SamAccountName' (Ticket: $TicketId)." -Level SUCCESS
        }
    }
    else {
        Write-Log "Account '$SamAccountName' is not currently locked out." -Level INFO
    }
}

if ($ResetPassword) {
    if (-not $TempPassword -and -not $WhatIfPreference) {
        $TempPassword = Read-Host -Prompt "Enter temporary password for $SamAccountName" -AsSecureString
    }

    if ($PSCmdlet.ShouldProcess($SamAccountName, "Reset password and require change at next logon (Ticket: $TicketId)")) {
        Set-ADAccountPassword -Identity $user -Reset -NewPassword $TempPassword
        Set-ADUser -Identity $user -ChangePasswordAtLogon $true
        Write-Log "Reset password for '$SamAccountName' with ChangePasswordAtLogon enabled (Ticket: $TicketId)." -Level SUCCESS
    }
}
