# Phase 4: Hybrid identity and modern provisioning

## Goal
- Connect the on-prem `company.local` environment to **Microsoft Entra ID** and modernize endpoint provisioning with **Microsoft Intune** and **Windows Autopilot**:
  - **Legacy `.local` remediation:** Add a routable **Alternative UPN Suffix** in Active Directory Domains and Trusts and update user UPNs via PowerShell so accounts sync cleanly to Entra ID.
  - **Hybrid Identity:** Deploy **Microsoft Entra Cloud Sync** (lightweight provisioning agent) to synchronize `CompanySites` users and groups into Entra ID with Password Hash Synchronization (PHS).
  - **Modern endpoint provisioning:** Configure **Windows Autopilot** deployment profiles and **Intune** compliance/configuration policies (and OneDrive Known Folder Move) for `COMP-WS-002` — replacing legacy golden-image workflows.
  - *(Optional bonus)* Document an unattended Windows `autounattend.xml` or bare-metal recovery workflow in `deployment/answer-files/`.

## What I built
<!-- Document UPN remediation, Entra Cloud Sync, and Intune/Autopilot setup here -->

## Done-when check
- [ ] On-prem users have routable UPNs and appear as `Synced from on-premises` in Microsoft Entra ID.
- [ ] Entra Cloud Sync agent reports healthy provisioning with no sync errors.
- [ ] `COMP-WS-002` enrolls via Autopilot/Intune, receives assigned compliance/configuration policies, and reports `Compliant`.
- [ ] Sanitized provisioning configs (with secrets/tenant IDs redacted) are documented in `deployment/`.

## Problems I hit
<!-- Document real issues and fixes here -->

## Evidence
<!-- Add screenshots/logs from docs/screenshots/phase4/ here -->
