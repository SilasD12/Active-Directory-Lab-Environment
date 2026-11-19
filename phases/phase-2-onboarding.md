# Phase 2: Identity lifecycle (onboarding and offboarding)

## Goal
- Build idempotent, auditable PowerShell scripts in `scripts/onboarding/` and `scripts/offboarding/` to automate user provisioning and deprovisioning from CSV input (starting from [`scripts/sample-data/new-hires.example.csv`](../scripts/sample-data/new-hires.example.csv)).
- **Onboarding requirements:** Validate CSV fields, support `-WhatIf`, handle duplicate `SamAccountName` collisions cleanly, place accounts in the correct branch `Users` OU, assign global role groups (`SG_B1_IT`, `SG_B2_Finance`), enforce password change at first logon, and write a structured transcript/log.
- **Offboarding requirements:** Disable the account, remove non-default group memberships (logging removed groups for audit), reset/randomize password, set account description with ticket/date, and move the account to `OU=Disabled Users,DC=company,DC=local`.

## What I built
<!-- Document implemented scripts and test runs here -->

## Done-when check
- [ ] Running the onboarding script twice against the same CSV is idempotent (skips existing users without error).
- [ ] New users appear in the correct branch `Users` OU with proper group memberships and attributes.
- [ ] Running the offboarding script disables a test user, strips group memberships, logs the actions, and moves the account to `OU=Disabled Users`.

## Problems I hit
<!-- Document real issues and fixes here -->

## Evidence
<!-- Add screenshots/logs from docs/screenshots/phase2/ here -->
