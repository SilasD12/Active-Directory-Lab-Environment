# Phase 1: Foundation

## Goal
- Set up an Active Directory forest and domain (`company.local`) on a Windows Server 2025 Domain Controller (`AD-1`) with **AD DS**, **DNS**, and **DHCP** roles installed and configured.

## What I built
- **Domain Controller (`AD-1.company.local`)**: Configured with a static IP of `192.168.100.5/24` (gateway `192.168.100.1`), running AD DS, DNS, and DHCP.
- **OU Structure**: Created a top-level `CompanySites` OU containing `Branch 1` and `Branch 2` OUs, each structured with `Computers`, `Groups`, and `Users` sub-OUs.
- **Branch 1 (`IT`)**:
  - Security Group: `SG_B1_IT` in `CompanySites/Branch 1/Groups`
  - Users: `Mike Smith`, `Silas Daley`, and `Tom Brady` in `CompanySites/Branch 1/Users` (all added as members of `SG_B1_IT`).
- **Branch 2 (`Finance`)**:
  - Security Group: `SG_B2_Finance` in `CompanySites/Branch 2/Groups`
  - Users: `George Brown`, `Joe Burrow`, and `Mary Jane` in `CompanySites/Branch 2/Users` (all added as members of `SG_B2_Finance`).
- **DNS**: Configured Active Directory-integrated forward lookup zones for `company.local` and `_msdcs.company.local`.
- **DHCP**: Created and authorized the `LAN-Clients` IPv4 scope (`192.168.100.0/24`, range `192.168.100.6 – 192.168.100.100`, 8-day lease) with options `003 Router` (`192.168.100.1`), `006 DNS Servers` (`192.168.100.5`), and `015 DNS Domain Name` (`company.local`), actively leasing `192.168.100.6` to `LAB-PC.company.local`.

## Done-when check
- Verified static IP configuration (`192.168.100.5/24`), primary DNS suffix (`company.local`), and local DNS server assignment on `AD-1` using `ipconfig /all`:

![ipconfig /all verification](../docs/screenshots/phase1/verify-ipconfig-all.jpg)

- Verified DNS resolution for `company.local` returning `192.168.100.5` via `nslookup company.local`:

![nslookup company.local verification](../docs/screenshots/phase1/verify-nslookup-company-local.png)

## Problems I hit
- I had an issue with LAB-PC joining company.local due to an incorrectly configured network bridge in QEMU / KVM that had DHCP enabled within the virtual network. This conflicted with the DHCP server I setup on the DC. 
- The DC was using an incorrect IP address that wasn't in the network assigned by the same network bridge, which also resulted in the LAB-PC not being able to connect to the domain.
- The FS-01 Windows Server Core wouldn't join the domain at first since the Netlogon service wasn't running. Restarting the server fixed it (I also had to restart it to finish changing its name). 
## Evidence

### Active Directory: Branch 1 (`IT`)

**`CompanySites > Branch 1 > Groups` (`SG_B1_IT`)**
![Branch 1 Security Group SG_B1_IT](../docs/screenshots/phase1/branch1-groups-sg-b1-it.jpg)

**`CompanySites > Branch 1 > Users`**
![Branch 1 Users](../docs/screenshots/phase1/branch1-users.jpg)

**`SG_B1_IT` Group Membership**
![SG_B1_IT Members](../docs/screenshots/phase1/branch1-sg-b1-it-members.png)

### Active Directory: Branch 2 (`Finance`)

**`CompanySites > Branch 2 > Groups` (`SG_B2_Finance`)**
![Branch 2 Security Group SG_B2_Finance](../docs/screenshots/phase1/branch2-groups-sg-b2-finance.jpg)

**`CompanySites > Branch 2 > Users`**
![Branch 2 Users](../docs/screenshots/phase1/branch2-users.jpg)

**`SG_B2_Finance` Group Membership**
![SG_B2_Finance Members](../docs/screenshots/phase1/branch2-sg-b2-finance-members.png)

### DNS & DHCP Configuration

**DNS Manager — Forward Lookup Zones (`company.local` & `_msdcs.company.local`)**
![DNS Forward Lookup Zones](../docs/screenshots/phase1/dns-forward-lookup-zones.png)

**DHCP — IPv4 Scope (`Get-DhcpServerv4Scope`)**
![DHCP Scope](../docs/screenshots/phase1/dhcp-scope.jpg)

**DHCP — Scope Options (`Get-DhcpServerv4OptionValue`)**
![DHCP Scope Options](../docs/screenshots/phase1/dhcp-scope-options.jpg)

**DHCP — Active Client Lease (`Get-DhcpServerv4Lease` for `LAB-PC.company.local`)**
![DHCP Active Lease](../docs/screenshots/phase1/dhcp-active-lease.jpg)
