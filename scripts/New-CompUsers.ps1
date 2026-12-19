<#
.SYNOPSIS
    Creates Active Directory users from a CSV file for company.local (COMPANY).

.DESCRIPTION
    Reads new-hire records from a CSV file, checks that the target OU and security
    group exist, skips existing users, handles SamAccountName collisions, creates
    enabled accounts with ChangePasswordAtLogon set, assigns the department group,
    and writes a log file.

.EXAMPLE
    .\New-CompUsers.ps1 -CsvPath .\sample-data\new-hires.example.csv -WhatIf

.EXAMPLE
    .\New-CompUsers.ps1 -CsvPath .\sample-data\new-hires.example.csv
#>

#Requires -Modules ActiveDirectory

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [ValidateScript({ Test-Path $_ -PathType Leaf })]
    [string]$CsvPath,

    [string]$DomainDn = "DC=company,DC=local",

    [string]$UpnSuffix = "company.local",

    # Prompt securely at runtime if not supplied
    [SecureString]$TempPassword,

    [string]$LogPath = (Join-Path $PSScriptRoot ("onboarding-{0}.log" -f (Get-Date -Format "yyyyMMdd-HHmmss")))
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Write-Log {
    param(
        [string]$Message,
        [ValidateSet("INFO", "SKIP", "WARN", "ERROR", "SUCCESS")]
        [string]$Level = "INFO"
    )
    $entry = "[{0}] [{1}] {2}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Level, $Message
    Add-Content -Path $LogPath -Value $entry
    Write-Host $entry
}

function Test-AdOuExists {
    param([string]$DistinguishedName)
    try {
        $null = Get-ADOrganizationalUnit -Identity $DistinguishedName -ErrorAction Stop
        return $true
    }
    catch {
        return $false
    }
}

function Resolve-SamAccountName {
    param(
        [string]$FirstName,
        [string]$LastName
    )
    $cleanFirst = ($FirstName.ToLower() -replace '[^a-z0-9]', '')
    $cleanLast  = ($LastName.ToLower()  -replace '[^a-z0-9]', '')
    $baseSam    = "$cleanFirst.$cleanLast"

    if ($baseSam.Length -gt 20) {
        $baseSam = $baseSam.Substring(0, 20)
    }

    $candidate = $baseSam
    $suffix    = 2

    while (Get-ADUser -Filter "SamAccountName -eq '$candidate'" -ErrorAction SilentlyContinue) {
        $suffixStr = $suffix.ToString()
        $maxBase   = 20 - $suffixStr.Length
        $trimmed   = if ($baseSam.Length -gt $maxBase) { $baseSam.Substring(0, $maxBase) } else { $baseSam }
        $candidate = "$trimmed$suffixStr"
        $suffix++
    }

    return $candidate
}

Write-Log "Starting onboarding run using CSV: $CsvPath"
$rows = @(Import-Csv -Path $CsvPath)

if ($rows.Count -eq 0) {
    Write-Log "CSV file contains no user rows. Exiting." -Level WARN
    return
}

$requiredColumns = @("FirstName", "LastName", "Branch", "Department", "Group", "Title", "StartDate")
$actualColumns   = $rows[0].PSObject.Properties.Name
$missingColumns  = $requiredColumns | Where-Object { $_ -notin $actualColumns }

if ($missingColumns) {
    Write-Log ("CSV is missing required column(s): {0}" -f ($missingColumns -join ", ")) -Level ERROR
    throw "CSV validation failed."
}

if (-not $TempPassword -and -not $WhatIfPreference) {
    $TempPassword = Read-Host -Prompt "Enter temporary initial password for new accounts" -AsSecureString
}

$companySitesDn = "OU=CompanySites,$DomainDn"
$summary = [ordered]@{ Created = 0; Skipped = 0; Failed = 0 }

foreach ($row in $rows) {
    $first      = $row.FirstName.Trim()
    $last       = $row.LastName.Trim()
    $branch     = $row.Branch.Trim()
    $department = $row.Department.Trim()
    $group      = $row.Group.Trim()
    $title      = $row.Title.Trim()
    $startDate  = $row.StartDate.Trim()
    $fullName   = "$first $last"

    try {
        if ([string]::IsNullOrWhiteSpace($first) -or
            [string]::IsNullOrWhiteSpace($last) -or
            [string]::IsNullOrWhiteSpace($branch) -or
            [string]::IsNullOrWhiteSpace($group)) {
            Write-Log "Row missing required value(s) for '$fullName'. Skipping." -Level WARN
            $summary.Failed++
            continue
        }

        $targetOu = "OU=Users,OU=$branch,$companySitesDn"
        if (-not (Test-AdOuExists -DistinguishedName $targetOu)) {
            Write-Log "Target OU not found: '$targetOu' for '$fullName'." -Level ERROR
            $summary.Failed++
            continue
        }

        # Match either CN/Name (e.g. SG_B1_IT) or SamAccountName (e.g. IT Employees)
        $groupObj = Get-ADGroup -Filter "Name -eq '$group' -or SamAccountName -eq '$group'" -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $groupObj) {
            Write-Log "Target group not found: '$group' for '$fullName'." -Level ERROR
            $summary.Failed++
            continue
        }

        $existingUser = Get-ADUser -Filter "GivenName -eq '$first' -and Surname -eq '$last'" `
                                   -SearchBase $companySitesDn `
                                   -ErrorAction SilentlyContinue

        if ($existingUser) {
            Write-Log "User '$fullName' ($($existingUser.SamAccountName)) already exists. Skipping." -Level SKIP
            $summary.Skipped++
            continue
        }

        $sam = Resolve-SamAccountName -FirstName $first -LastName $last
        $upn = "$sam@$UpnSuffix"

        $userParams = @{
            Name                  = $fullName
            GivenName             = $first
            Surname               = $last
            DisplayName           = $fullName
            SamAccountName        = $sam
            UserPrincipalName     = $upn
            Title                 = $title
            Department            = $department
            Description           = "Onboarded $startDate"
            Path                  = $targetOu
            Enabled               = $true
            ChangePasswordAtLogon = $true
        }
        if ($TempPassword) {
            $userParams["AccountPassword"] = $TempPassword
        }

        if ($PSCmdlet.ShouldProcess("$fullName ($sam)", "Create AD user in '$targetOu' and add to '$($groupObj.Name)'")) {
            New-ADUser @userParams
            Add-ADGroupMember -Identity $groupObj -Members $sam
            Write-Log "Created '$fullName' ($sam) in '$targetOu' and added to '$($groupObj.Name)'." -Level SUCCESS
            $summary.Created++
        }
    }
    catch {
        Write-Log "Failed processing '$fullName': $($_.Exception.Message)" -Level ERROR
        $summary.Failed++
    }
}

Write-Log ("Run complete. Created: {0} | Skipped: {1} | Failed: {2} | Log: {3}" -f `
    $summary.Created, $summary.Skipped, $summary.Failed, $LogPath)
