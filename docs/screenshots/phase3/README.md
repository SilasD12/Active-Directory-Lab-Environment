# Phase 3 screenshots

Screenshots for [Phase 3: Security hardening and Group Policy](../../../phases/phase-3-security-and-gpo.md):

| File | Description |
| --- | --- |
| [`gpo-hide-control-panel-settings.jpg`](gpo-hide-control-panel-settings.jpg) | `Hide Control Panel` GPO **Settings** report (`Prohibit access to Control Panel and PC settings` enabled under User Configuration) |
| [`gpo-hide-control-panel-scope.jpg`](gpo-hide-control-panel-scope.jpg) | `Hide Control Panel` GPO **Scope** tab showing link to `company.local/CompanySites` (`Link Enabled: Yes`, `Enforced: No`) and `Authenticated Users` security filtering |
| [`gpo-hide-control-panel-delegation-deny-it.jpg`](gpo-hide-control-panel-delegation-deny-it.jpg) | `Hide Control Panel` GPO **Delegation / Security Settings** with `SG_B1_IT (COMPANY\IT Employees)` set to **Deny** for **Apply group policy** |
| [`verify-gpo-george-brown-finance-blocked.jpg`](verify-gpo-george-brown-finance-blocked.jpg) | Verification as `George Brown` (Finance / `SG_B2_Finance`): Control Panel blocked with *Restrictions* dialog |
| [`verify-gpo-mike-smith-it-allowed.jpg`](verify-gpo-mike-smith-it-allowed.jpg) | Verification as `Mike Smith` (IT / `SG_B1_IT`): Control Panel opens normally due to explicit GPO apply-deny exception |
