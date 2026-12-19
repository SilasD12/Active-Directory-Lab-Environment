# Planned Expansion: Hybrid identity and modern provisioning

> **Status: Planned / Future Work (v2).** Deferred so the core on-premises Active Directory, PowerShell automation, security/GPO, and osTicket break/fix phases can be completed and verified first.

## Goal
- Connect the on-prem `company.local` environment to **Microsoft Entra ID** and explore cloud-based endpoint management:
  - **Legacy `.local` remediation:** Add a routable **Alternative UPN Suffix** in Active Directory Domains and Trusts and update user UPNs via PowerShell so accounts sync cleanly to Entra ID.
  - **Hybrid Identity:** Deploy **Microsoft Entra Cloud Sync** (lightweight provisioning agent) to synchronize `CompanySites` users and groups into Entra ID with Password Hash Synchronization (PHS).
  - **Modern endpoint provisioning (optional):** Configure **Windows Autopilot** deployment profiles and **Intune** compliance/configuration policies.

## Done-when check (when implemented)
- [ ] On-prem users have routable UPNs and appear as `Synced from on-premises` in Microsoft Entra ID.
- [ ] Entra Cloud Sync agent reports healthy provisioning with no sync errors.
- [ ] Sanitized notes and verification screenshots are documented here.
