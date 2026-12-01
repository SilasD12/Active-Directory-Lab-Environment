# Phase 3: Security hardening and Group Policy

## Goal
- Establish a 2026 enterprise Active Directory security baseline and standardized Group Policy architecture on `AD-1`, `FS-01`, and Windows 11 clients:
  - **Windows LAPS:** Configure native Windows LAPS (Windows Server 2025 / Windows 11) with password encryption backed up to Active Directory and delegated read permissions.
  - **Privilege separation (tiering):** Create dedicated `adm.<username>` accounts in `OU=Admin`, add privileged accounts to **Protected Users**, and delegate help-desk tasks (password resets, computer joins) at the OU level rather than granting Domain Admin.
  - **Core AD hygiene:** Enable **AD Recycle Bin**, verify **SMB signing**, and configure **BitLocker** recovery key escrow to AD.
  - **GPO standardization:** Apply scoped GPOs (Microsoft Security Baseline subsets, mapped departmental drives pointing to `\\FS-01\<Share>`, Windows Firewall, password/lockout policy, audit logging) and export HTML GPO reports to `gpo/reports/`.

## What I built
- **GPO: `Hide Control Panel` (`{B589314E-DFED-4228-8FC6-B7FAB41DC9DB}`)** — Created and enabled under `company.local` (Owner: `COMPANY\Domain Admins`, indexed in [`gpo/README.md`](../gpo/README.md)):
  - **Policy setting:** `User Configuration > Policies > Administrative Templates > Control Panel > Prohibit access to Control Panel and PC settings` set to **Enabled** (no Computer Configuration settings defined).
  - **Scope & link:** Linked to `CompanySites` (`company.local/CompanySites`, `Link Enabled: Yes`, `Enforced: No`), applying downward to both `Branch 1` and `Branch 2` user OUs.
  - **Security filtering & IT exemption:** Security filtering targets `Authenticated Users`. On the **Delegation** / **Security Settings** tab, `SG_B1_IT` (`COMPANY\IT Employees`) is explicitly configured with **Deny** on **Apply group policy** (`Custom` permission) so IT staff retain Control Panel access while non-IT users remain restricted.

## Done-when check
- [ ] `Get-LapsADPassword` retrieves an encrypted, rotated local administrator password for `LAB-PC`.
- [ ] Standard user `silas.daley` has no admin rights; `adm.silas.daley` performs delegated OU administration.
- [ ] AD Recycle Bin is enabled and tested by recovering a deleted test user.
- [ ] `gpresult /h` on `LAB-PC` confirms expected GPOs apply cleanly; HTML reports are committed in `gpo/reports/` and indexed in [`gpo/README.md`](../gpo/README.md).
- [x] `Hide Control Panel` GPO linked to `CompanySites`, scoped with an `Apply group policy: Deny` exception for `SG_B1_IT`, and verified with Finance (`George Brown`, blocked) vs. IT (`Mike Smith`, allowed) logins.

## Problems I hit
<!-- Document real issues and fixes here -->

## Evidence

### GPO Configuration: `Hide Control Panel`

**GPO Settings Report (`Prohibit access to Control Panel and PC settings` Enabled)**
![Hide Control Panel GPO Settings](../docs/screenshots/phase3/gpo-hide-control-panel-settings.jpg)

**GPO Scope (`CompanySites` Link & `Authenticated Users` Security Filtering)**
![Hide Control Panel GPO Scope](../docs/screenshots/phase3/gpo-hide-control-panel-scope.jpg)

**GPO Delegation & Security Settings (`SG_B1_IT` — Deny `Apply group policy`)**
![Hide Control Panel GPO Delegation Deny SG_B1_IT](../docs/screenshots/phase3/gpo-hide-control-panel-delegation-deny-it.jpg)

### Client Verification

**Finance User (`George Brown` / `SG_B2_Finance`) — Access Blocked**
![George Brown Control Panel Blocked](../docs/screenshots/phase3/verify-gpo-george-brown-finance-blocked.jpg)

**IT User (`Mike Smith` / `SG_B1_IT`) — Access Allowed**
![Mike Smith Control Panel Allowed](../docs/screenshots/phase3/verify-gpo-mike-smith-it-allowed.jpg)
