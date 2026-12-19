# Lab Walkthrough and Verification

Build notes, troubleshooting issues hit along the way, and verification screenshots from the `company.local` lab.

## Issues Encountered & Fixes

Real problems I ran into while standing up the lab and how I fixed them:
- **KVM/libvirt DHCP conflict blocking domain join:** `LAB-PC` failed to join `company.local` at first because the QEMU/KVM virtual network bridge still had its built-in DHCP enabled, conflicting with the DHCP server on `AD-1`. Disabling libvirt DHCP on that bridge fixed client leases and DNS assignment.
- **Wrong subnet IP on Domain Controller:** `AD-1` initially had an IP address outside the virtual bridge's subnet, which kept `LAB-PC` from reaching the domain until I moved `AD-1` to `192.168.100.5/24`.
- **`FS-01` domain join blocked after rename:** Windows Server Core (`FS-01`) wouldn't join the domain at first because the `Netlogon` service wasn't running and a hostname rename was still pending. Restarting `FS-01` completed the rename and let the domain join succeed.

---

## Active Directory Users, OUs, and Security Groups

Created `CompanySites` with `Branch 1` (IT) and `Branch 2` (Finance), each with `Computers`, `Groups`, and `Users` sub-OUs.

### Branch 1 — IT (`SG_B1_IT`)

**`CompanySites > Branch 1 > Groups`**
![Branch 1 Security Group SG_B1_IT](screenshots/core-ad/branch1-groups-sg-b1-it.jpg)

**`CompanySites > Branch 1 > Users`**
![Branch 1 Users](screenshots/core-ad/branch1-users.jpg)

**`SG_B1_IT` Group Membership**
![SG_B1_IT Members](screenshots/core-ad/branch1-sg-b1-it-members.png)

### Branch 2 — Finance (`SG_B2_Finance`)

**`CompanySites > Branch 2 > Groups`**
![Branch 2 Security Group SG_B2_Finance](screenshots/core-ad/branch2-groups-sg-b2-finance.jpg)

**`CompanySites > Branch 2 > Users`**
![Branch 2 Users](screenshots/core-ad/branch2-users.jpg)

**`SG_B2_Finance` Group Membership**
![SG_B2_Finance Members](screenshots/core-ad/branch2-sg-b2-finance-members.png)

---

## DNS and DHCP Verification

Configured AD-integrated forward lookup zones (`company.local` and `_msdcs.company.local`) and authorized DHCP scope `LAN-Clients` (`192.168.100.6 - 192.168.100.100`) on `AD-1`.

**`ipconfig /all` on `AD-1` (`192.168.100.5`)**
![ipconfig /all verification](screenshots/core-ad/verify-ipconfig-all.jpg)

**`nslookup company.local` returning `192.168.100.5`**
![nslookup company.local verification](screenshots/core-ad/verify-nslookup-company-local.png)

**DNS Manager — Forward Lookup Zones**
![DNS Forward Lookup Zones](screenshots/core-ad/dns-forward-lookup-zones.png)

**DHCP Scope (`Get-DhcpServerv4Scope`)**
![DHCP Scope](screenshots/core-ad/dhcp-scope.jpg)

**DHCP Scope Options (`003 Router`, `006 DNS Servers`, `015 DNS Domain Name`, `051 Lease`)**
![DHCP Scope Options](screenshots/core-ad/dhcp-scope-options.jpg)

**Active Client Lease (`192.168.100.6` assigned to `LAB-PC.company.local`)**
![DHCP Active Lease](screenshots/core-ad/dhcp-active-lease.jpg)

---

## Member File Server (`FS-01`) and File Share Permissions

Deployed Windows Server 2025 Core (`FS-01`, `192.168.100.101`) in `OU=Servers`, created Domain Local groups `DL-Share-IT-RW` and `DL-Share-Finance-RW`, nested the department Global groups into them, and published `\\FS-01\IT` and `\\FS-01\Finance` with least-privilege NTFS ACLs.

**`FS-01` Network Configuration (`Get-NetIPConfiguration`)**
![FS-01 Network Configuration](screenshots/core-ad/fs01-network-config.png)

**SMB Shares, Share Permissions, and NTFS ACLs (`Get-SmbShare`, `Get-SmbShareAccess`, `icacls`)**
![FS-01 SMB Shares and NTFS ACLs](screenshots/core-ad/fs01-shares-and-acls.png)

### Cross-Department Share Isolation Tests (`LAB-PC`)

**IT User (`SG_B1_IT`) — `\\FS-01\IT` Read/Write Allowed**
![IT User Allowed on IT Share](screenshots/core-ad/verify-share-it-user-it-allowed.jpg)

**IT User (`SG_B1_IT`) — `\\FS-01\Finance` Access Denied**
![IT User Denied on Finance Share](screenshots/core-ad/verify-share-it-user-finance-denied.jpg)

**Finance User (`SG_B2_Finance`) — `\\FS-01\Finance` Read/Write Allowed**
![Finance User Allowed on Finance Share](screenshots/core-ad/verify-share-finance-user-finance-allowed.jpg)

**Finance User (`SG_B2_Finance`) — `\\FS-01\IT` Access Denied**
![Finance User Denied on IT Share](screenshots/core-ad/verify-share-finance-user-it-denied.jpg)

---

## Group Policy (`Hide Control Panel`)

Linked `Hide Control Panel` to `CompanySites` for `Authenticated Users`, with an explicit **Deny** on **Apply group policy** for `SG_B1_IT` (`COMPANY\IT Employees`) so IT staff keep Control Panel access while other branch users are restricted.

**GPO Settings Report (`Prohibit access to Control Panel and PC settings` Enabled)**
![Hide Control Panel GPO Settings](screenshots/gpo/gpo-hide-control-panel-settings.jpg)

**GPO Scope (`CompanySites` Link & `Authenticated Users` Filtering)**
![Hide Control Panel GPO Scope](screenshots/gpo/gpo-hide-control-panel-scope.jpg)

**GPO Delegation (`SG_B1_IT` — Deny `Apply group policy`)**
![Hide Control Panel GPO Delegation Deny SG_B1_IT](screenshots/gpo/gpo-hide-control-panel-delegation-deny-it.jpg)

### Client Verification (`LAB-PC`)

**Finance User (`George Brown` / `SG_B2_Finance`) — Control Panel Blocked**
![George Brown Control Panel Blocked](screenshots/gpo/verify-gpo-george-brown-finance-blocked.jpg)

**IT User (`Mike Smith` / `SG_B1_IT`) — Control Panel Allowed**
![Mike Smith Control Panel Allowed](screenshots/gpo/verify-gpo-mike-smith-it-allowed.jpg)
