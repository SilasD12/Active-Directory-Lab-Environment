# Domain Joins and Broken Trust Relationships

Procedure for joining Windows 10/11 workstations to `company.local`, placing computer objects in the right OU, and fixing domain trust errors.

## Joining a workstation to `company.local`

### 1. Check IP, DHCP, and DNS first
Most failed domain joins are DNS problems. On the workstation, run:
```cmd
ipconfig /all
nslookup company.local
```
Verify:
- IP address is in `192.168.100.6 – 192.168.100.100` (from `AD-1` DHCP scope `LAN-Clients`).
- DNS Server is **`192.168.100.5` only** (no home router or public DNS like `8.8.8.8`).
- `nslookup company.local` returns `192.168.100.5`.

### 2. Join the domain and place in the right OU
**PowerShell (preferred — joins directly into the branch Computers OU):**
```powershell
Add-Computer -DomainName "company.local" `
             -OUPath "OU=Computers,OU=Branch 1,OU=CompanySites,DC=company,DC=local" `
             -Credential (Get-Credential) `
             -Restart
```

**GUI alternative:**
1. Open **Settings > System > About > Domain or workgroup** (`sysdm.cpl`) > **Change** > enter `company.local` and authenticate with domain credentials > restart.
2. In ADUC on `AD-1`, move the new computer object out of the default `Computers` container into `CompanySites > <Branch> > Computers` so computer GPOs apply cleanly.

### 3. Verify after reboot
- Confirm the user can sign in with `COMPANY\<username>` or `<username>@company.local`.
- Check time sync (`w32tm /query /status`); Kerberos fails if clock skew exceeds 5 minutes.
- If a newly joined server or workstation refuses to authenticate right after a rename, confirm the **Netlogon** service is running (`Get-Service Netlogon`) and reboot once to finish the rename.

---

## Fixing "The trust relationship between this workstation and the primary domain failed"

This error happens when a workstation's computer account password falls out of sync with AD (for example, after a VM snapshot rollback or long offline period).

1. Sign in with a **local administrator** account (`.\Administrator` or LAPS local admin).
2. Test and repair the secure channel in an elevated PowerShell prompt:
   ```powershell
   Test-ComputerSecureChannel -Verbose
   Test-ComputerSecureChannel -Repair -Credential (Get-Credential COMPANY\Administrator)
   ```
3. If `-Repair` succeeds (`True`), reboot and test a normal domain user login.
4. If `-Repair` fails, check network/DNS connectivity to `AD-1`, or drop to a workgroup, reboot, reset the computer object in ADUC, and rejoin the domain.
