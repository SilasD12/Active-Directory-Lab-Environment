# Phase 5: Break/fix ticket sprint and KB

## Goal
- Simulate realistic Tier 1–2 / Help Desk & Junior Sysadmin incidents in the lab, track them end-to-end in **osTicket** (`10.126.148.11`), write STAR-format ticket reports in `tickets/`, and publish reusable Knowledge Base articles in `kb/`.
- **Planned scenarios (3 core incidents):**
  1. **DNS / Kerberos failure:** Misconfigured client DNS or time skew breaking domain logon/trust.
  2. **NTFS vs. Share / AGDLP access denied:** User in `SG_B2_Finance` unable to access `\\FS-01\Finance` due to missing Domain Local nesting or explicit Deny ACL.
  3. **GPO filtering conflict or Windows LAPS recovery:** Either a policy not applying to `LAB-PC` diagnosed with `gpresult /r` and `gpresult /h`, or retrieving a rotated LAPS local admin password when a workstation loses domain trust.

## What I built
<!-- Document resolved tickets and KB articles here -->

## Done-when check
- [ ] 3 realistic break/fix tickets resolved in osTicket and documented in `tickets/` using [`tickets/_TEMPLATE.md`](../tickets/_TEMPLATE.md).
- [ ] Corresponding root-cause KB articles written in `kb/` using [`kb/_TEMPLATE.md`](../kb/_TEMPLATE.md).

## Problems I hit
<!-- Document real issues and fixes here -->

## Evidence
<!-- Add screenshots/logs from docs/screenshots/phase5/ here -->
