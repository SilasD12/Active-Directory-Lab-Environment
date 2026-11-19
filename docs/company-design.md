# Company design

> Reflects the deployed Phase 1 `company.local` (`COMP`) Active Directory environment and planned expansion across subsequent phases.

## The company

**COMP** (`company.local`) is a fictional multi-branch organization used to simulate an enterprise Windows Server Active Directory environment. The domain is organized by branch site under `CompanySites` (`Branch 1` and `Branch 2`), supporting branch-level departmental teams (IT and Finance) with dedicated OUs for `Computers`, `Groups`, and `Users`.

The lab is a simulation, not a production environment. All names, users, and data are fictional.

## Branches and departments

| Branch / Department | OU Path | Users | Security Group | Current Members |
| --- | --- | --- | --- | --- |
| Branch 1 — IT | `OU=Branch 1,OU=CompanySites` | 3 | `SG_B1_IT` | `Mike Smith`, `Silas Daley`, `Tom Brady` |
| Branch 2 — Finance | `OU=Branch 2,OU=CompanySites` | 3 | `SG_B2_Finance` | `George Brown`, `Joe Burrow`, `Mary Jane` |

## OU structure

```text
company.local
└── CompanySites
    ├── Branch 1
    │   ├── Computers
    │   ├── Groups          # SG_B1_IT
    │   └── Users           # Mike Smith, Silas Daley, Tom Brady
    └── Branch 2
        ├── Computers
        ├── Groups          # SG_B2_Finance
        └── Users           # George Brown, Joe Burrow, Mary Jane
```

Rules:

- Every user goes in the `Users` OU under their respective branch (`Branch 1` or `Branch 2`); never leave users in the default `CN=Users` container.
- Every computer goes in the branch `Computers` OU at join time (`-OUPath`), never the default `CN=Computers` container.
- Every user is placed in the security group corresponding to their branch and role (`SG_B1_IT` or `SG_B2_Finance`).
- Branch and department Group Policies link at the `CompanySites` or branch OUs (`Branch 1`, `Branch 2`).

## Naming conventions

| Object | Pattern | Example |
| --- | --- | --- |
| Domain / NetBIOS | `company.local` / `COMP` | `company.local` |
| Domain Controller | `AD-#` | `AD-1` (`AD-1.company.local`) |
| Client Workstation | `LAB-PC` / `COMP-WS-###` | `LAB-PC` (`LAB-PC.company.local`) |
| Kiosk | `COMP-KS-###` | `COMP-KS-001` |
| Member Server | `COMP-<role>##` | `COMP-FOG01` |
| Security Group | `SG_B<Branch>_<Department>` | `SG_B1_IT`, `SG_B2_Finance` |
| Share Permission Group | `DL-Share-<Share>-<Access>` | `DL-Share-Finance-RW` |
| Home folder | `\\AD-1\Home$\<username>` | `\\AD-1\Home$\silas.daley` |

## Groups and permissions

Users are assigned to branch/department security groups (`SG_B1_IT`, `SG_B2_Finance`), which control access to departmental resources and shares.

| Security group | OU Location | Members | Target Resource |
| --- | --- | --- | --- |
| `SG_B1_IT` | `CompanySites/Branch 1/Groups` | Branch 1 IT staff (`Mike Smith`, `Silas Daley`, `Tom Brady`) | `\\AD-1\IT` |
| `SG_B2_Finance` | `CompanySites/Branch 2/Groups` | Branch 2 Finance staff (`George Brown`, `Joe Burrow`, `Mary Jane`) | `\\AD-1\Finance` |

Share permissions: `Everyone` / `Full Control` at the share; NTFS does the enforcement. Share permissions are coarse and do not survive a file copy; NTFS is the real ACL.

## Lab machines

| Machine | Role | OS | RAM | Network |
| --- | --- | --- | --- | --- |
| `AD-1` | AD DS, DNS, DHCP, file shares | Windows Server 2025 Standard Eval (x64) | 4 GB | `192.168.100.5` static |
| `LAB-PC` | Domain client workstation | Windows 11 Eval | 4 GB | `192.168.100.6` (DHCP lease) |
| `COMP-FOG01` | FOG Project PXE imaging (Phase 3) | Debian 13 | 2 GB | `192.168.100.7` static/reserved |
| `COMP-KS-001` | Kiosk test client (Phase 4) | Windows 11 Eval | 4 GB | DHCP (`192.168.100.6 – .100`) |
| `osTicket` | Ticketing (existing instance) | Debian 13 container | 1 GB | `10.126.148.11` (routed) |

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
