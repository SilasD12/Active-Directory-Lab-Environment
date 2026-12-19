# Lab Environment Overview

Design and configuration reference for the `company.local` (`COMPANY`) Active Directory lab.

## Organization Setup

`company.local` simulates a two-branch company organized under a top-level `CompanySites` OU:
- **Branch 1 (IT):** `Mike Smith`, `Silas Daley`, `Tom Brady` -> Global security group `SG_B1_IT` (pre-Windows 2000 name: `COMPANY\IT Employees`)
- **Branch 2 (Finance):** `George Brown`, `Joe Burrow`, `Mary Jane` -> Global security group `SG_B2_Finance`

> **Note on `.local`:** Microsoft recommends a routable domain name (like `ad.example.com`) for new production builds to avoid mDNS conflicts and simplify Microsoft Entra ID sync. Using `company.local` here mirrors common legacy on-premises domains you still run into at local offices; adding an Alternative UPN Suffix is the standard fix before syncing to Entra ID.

## OU Structure

```text
company.local
├── CompanySites
│   ├── Branch 1
│   │   ├── Computers
│   │   ├── Groups              # SG_B1_IT, DL-Share-IT-RW
│   │   └── Users               # Mike Smith, Silas Daley, Tom Brady
│   └── Branch 2
│       ├── Computers
│       ├── Groups              # SG_B2_Finance, DL-Share-Finance-RW
│       └── Users               # George Brown, Joe Burrow, Mary Jane
├── Servers                     # Member servers (FS-01)
├── Disabled Users              # Planned landing OU for offboarded accounts
└── Admin                       # Planned OU for dedicated adm.* accounts
```

Basic placement rules:
- Keep user accounts in their branch `Users` OU instead of the default `Users` container.
- Move domain-joined workstations into their branch `Computers` OU so computer GPOs apply cleanly.
- Keep member servers (`FS-01`) in `OU=Servers`, separate from Domain Controllers and workstations.
- Move offboarded users into `OU=Disabled Users` with secondary groups removed rather than deleting them right away.

## Naming Conventions

| Object | Pattern | Example |
| --- | --- | --- |
| Domain / NetBIOS | `company.local` / `COMPANY` | `COMPANY\DL-Share-IT-RW` |
| Domain Controller | `AD-#` | `AD-1` (`AD-1.company.local`) |
| Member File Server | `FS-##` | `FS-01` (`FS-01.company.local`) |
| Client Workstation | `LAB-PC` | `LAB-PC` (`LAB-PC.company.local`) |
| User Logon (`SamAccountName`) | `first.last` | `george.brown` |
| Global Role Group | `SG_B<Branch>_<Department>` | `SG_B1_IT`, `SG_B2_Finance` |
| Domain Local Resource Group | `DL-Share-<Share>-<Access>` | `DL-Share-IT-RW`, `DL-Share-Finance-RW` |
| Departmental Share | `\\FS-01\<Share>` | `\\FS-01\Finance` |

## File Share Permissions (AGDLP)

Departmental shares live on the member server `FS-01` rather than on the Domain Controller. Permissions follow **AGDLP** (**A**ccounts -> **G**lobal role groups -> **D**omain **L**ocal resource groups -> **P**ermissions):

| Global Role Group | Nested Into (Domain Local) | Share Path | Local Path (`FS-01`) | NTFS Permission |
| --- | --- | --- | --- | --- |
| `SG_B1_IT` | `DL-Share-IT-RW` | `\\FS-01\IT` | `C:\Shares\IT` | Modify |
| `SG_B2_Finance` | `DL-Share-Finance-RW` | `\\FS-01\Finance` | `C:\Shares\Finance` | Modify |

- **SMB share permissions:** `Authenticated Users: Change` and `Administrators: Full Control`.
- **NTFS permissions:** Inheritance disabled; only `BUILTIN\Administrators` (Full Control), `NT AUTHORITY\SYSTEM` (Full Control), and the department's `DL-Share-*-RW` group (Modify) have access.

## Lab Machines

| Machine | Role | OS | RAM | IP Address | Status |
| --- | --- | --- | --- | --- | --- |
| `AD-1` | AD DS, DNS, DHCP | Windows Server 2025 Standard Eval | 4 GB | `192.168.100.5` (static) | Running |
| `FS-01` | Member file server (SMB shares) | Windows Server 2025 Core Eval | 2-4 GB | `192.168.100.101` (static) | Running |
| `LAB-PC` | Domain client workstation | Windows 11 Eval | 4 GB | `192.168.100.6` (DHCP) | Running |
| `osTicket` | Help desk ticketing system | Debian 13 container (Incus) | 1 GB | `10.126.148.11` (routed) | Running |

For IP allocations, DHCP scope options, and routing between the lab network and `osTicket`, see [`network.md`](network.md).
