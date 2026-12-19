# Group Policy Inventory

Active and planned Group Policy Objects (GPOs) in `company.local`.

## Deployed GPOs

| GPO | Linked To | Setting | Purpose |
| --- | --- | --- | --- |
| `Hide Control Panel` | `company.local/CompanySites` | `User Configuration > Policies > Administrative Templates > Control Panel > Prohibit access to Control Panel and PC settings` (Enabled) | Prevents standard branch users from changing system settings while exempting IT staff (`SG_B1_IT`) |

### `Hide Control Panel` Details

- **GUID:** `{B589314E-DFED-4228-8FC6-B7FAB41DC9DB}`
- **Status:** Enabled (User Configuration only)
- **Link:** `company.local/CompanySites` (`Link Enabled: Yes`, `Enforced: No`)
- **Security Filtering:** `Authenticated Users`
- **IT Exemption:** `SG_B1_IT` (`COMPANY\IT Employees`) has **Deny** on **Apply group policy** under Delegation / Security Settings so IT keeps access without having to link the GPO separately to every branch OU.
- **Verification:** Screenshots in [`docs/lab-walkthrough.md`](../docs/lab-walkthrough.md#group-policy-hide-control-panel):
  - `George Brown` (`SG_B2_Finance`) sees the Windows restrictions dialog when trying to open Control Panel.
  - `Mike Smith` (`SG_B1_IT`) opens Control Panel normally.

## Planned GPOs

- **Mapped Departmental Drives:** Map `\\FS-01\IT` and `\\FS-01\Finance` automatically at logon using Group Policy Preferences with Item-Level Targeting by security group.
- **Account Lockout & Password Policy:** Configure domain password complexity/length and account lockout threshold on the Default Domain Policy to support lockout troubleshooting drills.
