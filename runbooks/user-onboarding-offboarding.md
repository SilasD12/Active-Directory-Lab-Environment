# User Onboarding and Offboarding

Standard checklist for creating new employee accounts and disabling departing accounts in `company.local`.

## Onboarding a new user

### Required ticket details
- Full name, branch (`Branch 1` or `Branch 2`), department (`IT` or `Finance`), job title, and start date.

### Steps (ADUC)
1. Navigate to `CompanySites > <Branch> > Users` (do not create users in the default `Users` container).
2. Create the user account with `first.last` logon name (`<sam>@company.local`).
3. Set a temporary password and leave **User must change password at next logon** checked.
4. Fill in **Job Title**, **Department**, and **Description** (`Onboarded YYYY-MM-DD`).
5. Under **Member Of**, add the user to their branch role group (`SG_B1_IT` or `SG_B2_Finance`). Departmental file share access (`\\FS-01\IT` or `\\FS-01\Finance`) is granted through AGDLP nesting automatically.

### Steps (PowerShell — bulk or single CSV)
```powershell
# Dry run first
.\scripts\New-CompUsers.ps1 -CsvPath .\scripts\sample-data\new-hires.example.csv -WhatIf

# Run for real (prompts for temporary password)
.\scripts\New-CompUsers.ps1 -CsvPath .\scripts\sample-data\new-hires.example.csv
```

### Quick check
- Confirm the user sits in the right branch `Users` OU and belongs to the expected role group.
- Confirm the user can sign in on `LAB-PC`, change their temporary password, and open only their department share on `\\FS-01`.

---

## Offboarding a user

Perform only after an approved HR/manager termination ticket is received.

### Steps (ADUC)
1. Open the user's **Member Of** tab, record all non-default groups in the ticket, and remove them (leave `Domain Users` as primary group).
2. Reset the password to a random complex string (do not save or share it).
3. Disable the account (**Right-click > Disable Account**).
4. Update **Description** with the date, ticket ID, and removed groups (example: `Disabled 2026-12-19 | Ticket: INC-1001 | Removed groups: SG_B2_Finance`).
5. Move the account to `OU=Disabled Users,DC=company,DC=local`.

### Steps (PowerShell)
```powershell
# Dry run first
.\scripts\Disable-CompUser.ps1 -SamAccountName daniel.ortiz -TicketId INC-1001 -WhatIf

# Run offboarding
.\scripts\Disable-CompUser.ps1 -SamAccountName daniel.ortiz -TicketId INC-1001
```

### Note on deleting vs. disabling
Keep disabled accounts in `OU=Disabled Users` during the retention window rather than deleting them immediately. This preserves audit trails and makes it easy to reference previous group memberships or recover access if needed.
