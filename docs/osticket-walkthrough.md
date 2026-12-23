# Help Desk Tickets (`osTicket`)

End-to-end documentation of simulated Tier 1/Tier 2 Help Desk tickets worked against the `company.local` Active Directory lab using the self-hosted `osTicket` instance (`http://10.126.148.11/`).

---

## Ticket `#963597` — Account Lockout & Password Reset (`George Brown`)

| Field | Details |
| --- | --- |
| **Ticket ID** | `#963597` |
| **Subject** | Account locked — unable to sign in on LAB-PC |
| **Requester** | George Brown (`george.brown@company.local`, Branch 2 — Finance) |
| **Help Topic** | Account Lockout / Password Reset |
| **Assigned Technician** | Tom Brady (Level 1 Support) |
| **Admin Account Used** | `COMPANY\adm.tom.brady` (`OU=Users,OU=Admin`, member of `SG_HelpDesk_L1`) |
| **Tools Used** | `osTicket`, RSAT Active Directory Users and Computers (`dsa.msc`) on `LAB-PC` |
| **Runbook Followed** | [`runbooks/password-reset-and-unlock.md`](../runbooks/password-reset-and-unlock.md) |
| **Outcome** | Resolved — account unlocked, temporary password set with forced change at next logon, verified login on `LAB-PC` |

### Workflow & Security Notes
- **No Domain Controller logon:** Instead of logging directly into `AD-1`, Tom Brady signed into `LAB-PC` with his standard account (`tom.brady@company.local`) to work in `osTicket`, and launched ADUC (`dsa.msc`) via RSAT using his separate delegated admin account (`COMPANY\adm.tom.brady`).
- **Least-privilege delegation:** `SG_HelpDesk_L1` is delegated only **Reset password**, **Read/Write `pwdLastSet`** (force password change at next logon), and **Read/Write `lockoutTime`** (unlock account) on `OU=CompanySites`.

### Step-by-Step Verification

#### 1. Ticket Intake (`osTicket`)
George Brown (`Branch 2 — Finance`) submitted Ticket `#963597` reporting that his account was locked out after entering an old password on `LAB-PC`, requesting an account unlock and password reset. The ticket was assigned to **Tom Brady**.

![Ticket #963597 Open in osTicket](screenshots/osticket/ticket-963597-01-intake-open.png)

#### 2. Unlock Account & Reset Password (`ADUC` via RSAT)
Launching ADUC on `LAB-PC` as `COMPANY\adm.tom.brady`, navigated to `company.local > CompanySites > Branch 2 > Users`, right-clicked **George Brown → Reset Password**, set a temporary password, and checked both **User must change password at next logon** and **Unlock the user's account**.

![ADUC Reset Password and Unlock for George Brown](screenshots/osticket/ticket-963597-02-aduc-reset-and-unlock.png)

#### 3. Least-Privilege Verification (`SG_HelpDesk_L1`)
Confirmed that `adm.tom.brady` is strictly limited to L1 password-reset and unlock permissions — attempting to delete another user (`Mary Jane`) in the same OU was blocked with an insufficient privileges error.

![Least Privilege Check — Delete Denied for adm.tom.brady](screenshots/osticket/ticket-963597-03-verify-least-privilege-delete-denied.png)

#### 4. User Sign-In & Forced Password Change Verification (`LAB-PC`)
Signed into `LAB-PC` as `george.brown` (`COMPANY`) using the temporary password and confirmed Windows accepted the unlock/reset and immediately prompted the user to set a new password.

![George Brown Prompted to Change Password at Next Logon](screenshots/osticket/ticket-963597-04-verify-forced-pwd-change-logon.png)

#### 5. Ticket Resolution (`osTicket`)
Replied to George Brown in Ticket `#963597` confirming the account unlock and password reset (without recording the plaintext temporary password in the ticket thread) and set the ticket status to **Resolved**.

![Ticket #963597 Resolved Reply in osTicket](screenshots/osticket/ticket-963597-05-ticket-resolved-reply.png)
