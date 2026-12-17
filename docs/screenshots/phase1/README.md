# Phase 1 screenshots

Screenshots for [Phase 1: Foundation](../../../phases/phase-1-foundation.md):

| File | Description |
| --- | --- |
| [`branch1-groups-sg-b1-it.jpg`](branch1-groups-sg-b1-it.jpg) | `CompanySites > Branch 1 > Groups` (`SG_B1_IT`) |
| [`branch1-users.jpg`](branch1-users.jpg) | `CompanySites > Branch 1 > Users` (`Mike Smith`, `Silas Daley`, `Tom Brady`) |
| [`branch1-sg-b1-it-members.png`](branch1-sg-b1-it-members.png) | `SG_B1_IT` group membership |
| [`branch2-groups-sg-b2-finance.jpg`](branch2-groups-sg-b2-finance.jpg) | `CompanySites > Branch 2 > Groups` (`SG_B2_Finance`) |
| [`branch2-users.jpg`](branch2-users.jpg) | `CompanySites > Branch 2 > Users` (`George Brown`, `Joe Burrow`, `Mary Jane`) |
| [`branch2-sg-b2-finance-members.png`](branch2-sg-b2-finance-members.png) | `SG_B2_Finance` group membership |
| [`dns-forward-lookup-zones.png`](dns-forward-lookup-zones.png) | DNS Manager forward lookup zones (`company.local`, `_msdcs.company.local`) |
| [`dhcp-scope.jpg`](dhcp-scope.jpg) | `Get-DhcpServerv4Scope` (`192.168.100.0/24`, `LAN-Clients`) |
| [`dhcp-scope-options.jpg`](dhcp-scope-options.jpg) | `Get-DhcpServerv4OptionValue` (Router, DNS, Domain Name, Lease) |
| [`dhcp-active-lease.jpg`](dhcp-active-lease.jpg) | `Get-DhcpServerv4Lease` (`192.168.100.6` leased to `LAB-PC.company.local`) |
| [`verify-ipconfig-all.jpg`](verify-ipconfig-all.jpg) | Verification: `ipconfig /all` on `AD-1.company.local` |
| [`verify-nslookup-company-local.png`](verify-nslookup-company-local.png) | Verification: `nslookup company.local` resolving to `192.168.100.5` |
| [`fs01-network-config.png`](fs01-network-config.png) | `FS-01` static IP (`192.168.100.101`), gateway (`192.168.100.1`), DNS (`192.168.100.5`), and `company.local` profile |
| [`fs01-shares-and-acls.png`](fs01-shares-and-acls.png) | `FS-01` SMB shares (`IT`, `Finance`), SMB share permissions, and AGDLP NTFS ACLs (`icacls`) |
| [`verify-share-it-user-it-allowed.jpg`](verify-share-it-user-it-allowed.jpg) | Verification: IT user (`SG_B1_IT`) read/write access to `\\FS-01\IT` (`test.txt` created) |
| [`verify-share-it-user-finance-denied.jpg`](verify-share-it-user-finance-denied.jpg) | Verification: IT user (`SG_B1_IT`) denied access to `\\FS-01\Finance` |
| [`verify-share-finance-user-finance-allowed.jpg`](verify-share-finance-user-finance-allowed.jpg) | Verification: Finance user (`SG_B2_Finance`) read/write access to `\\FS-01\Finance` (`test.txt` created) |
| [`verify-share-finance-user-it-denied.jpg`](verify-share-finance-user-it-denied.jpg) | Verification: Finance user (`SG_B2_Finance`) denied access to `\\FS-01\IT` |
