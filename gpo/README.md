# Group Policy

| GPO | Linked to | What it does | Why |
| --- | --- | --- | --- |
| `Hide Control Panel` | `CompanySites` (`company.local/CompanySites`) | Enables `User Configuration > Policies > Administrative Templates > Control Panel > Prohibit access to Control Panel and PC settings` | Prevents standard branch users (e.g., Finance) from altering Windows Control Panel and PC settings while allowing IT (`SG_B1_IT`) access |

## GPO Details

### `Hide Control Panel`
- **Unique ID:** `{B589314E-DFED-4228-8FC6-B7FAB41DC9DB}`
- **Status:** `Enabled` (User Configuration enabled; Computer Configuration has no settings defined)
- **Link:** `company.local/CompanySites` (`Link Enabled: Yes`, `Enforced: No`)
- **Security Filtering:** `Authenticated Users`
- **Delegation Exception:** `SG_B1_IT` (`COMPANY\IT Employees`) has **Apply group policy** set to **Deny** in Security Settings (`Custom` permission) so IT staff are excluded from the restriction without splitting the GPO link across individual branch OUs.
- **Verification:** Verified in [Phase 3](../phases/phase-3-security-and-gpo.md#evidence):
  - `George Brown` (Branch 2 — Finance, `SG_B2_Finance`) receives the `"This operation has been cancelled due to restrictions in effect on this computer"` prompt.
  - `Mike Smith` (Branch 1 — IT, `SG_B1_IT`) opens Control Panel successfully.
