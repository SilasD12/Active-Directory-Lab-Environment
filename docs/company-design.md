# Company design

> First pass — the target design for the Phase 1 build. The lab host is still open; everything below is what the environment should look like once it is chosen.

## The company

**Lowcountry Fabrication LLC** is a fictional 20-person metal fabrication shop in Ladson, South Carolina. It cuts, bends, welds, and finishes steel and aluminum parts for local manufacturers. IT supports three groups: office staff on Microsoft 365, engineers who need a protected file share and CAD files, and a shop floor with shared kiosks and label printers.

The lab is a simulation, not a production environment. All names, users, and data are fictional.

## Departments

| Department | OU | Users | What they do | IT needs |
| --- | --- | --- | --- | --- |
| Office | `OU=Office` | 6 | HR, accounting, payroll, reception | Microsoft 365, printers, file share, line-of-business app |
| Engineering | `OU=Engineering` | 6 | Mechanical/manufacturing engineering, CAD, quality | Protected Engineering share, CAD files, larger monitors, Microsoft 365 |
| Shop Floor | `OU=ShopFloor` | 8 | Welders, CNC/press brake operators, fabrication, maintenance | Shared kiosk, label printer, hardware support, no email on the kiosk |

## OU structure

```text
LCF
├── Users
│   ├── Office
│   ├── Engineering
│   ├── ShopFloor
│   └── Disabled          # offboarded users land here before deletion
├── Computers
│   ├── Workstations
│   ├── Kiosks
│   └── Servers
└── Groups
```

Rules:

- Every user goes in the OU for their department; never leave users in `CN=Users`.
- Every computer goes in `Workstations` or `Kiosks` at join time (`-OUPath`), never `CN=Computers`.
- Disabled users are moved to `Disabled`, stripped of groups, and kept for 30 days.
- Department policies link at the department OU; computer policies link at `Workstations` and `Kiosks`.

## Naming conventions

| Object | Pattern | Example |
| --- | --- | --- |
| User (SAM/UPN) | `first.last` / `first.last@lcf.local` | `maya.chen` |
| Workstation | `LCF-WS-###` | `LCF-WS-001` |
| Kiosk | `LCF-KS-###` | `LCF-KS-001` |
| Server | `LCF-<role>##` | `LCF-DC01`, `LCF-FOG01` |
| Global group | `GG-<Department>` | `GG-Engineering` |
| Domain local group | `DL-Share-<Share>-<Access>` | `DL-Share-Engineering-RW` |
| Home folder | `\\LCF-DC01\Home$\<username>` | `\\LCF-DC01\Home$\maya.chen` |

## Groups and permissions (AGDLP)

Accounts go in global groups; global groups go in domain local groups; domain local groups get the permission.

| Global group | Members | Domain local group | Permission | Resource |
| --- | --- | --- | --- | --- |
| `GG-Office` | Office users | `DL-Share-Office-RW` | Modify | `\\LCF-DC01\Office` |
| `GG-Engineering` | Engineering users | `DL-Share-Engineering-RW` | Modify | `\\LCF-DC01\Engineering` |
| `GG-ShopFloor` | Shop Floor users | `DL-Share-ShopFloor-RW` | Modify | `\\LCF-DC01\ShopFloor` |
| `GG-AllStaff` | Everyone | `DL-Share-Company-RO` | Read | `\\LCF-DC01\Company` |

Share permissions: `Everyone` / `Full Control` at the share; NTFS does the enforcement. Be ready to explain why — share permissions are coarse and do not survive a file copy; NTFS is the real ACL.

## Lab machines

| Machine | Role | OS | RAM | Network |
| --- | --- | --- | --- | --- |
| `LCF-DC01` | AD DS, DNS, DHCP, file shares, print server | Windows Server 2025 eval (x64) | 4 GB | `192.168.100.5` static |
| `LCF-FOG01` | FOG Project PXE imaging | Debian 13 | 2 GB | `192.168.100.6` static |
| `LCF-WS-001` | Standard user workstation | Windows 11 eval | 4 GB | DHCP reservation `.110` |
| `LCF-KS-001` | Shop-floor kiosk; run only when testing | Windows 11 eval | 4 GB | DHCP reservation `.111` |
| `osTicket` | Ticketing (existing instance) | Debian 13 container | 1 GB | `10.126.148.11` (routed) |
| Used OptiPlex/EliteDesk | Physical PXE + hardware lab | Windows 11 after imaging | — | DHCP `.112+` |

> The Windows Server DC must run on x86. This Mac is Apple Silicon and Windows Server 2025 has no ARM64 build; the lab host is either the existing x86 Linux box or the used PC. Decide the host before building.

## Network

| Item | Value |
| --- | --- |
| Lab subnet | `192.168.100.0/24` |
| Default gateway | `192.168.100.1` (isolated virtual network host) |
| DHCP scope | `192.168.100.100 – 192.168.100.200` |
| DNS server | `192.168.100.5` (LCF-DC01 only) |
| Domain | `lcf.local` / NetBIOS `LCF` |
| FOG server | `192.168.100.6` |
| osTicket | `10.126.148.11`, routed via `192.168.100.1` |

Full IP plan, DHCP options, and isolation rules: [`network-plan.md`](network-plan.md).

## Open decisions (confirm before the Phase 1 build)

- [ ] Lab host: existing x86 Linux host vs. used OptiPlex/EliteDesk as the hypervisor.
- [ ] Domain name: `lcf.local` (lab only) vs. `lcf.internal` (avoids split-horizon DNS if this ever touches a real domain).
- [ ] osTicket: keep the existing `10.126.148.11` container and route to it, or rebuild it on the lab subnet.
- [ ] Physical PC: model, price, pickup date.
