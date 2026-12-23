# Windows Active Directory Home Lab (`company.local`)

A self-hosted Windows Active Directory lab running in QEMU/KVM that simulates a small two-branch office (`company.local` / NetBIOS `COMPANY`). I built this to practice everyday Help Desk, Desktop Support, and junior Windows administration tasks: user and group management, DNS/DHCP, domain joins, NTFS file share permissions, Group Policy, and PowerShell automation.

All company names, users, and sample data are fictional.

## Lab Architecture

```mermaid
flowchart LR
    subgraph LAN["Isolated Lab Network (192.168.100.0/24 - libvirt)"]
        GW["Lab Gateway<br/>192.168.100.1"]
        DC["AD-1 (Windows Server 2025)<br/>AD DS · DNS · DHCP<br/>192.168.100.5"]
        FS["FS-01 (Windows Server 2025 Core)<br/>File Shares · NTFS/AGDLP<br/>192.168.100.101"]
        WS["LAB-PC (Windows 11)<br/>Domain Workstation<br/>192.168.100.6 (DHCP)"]
        DC --- GW
        FS --- GW
        WS --- GW
    end

    subgraph OPS["Ops Network (10.126.148.0/24 - Incus)"]
        TICKET["osTicket<br/>10.126.148.11"]
    end

    GW <--> TICKET
```

## What Is Built and Verified

- **Domain Controller (`AD-1`):** Windows Server 2025 running AD DS, AD-integrated DNS (`company.local`), and an authorized DHCP scope (`192.168.100.6 - .100`) leasing addresses to domain clients.
- **OU Structure & Security Groups:** Two branch OUs under `CompanySites` (`Branch 1` for IT, `Branch 2` for Finance) with dedicated `Users`, `Groups`, and `Computers` sub-OUs, plus `OU=Servers` for member servers.
- **Member File Server (`FS-01`):** Windows Server 2025 Core hosting `\\FS-01\IT` and `\\FS-01\Finance` using AGDLP group nesting (`SG_B1_IT` -> `DL-Share-IT-RW`, `SG_B2_Finance` -> `DL-Share-Finance-RW`). Tested read/write access and cross-department denial from `LAB-PC`.
- **Group Policy (`Hide Control Panel`):** Linked to `CompanySites` to restrict Control Panel and PC Settings for standard users, with an explicit `Apply group policy: Deny` exception for `SG_B1_IT`. Verified on `LAB-PC` with both Finance (blocked) and IT (allowed) accounts.
- **Delegated Help Desk & `osTicket` Workflow:** Separated daily IT accounts from dedicated `adm.*` accounts in `OU=Admin`, delegated Tier 1 password-reset/unlock rights to `SG_HelpDesk_L1` on `CompanySites`, and verified end-to-end ticket resolution via RSAT on `LAB-PC` without logging into `AD-1`.
- **Help Desk Scripts & Runbooks:** PowerShell scripts for CSV user onboarding, user offboarding, and password resets/account unlocks, paired with step-by-step Tier 1 AD runbooks.

## Core AD Skills & Documentation

| Area | What's Included | Where to Look |
| --- | --- | --- |
| AD Users, OUs & Groups | Branch OU design, naming conventions, AGDLP group mapping, ADUC screenshots | [`docs/environment.md`](docs/environment.md), [`docs/lab-walkthrough.md`](docs/lab-walkthrough.md) |
| DNS, DHCP & Domain Joins | Static/DHCP IP plan, DNS zones, active client lease, domain join & trust repair | [`docs/network.md`](docs/network.md), [`runbooks/domain-join-and-trust.md`](runbooks/domain-join-and-trust.md) |
| File Shares & Permissions | `FS-01` SMB share setup, NTFS ACL isolation, client allow/deny verification | [`docs/lab-walkthrough.md`](docs/lab-walkthrough.md#member-file-server-fs-01-and-file-share-permissions), [`runbooks/shared-folder-access.md`](runbooks/shared-folder-access.md) |
| Group Policy (GPO) | `Hide Control Panel` GPO with IT delegation exception, verified client tests | [`gpo/README.md`](gpo/README.md), [`runbooks/gpo-troubleshooting.md`](runbooks/gpo-troubleshooting.md) |
| Password Resets & Unlocks | Delegated L1 RSAT workflow, lockout troubleshooting, end-to-end `osTicket` ticket `#963597` | [`docs/osticket-walkthrough.md`](docs/osticket-walkthrough.md), [`runbooks/password-reset-and-unlock.md`](runbooks/password-reset-and-unlock.md) |
| Onboarding & Offboarding | Bulk CSV onboarding script, offboarding script (disable, strip groups, move OU) | [`scripts/README.md`](scripts/README.md), [`runbooks/user-onboarding-offboarding.md`](runbooks/user-onboarding-offboarding.md) |

## Documented Help Desk Tickets (`osTicket`)

| Ticket | Summary | Tier / Technician | Walkthrough |
| --- | --- | --- | --- |
| `#963597` | Account lockout & password reset for `George Brown` using delegated RSAT (`adm.tom.brady`) | Tier 1 — Tom Brady | [`docs/osticket-walkthrough.md`](docs/osticket-walkthrough.md#ticket-963597--account-lockout--password-reset) |

## Repository Structure

| Folder | Contents |
| --- | --- |
| `docs/` | Environment overview, network plan, lab walkthrough, `osTicket` ticket walkthroughs, and verification screenshots |
| `gpo/` | Group Policy inventory, link scope, and delegation notes |
| `runbooks/` | Step-by-step Tier 1 Help Desk procedures for common Windows AD tickets |
| `scripts/` | PowerShell scripts for onboarding, offboarding, and password/unlock support (plus sample CSV data) |

## Planned Next Steps

- Run and capture verification output for `New-CompUsers.ps1`, `Disable-CompUser.ps1`, and `Reset-CompUserAccess.ps1` against `AD-1`.
- Add GPOs for mapped departmental drives (`\\FS-01\IT`, `\\FS-01\Finance`) and an account lockout policy, then verify with `gpresult /h`.
- Enable AD Recycle Bin for accidental deletion recovery and delegate Level 2 (`SG_HelpDesk_L2`) onboarding/offboarding permissions on `CompanySites`.
- Document additional Help Desk break/fix tickets end-to-end in [`docs/osticket-walkthrough.md`](docs/osticket-walkthrough.md) (building on Ticket `#963597`), and explore hybrid sync with Microsoft Entra ID later on.
