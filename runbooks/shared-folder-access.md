# Shared Folder and Mapped Drive Access

Troubleshooting guide for `Access is denied` errors or missing departmental network shares on `FS-01` (`\\FS-01\IT`, `\\FS-01\Finance`).

## How permissions are structured in this lab

Access follows **AGDLP**:
- User accounts belong to a **Global** role group (`SG_B1_IT` or `SG_B2_Finance`).
- Global groups are nested inside a **Domain Local** resource group (`DL-Share-IT-RW` or `DL-Share-Finance-RW`).
- NTFS Modify permissions on `FS-01` (`C:\Shares\IT`, `C:\Shares\Finance`) are granted to the Domain Local group.
- SMB share permissions allow `Authenticated Users: Change`, so NTFS ACLs control actual access.

## Troubleshooting steps

### 1. Confirm network reachability to `FS-01`
From the user's workstation (`LAB-PC`):
```powershell
Test-NetConnection FS-01 -Port 445
```
If name resolution fails, check DNS with `ipconfig /all` and `nslookup fs-01.company.local`. Clients must point only to `192.168.100.5` (`AD-1`).

### 2. Check the user's active security token
On the user's workstation, check which groups are in their current logon session:
```cmd
whoami /groups
```
**Common catch:** If the user was just added to `SG_B1_IT` or `SG_B2_Finance`, their current Kerberos token will not include the new group until they **sign out and sign back in** (or run `klist purge` and reconnect).

### 3. Verify group nesting in Active Directory
On `AD-1`, verify both levels of the chain:
```powershell
Get-ADPrincipalGroupMembership -Identity george.brown | Select-Object Name
Get-ADGroupMember -Identity DL-Share-Finance-RW | Select-Object Name, ObjectClass
```

### 4. Check SMB share and NTFS permissions on `FS-01`
```powershell
Get-SmbShareAccess -Name Finance
icacls C:\Shares\Finance
```
Look for missing Domain Local entries or an explicit `Deny` ACE (explicit Deny overrides Allow). Remember that effective access is the **most restrictive** combination of Share permissions and NTFS permissions.

### 5. Map a drive manually (if needed for testing or quick fix)
```cmd
net use F: \\FS-01\Finance /persistent:yes
```
To clear cached bad credentials for a share before retrying:
```cmd
net use \\FS-01\Finance /delete
```
