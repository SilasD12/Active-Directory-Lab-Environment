# Group Policy (GPO) Troubleshooting

Basic workflow for verifying whether a Group Policy applies on a Windows workstation (`LAB-PC`) and diagnosing why a setting did or did not take effect.

## 1. Refresh policy on the client
Run in Command Prompt or PowerShell on the affected workstation:
```cmd
gpupdate /force
```
Note: Some user policies (like restricting Control Panel) and computer startup policies require a sign-out/sign-in or reboot to apply completely.

## 2. Check applied GPOs (Resultant Set of Policy)
Quick text summary for the signed-in user and computer:
```cmd
gpresult /r
```
Detailed HTML report (includes winning settings and denied/filtered GPOs):
```cmd
gpresult /h C:\Temp\gpresult.html
```
Look under **Applied Group Policy Objects** and **The following GPOs were not applied because they were filtered out** (this section usually points straight to the cause).

## 3. Common reasons a GPO does not apply

1. **Wrong OU placement:**
   - User policies apply based on where the **user object** lives (for example, `CompanySites > Branch 2 > Users`).
   - Computer policies apply based on where the **computer object** lives (not the default `CN=Computers` container).
2. **Link disabled or GPO status disabled:**
   - Check in Group Policy Management (`gpmc.msc`) that the link is enabled on the parent OU and the relevant half (User or Computer Configuration) is enabled.
3. **Security filtering or explicit Deny:**
   - Check the **Scope** and **Delegation > Advanced** tabs.
   - Example in this lab: `Hide Control Panel` is linked to `CompanySites` for `Authenticated Users`, so it blocks `George Brown` (`SG_B2_Finance`), while `SG_B1_IT` has **Deny — Apply group policy** so `Mike Smith` still keeps Control Panel access.
4. **Group membership token not refreshed:**
   - If a user was just added to or removed from an exemption group, have them sign out and back in before running `gpupdate /force`.
5. **DNS or SYSVOL reachability issue:**
   - Verify the client can reach `\\company.local\SYSVOL` and resolves `company.local` via `192.168.100.5`.
