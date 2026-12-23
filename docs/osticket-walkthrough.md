[← Back to README](../README.md) · [Lab Walkthrough](lab-walkthrough.md) · [Environment Overview](environment.md)

# Help Desk Ticket Walkthroughs (`osTicket`)

End-to-end documentation of Help Desk tickets worked against the `company.local` Active Directory lab using the self-hosted `osTicket` instance (`http://10.126.148.11/`).

## Ticket Index

| Ticket | Issue | Tier | Technician (`Admin Account`) | Key AD Skills Verified | Status |
| --- | --- | --- | --- | --- | --- |
| [`#963597`](#ticket-963597--account-lockout--password-reset) | Account lockout & password reset (`George Brown`) | Tier 1 | Tom Brady (`adm.tom.brady`) | RSAT ADUC, L1 OU delegation, least-privilege test, forced password change | Resolved |

---

## Ticket `#963597` — Account Lockout & Password Reset

### Ticket Summary

| Field | Value |
| --- | --- |
| **Ticket ID** | `#963597` |
| **Subject** | Account locked — unable to sign in on LAB-PC |
| **Requester** | George Brown (`george.brown@company.local` — Branch 2, Finance) |
| **Help Topic** | Account Lockout / Password Reset |
| **Assigned To** | Tom Brady (Level 1 Support) |
| **Admin Account Used** | `COMPANY\adm.tom.brady` (`OU=Users,OU=Admin`, member of `SG_HelpDesk_L1`) |
| **Tools Used** | `osTicket`, RSAT Active Directory Users and Computers (`dsa.msc`) on `LAB-PC` |
| **Runbook Followed** | [`runbooks/password-reset-and-unlock.md`](../runbooks/password-reset-and-unlock.md) |

> [!NOTE]
> **Least-Privilege Workflow:** Tom Brady did not log into the Domain Controller (`AD-1`). He worked `osTicket` from `LAB-PC` under his standard user account (`tom.brady@company.local`) and launched ADUC via RSAT as `COMPANY\adm.tom.brady`. The `SG_HelpDesk_L1` group is delegated only **Reset password**, **Read/Write `pwdLastSet`**, and **Read/Write `lockoutTime`** on `OU=CompanySites`.

### Resolution Overview
- **Symptom:** User could not sign in on `LAB-PC` after entering an old password multiple times.
- **Action Taken:** Unlocked the account and set a temporary password with **User must change password at next logon** enabled via RSAT ADUC (`CompanySites > Branch 2 > Users`).
- **Verification:** Confirmed `adm.tom.brady` cannot delete user objects (least privilege), verified `george.brown` was prompted to set a new password at `LAB-PC` sign-in, and closed Ticket `#963597` without recording the plaintext temporary password in the ticket notes.

---

### Step-by-Step Evidence

#### 1. Ticket Intake (`osTicket`)
George Brown (`Branch 2 — Finance`) submitted Ticket `#963597` requesting an account unlock and password reset. The ticket was assigned to Tom Brady.

![Ticket #963597 Open in osTicket](screenshots/osticket/ticket-963597-01-intake-open.png)

---

#### 2. Unlock Account & Reset Password (`ADUC` via RSAT)
Opened ADUC on `LAB-PC` as `COMPANY\adm.tom.brady`, located **George Brown** under `CompanySites > Branch 2 > Users`, entered a temporary password, and checked both **User must change password at next logon** and **Unlock the user's account**.

![ADUC Reset Password and Unlock for George Brown](screenshots/osticket/ticket-963597-02-aduc-reset-and-unlock.png)

---

#### 3. Least-Privilege Verification (`SG_HelpDesk_L1`)
Tested delegated boundaries by attempting to delete another user (`Mary Jane`) in the same OU as `adm.tom.brady` — Active Directory blocked the action with an insufficient privileges error.

![Least Privilege Check — Delete Denied for adm.tom.brady](screenshots/osticket/ticket-963597-03-verify-least-privilege-delete-denied.png)

---

#### 4. End-User Sign-In & Forced Password Change (`LAB-PC`)
Verified `george.brown` (`COMPANY`) could sign into `LAB-PC` with the temporary password and was immediately prompted to set a new password.

![George Brown Prompted to Change Password at Next Logon](screenshots/osticket/ticket-963597-04-verify-forced-pwd-change-logon.png)

---

#### 5. Ticket Resolution (`osTicket`)
Replied to George Brown confirming the unlock and reset (leaving the temporary password out of the ticket log) and marked Ticket `#963597` as **Resolved**.

![Ticket #963597 Resolved Reply in osTicket](screenshots/osticket/ticket-963597-05-ticket-resolved-reply.png)

---

[↑ Back to Top](#help-desk-ticket-walkthroughs-osticket) · [← Back to README](../README.md)
