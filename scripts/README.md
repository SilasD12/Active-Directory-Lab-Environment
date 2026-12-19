# PowerShell Scripts

PowerShell scripts for routine Active Directory help desk tasks in `company.local`. All three scripts require the `ActiveDirectory` module, support `-WhatIf` for dry runs, write local `.log` files (ignored by git), and never store passwords in code.

| Script | Purpose | Status |
| --- | --- | --- |
| [`New-CompUsers.ps1`](New-CompUsers.ps1) | Bulk-create new hires from CSV, place them in the right branch `Users` OU, assign department security groups, and force password change at first logon | Ready for lab verification |
| [`Disable-CompUser.ps1`](Disable-CompUser.ps1) | Disable a departing user, strip and log group memberships, randomize the password, record the ticket ID in `Description`, and move the account to `OU=Disabled Users` | Ready for lab verification |
| [`Reset-CompUserAccess.ps1`](Reset-CompUserAccess.ps1) | Check lockout/expiry status on a login ticket, unlock accounts, and reset passwords with forced change at next logon | Ready for lab verification |

## Quick examples

```powershell
# Preview onboarding from the sample CSV
.\New-CompUsers.ps1 -CsvPath .\sample-data\new-hires.example.csv -WhatIf

# Check why a user cannot sign in (read-only)
.\Reset-CompUserAccess.ps1 -SamAccountName george.brown

# Unlock an account and set a temporary password
.\Reset-CompUserAccess.ps1 -SamAccountName george.brown -Unlock -ResetPassword -TicketId INC-1002

# Offboard a user (dry run first)
.\Disable-CompUser.ps1 -SamAccountName daniel.ortiz -TicketId INC-1001 -WhatIf
```

Sample input data with fictional names lives in [`sample-data/new-hires.example.csv`](sample-data/new-hires.example.csv).
