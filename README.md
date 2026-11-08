# Lowcountry Fabrication IT

Lowcountry Fabrication is a fictional 20-person metal fabrication shop in Ladson, South Carolina. This repo is the IT lab I built for it: a Windows Server domain with AD DS, DNS, DHCP, file shares, and Group Policy; PowerShell onboarding and offboarding; FOG PXE imaging; a documented break/fix ticket queue in osTicket; and a later Entra ID/Intune hybrid phase. Everything here is a lab — not production, not a real company.

**Status:** Phase 1 design in progress. The company design, network plan, and 20-user sample data are drafted; the lab build starts once the x86 host is chosen.

## Network diagram

<!-- Export from docs/diagrams/ and embed here. -->

## Skills and where to find the evidence

| Skill | Evidence |
| --- | --- |
| AD design: OUs, AGDLP groups, naming | [`docs/company-design.md`](docs/company-design.md) |
| Network plan: subnet, DHCP, DNS, routing | [`docs/network-plan.md`](docs/network-plan.md) |
| PowerShell onboarding/offboarding | `scripts/` — Phase 2 |
| Windows imaging: FOG + answer file | `deployment/` — Phase 3 |
| Group Policy | `gpo/` — Phase 4 |
| Ticket documentation and KB | `tickets/`, `kb/` — Phase 5 |
| Hybrid identity: Entra ID + Intune | [`phases/phase-6-hybrid-identity.md`](phases/phase-6-hybrid-identity.md) — Phase 6 |

## Phases

1. [Foundation: domain, DNS, DHCP, shares](phases/phase-1-foundation.md)
2. [Onboarding and offboarding scripts](phases/phase-2-onboarding.md)
3. [PXE imaging with FOG + answer file](phases/phase-3-imaging.md)
4. [Group Policy standardization](phases/phase-4-group-policy.md)
5. [Break/fix ticket sprint](phases/phase-5-break-fix.md)
6. [Entra ID + Intune (hybrid)](phases/phase-6-hybrid-identity.md)
7. [Package](phases/phase-7-package.md)

## Demo video

<!-- Link -->

## Repo layout

| Folder | Contents |
| --- | --- |
| `docs/` | Company design, network plan, and diagrams |
| `scripts/` | Onboarding and offboarding PowerShell, sample CSVs |
| `gpo/` | GPO list and exported reports |
| `deployment/` | FOG notes and answer files (secrets removed) |
| `tickets/` | Break/fix write-ups |
| `kb/` | Knowledge base articles |
| `phases/` | Write-up for each phase |
