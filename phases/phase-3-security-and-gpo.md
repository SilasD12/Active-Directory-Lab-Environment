# Phase 3: Security hardening and Group Policy

## Goal
- Establish a 2026 enterprise Active Directory security baseline and standardized Group Policy architecture on `AD-1`, `FS-01`, and Windows 11 clients:
  - **Windows LAPS:** Configure native Windows LAPS (Windows Server 2025 / Windows 11) with password encryption backed up to Active Directory and delegated read permissions.
  - **Privilege separation (tiering):** Create dedicated `adm.<username>` accounts in `OU=Admin`, add privileged accounts to **Protected Users**, and delegate help-desk tasks (password resets, computer joins) at the OU level rather than granting Domain Admin.
  - **Core AD hygiene:** Enable **AD Recycle Bin**, verify **SMB signing**, and configure **BitLocker** recovery key escrow to AD.
  - **GPO standardization:** Apply scoped GPOs (Microsoft Security Baseline subsets, mapped departmental drives pointing to `\\FS-01\<Share>`, Windows Firewall, password/lockout policy, audit logging) and export HTML GPO reports to `gpo/reports/`.

## What I built
<!-- Document implemented security controls and GPOs here -->

## Done-when check
- [ ] `Get-LapsADPassword` retrieves an encrypted, rotated local administrator password for `LAB-PC`.
- [ ] Standard user `silas.daley` has no admin rights; `adm.silas.daley` performs delegated OU administration.
- [ ] AD Recycle Bin is enabled and tested by recovering a deleted test user.
- [ ] `gpresult /h` on `LAB-PC` confirms expected GPOs apply cleanly; HTML reports are committed in `gpo/reports/` and indexed in [`gpo/README.md`](../gpo/README.md).

## Problems I hit
<!-- Document real issues and fixes here -->

## Evidence
<!-- Add screenshots/logs from docs/screenshots/phase3/ here -->
