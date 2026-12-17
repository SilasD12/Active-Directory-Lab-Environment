# Replica Company AD (`COMP`)

This repo documents the Active Directory and hybrid Windows infrastructure lab I built for a fictional multi-branch company (`company.local` / NetBIOS `COMP`): a Windows Server 2025 Domain Controller (`AD-1`) with AD DS, DNS, and DHCP; a dedicated member file server (`FS-01`) with AGDLP permissions; idempotent PowerShell onboarding and offboarding; 2026 security hardening (Windows LAPS, tiered admin accounts, GPO baselines); hybrid identity and modern provisioning with Microsoft Entra Cloud Sync, Intune, and Windows Autopilot; and a documented break/fix ticket queue in osTicket. Everything here is a lab — not production, not a real company.

**Status:** Phase 1 complete (`AD-1.company.local` running AD DS, DNS, and DHCP with the `CompanySites` branch OU structure, security groups, and client lease verified; `FS-01.company.local` member file server deployed with AGDLP shares verified from `LAB-PC`). Phase 3 started (`Hide Control Panel` GPO verified). Next up: Phase 2 PowerShell onboarding/offboarding scripts.

## Architecture overview

```mermaid
flowchart LR
    subgraph LAN["Isolated Lab Network (192.168.100.0/24 — libvirt)"]
        GW["Lab Gateway<br/>192.168.100.1"]
        DC["AD-1 (Win Server 2025)<br/>AD DS · DNS · DHCP<br/>192.168.100.5"]
        FS["FS-01 (Win Server 2025 Core)<br/>File Shares · AGDLP<br/>192.168.100.101"]
        WS["LAB-PC (Windows 11)<br/>Domain Client<br/>192.168.100.6 (DHCP)"]
        DC --- GW
        FS --- GW
        WS --- GW
    end

    subgraph OPS["Ops Network (10.126.148.0/24 — Incus)"]
        TICKET["osTicket<br/>10.126.148.11"]
    end

    subgraph CLOUD["Microsoft Cloud (Phase 4)"]
        ENTRA["Microsoft Entra ID<br/>Cloud Sync + Alt UPN"]
        INTUNE["Microsoft Intune<br/>Autopilot · Baselines"]
        ENTRA --- INTUNE
    end

    GW <--> TICKET
    DC -. "Entra Cloud Sync" .-> ENTRA
    WS -. "Hybrid Join / Intune" .-> INTUNE
```

## Skills and where to find the evidence

| Skill | Evidence |
| --- | --- |
| AD design: OUs, AGDLP groups, naming, member file server | [`docs/company-design.md`](docs/company-design.md), [`phases/phase-1-foundation.md`](phases/phase-1-foundation.md) |
| Network plan: subnet, DHCP, DNS, inter-bridge routing | [`docs/network-plan.md`](docs/network-plan.md) |
| PowerShell identity lifecycle (onboarding/offboarding) | `scripts/` — [Phase 2](phases/phase-2-onboarding.md) |
| AD security hardening & Group Policy (LAPS, tiering, baselines) | `gpo/` — [Phase 3](phases/phase-3-security-and-gpo.md) |
| Hybrid identity & modern provisioning (Entra Cloud Sync, Intune, Autopilot) | `deployment/` — [Phase 4](phases/phase-4-hybrid-and-provisioning.md) |
| Break/fix troubleshooting, STAR tickets, and KB | `tickets/`, `kb/` — [Phase 5](phases/phase-5-break-fix.md) |

## Phases

1. [Foundation: AD DS, DNS, DHCP, and member file server](phases/phase-1-foundation.md)
2. [Identity lifecycle: PowerShell onboarding and offboarding](phases/phase-2-onboarding.md)
3. [Security hardening and Group Policy (LAPS, tiering, baselines)](phases/phase-3-security-and-gpo.md)
4. [Hybrid identity and modern provisioning (Entra Cloud Sync + Intune/Autopilot)](phases/phase-4-hybrid-and-provisioning.md)
5. [Break/fix ticket sprint and KB](phases/phase-5-break-fix.md)
6. [Portfolio package and demo](phases/phase-6-package.md)

## Demo video

<!-- Add 3–5 minute walkthrough link in Phase 6 -->

## Repo layout

| Folder | Contents |
| --- | --- |
| `docs/` | Company design, network plan, diagrams, and phase screenshots |
| `scripts/` | Idempotent onboarding/offboarding PowerShell and sample CSVs |
| `gpo/` | GPO inventory, security baselines, and exported HTML reports |
| `deployment/` | Unattended answer files and Autopilot/Intune provisioning configs (secrets removed) |
| `tickets/` | Break/fix STAR write-ups |
| `kb/` | Knowledge base articles |
| `phases/` | Detailed write-up and verification evidence for each phase |
