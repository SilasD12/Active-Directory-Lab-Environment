# Company design

> Reflects the deployed Phase 1 `company.local` (`COMP`) Active Directory environment and the modernized 2026 expansion plan across subsequent phases.

## The company

**COMP** (`company.local`) is a fictional multi-branch organization used to simulate an enterprise Windows Server Active Directory and hybrid cloud environment. The domain is organized by branch site under `CompanySites` (`Branch 1` and `Branch 2`), supporting branch-level departmental teams (IT and Finance) with dedicated OUs for `Computers`, `Groups`, and `Users`.

> **Design note on `company.local`:** Microsoft recommends against `.local` for greenfield deployments due to mDNS conflicts and non-routable UPNs. In this lab, `company.local` intentionally simulates a common legacy on-prem domain that is remediated in Phase 4 by adding a routable **Alternative UPN Suffix** prior to Microsoft Entra Cloud Sync.

The lab is a simulation, not a production environment. All names, users, and data are fictional.

## Branches and departments

| Branch / Department | OU Path | Users | Role Group (Global) | Current Members |
| --- | --- | --- | --- | --- |
| Branch 1 — IT | `OU=Branch 1,OU=CompanySites` | 3 | `SG_B1_IT` | `Mike Smith`, `Silas Daley`, `Tom Brady` |
| Branch 2 — Finance | `OU=Branch 2,OU=CompanySites` | 3 | `SG_B2_Finance` | `George Brown`, `Joe Burrow`, `Mary Jane` |

## OU structure

Current Phase 1 deployed structure plus planned operational OUs (`Admin`, `Servers`, `Disabled Users`) for Phases 2–3:

```text
company.local
├── Admin                       # (Phase 3) Dedicated adm.* accounts, PAW/admin groups, delegation
├── Disabled Users              # (Phase 2) Offboarding landing OU (accounts disabled, groups stripped)
├── Servers                     # (Phase 1b/3) Member servers (FS-01) — separate from DCs and workstations
└── CompanySites
    ├── Branch 1
    │   ├── Computers
    │   ├── Groups              # SG_B1_IT, DL-Share-IT-RW (Phase 1b)
    │   └── Users               # Mike Smith, Silas Daley, Tom Brady
    └── Branch 2
        ├── Computers
        ├── Groups              # SG_B2_Finance, DL-Share-Finance-RW (Phase 1b)
        └── Users               # George Brown, Joe Burrow, Mary Jane
```

Rules:

- Every user goes in the `Users` OU under their respective branch (`Branch 1` or `Branch 2`); never leave users in the default `CN=Users` container.
- Every workstation goes in the branch `Computers` OU at join time (`-OUPath`), never the default `CN=Computers` container.
- Member servers (`FS-01`) go in `OU=Servers` so server GPOs and Windows LAPS policies apply cleanly without affecting workstations or Domain Controllers.
- Administrative work uses dedicated `adm.<username>` accounts in `OU=Admin` (Phase 3) rather than daily-driver accounts or the built-in `Administrator`.
- Offboarded users are moved to `OU=Disabled Users` with group memberships stripped and sessions revoked (Phase 2).

## Naming conventions

| Object | Pattern | Example |
| --- | --- | --- |
| Domain / NetBIOS | `company.local` / `COMP` | `company.local` |
| Domain Controller | `AD-#` | `AD-1` (`AD-1.company.local`) |
| Member File Server | `FS-##` | `FS-01` (`FS-01.company.local`) |
| Client Workstation | `LAB-PC` / `COMP-WS-###` | `LAB-PC` (`LAB-PC.company.local`) |
| Admin Account | `adm.<first>.<last>` | `adm.silas.daley` |
| Global Role Group | `SG_B<Branch>_<Department>` | `SG_B1_IT`, `SG_B2_Finance` |
| Domain Local Resource Group | `DL-Share-<Share>-<Access>` | `DL-Share-Finance-RW`, `DL-Share-IT-RW` |
| Departmental Share | `\\FS-01\<Share>` (or DFS `\\company.local\Shares\<Share>`) | `\\FS-01\Finance` |

## Groups and permissions (AGDLP)

Departmental file shares live on the dedicated member file server **`FS-01`** rather than on `AD-1` (Domain Controllers should never host user file shares in production). Access follows **AGDLP** (**A**ccounts -> **G**lobal role groups -> **D**omain **L**ocal resource groups -> **P**ermissions):

| Global Role Group | Nested Into (Domain Local) | Target Resource (`FS-01`) | NTFS Permission |
| --- | --- | --- | --- |
| `SG_B1_IT` | `DL-Share-IT-RW` | `\\FS-01\IT` | Modify |
| `SG_B2_Finance` | `DL-Share-Finance-RW` | `\\FS-01\Finance` | Modify |

- **Share permissions:** `Authenticated Users` / `Change` (and `Administrators` / `Full Control`) at the SMB share level; **NTFS ACLs** enforce least-privilege access via the `DL-*` groups.
- **Personal files:** Rather than legacy `\\server\Home$` mapped drives, personal user data is targeted for **OneDrive Known Folder Move (KFM)** in Phase 4.

## Lab machines

| Machine | Role | OS | RAM | Network | Status |
| --- | --- | --- | --- | --- | --- |
| `AD-1` | AD DS, DNS, DHCP | Windows Server 2025 Standard Eval (x64) | 4 GB | `192.168.100.5` static | Deployed (Phase 1) |
| `LAB-PC` | Domain client workstation | Windows 11 Eval | 4 GB | `192.168.100.6` (DHCP lease) | Deployed (Phase 1) |
| `FS-01` | Member file server (SMB / AGDLP shares) | Windows Server 2025 Standard Eval (x64) | 2–4 GB | `192.168.100.101` static | Planned (Phase 1b) |
| `AD-2` *(optional)* | Secondary DC (AD DS, DNS replication) | Windows Server 2025 Core Eval (x64) | 2 GB | `192.168.100.102` static | Optional (RAM permitting) |
| `COMP-WS-002` | Provisioning / Autopilot / GPO test client | Windows 11 Eval | 4 GB | DHCP (`192.168.100.6 – .100`) | Planned (Phase 3–4) |
| `osTicket` | Ticketing (existing instance) | Debian 13 container | 1 GB | `10.126.148.11` (routed) | Existing |

## Network

| Item | Value |
| --- | --- |
| Lab subnet | `192.168.100.0/24` (`255.255.255.0`) |
| Default gateway | `192.168.100.1` (isolated virtual network host) |
| DHCP scope (`LAN-Clients`) | `192.168.100.6 – 192.168.100.100` (8-day lease) |
| DNS server | `192.168.100.5` (`AD-1.company.local`) |
| Domain | `company.local` / NetBIOS `COMP` |
| Active client lease | `192.168.100.6` (`LAB-PC.company.local`) |
| osTicket | `10.126.148.11`, routed via `192.168.100.1` |

Full IP plan, DHCP options, and isolation rules: [`network-plan.md`](network-plan.md).
