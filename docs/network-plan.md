# Network and IP plan

Network and IP configuration for the isolated `company.local` (`COMP`) lab environment.

## Design rules

1. The lab network is isolated from the home LAN. `AD-1` is the only DHCP server; the hypervisor's DHCP is off.
2. Core infrastructure (`AD-1`, `FS-01`, optional `AD-2`) uses static IPs outside the DHCP pool; client workstations receive their IP configuration from `AD-1` via DHCP.
3. Domain clients use `192.168.100.5` for DNS only. No router or public DNS on a domain client.
4. Outbound HTTPS (`443/TCP`) is permitted through the lab gateway for Windows Updates, Microsoft Entra Cloud Sync, and Intune/Autopilot enrollment in Phase 4.
5. osTicket stays on its existing Incus network and is reached through the lab host, not exposed to the home LAN.

## Subnet

| Item | Value |
| --- | --- |
| Network | `192.168.100.0/24` |
| Subnet Mask | `255.255.255.0` |
| Gateway | `192.168.100.1` |
| Broadcast | `192.168.100.255` |
| Usable | `192.168.100.1 – 192.168.100.254` |
| Domain | `company.local` (NetBIOS `COMP`) |

## Address plan

| Address | Device | Assignment |
| --- | --- | --- |
| `192.168.100.1` | Lab host / virtual network gateway | Static (hypervisor) |
| `192.168.100.2 – .4` | Reserved for core infrastructure | Reserved (outside DHCP pool) |
| `192.168.100.5` | `AD-1` (`AD-1.company.local`) | Static (Phase 1) |
| `192.168.100.6 – .100` | `LAN-Clients` DHCP pool | Dynamic |
| `192.168.100.6` | `LAB-PC` (`LAB-PC.company.local`) | Active DHCP lease |
| `192.168.100.101` | `FS-01` (`FS-01.company.local`) — Member File Server | Static (planned, Phase 1b) |
| `192.168.100.102` | `AD-2` (`AD-2.company.local`) — Secondary DC | Static (optional) |
| `192.168.100.103 – .254` | Reserved for future servers / static hosts | Reserved (outside DHCP pool) |
| `10.126.148.11` | osTicket container | Static on Incus bridge |

## DHCP

- Server: `AD-1.company.local` (`192.168.100.5`), authorized in Active Directory (`Add-DhcpServerInDC`).
- Scope Name: `LAN-Clients`
- Scope ID: `192.168.100.0/24` (`255.255.255.0`)
- Range: `192.168.100.6 – 192.168.100.100`
- Reserved / Outside Pool: `.1 – .5` (gateway and `AD-1`), `.101 – .254` (member servers and future infrastructure)
- Lease Duration: 8 days (`8.00:00:00` / `691200` seconds)
- Scope Options:
  - `003 Router` = `192.168.100.1`
  - `006 DNS Servers` = `192.168.100.5`
  - `015 DNS Domain Name` = `company.local`
  - `051 Lease` = `691200` (8 days)
- Do not run DHCP on the hypervisor's default network. Use an isolated virtual network with hypervisor DHCP disabled.

## DNS

- AD-integrated forward lookup zones on `AD-1`:
  - `company.local` (Active Directory-Integrated Primary)
  - `_msdcs.company.local` (Active Directory-Integrated Primary)
- `AD-1` points to `127.0.0.1` for local DNS resolution; domain clients receive `192.168.100.5` via DHCP Option `006`.
- Time: `AD-1` holds the PDC emulator role; domain clients sync time to `AD-1`. Kerberos fails past five minutes of skew.
- Verify: `nslookup company.local`, `Resolve-DnsName _ldap._tcp.dc._msdcs.company.local -Type SRV`.

## osTicket route

The existing osTicket container is on `10.126.148.0/24` (Incus), while the lab is on `192.168.100.0/24` (libvirt). The lab host routes between them:

- Host: `net.ipv4.ip_forward = 1`; firewall allows forwarding between `virbr1` and `incusbr0`.
- Windows VMs: persistent route `10.126.148.0/24` via `192.168.100.1`.
- Verify from `LAB-PC`: `ping 10.126.148.11`, then open `http://10.126.148.11/`.

## Ports used

| Port | Protocol | Purpose |
| --- | --- | --- |
| 53 | UDP/TCP | DNS |
| 67/68 | UDP | DHCP |
| 88 | TCP/UDP | Kerberos |
| 123 | UDP | NTP |
| 135 | TCP | RPC |
| 389/636 | TCP | LDAP / LDAPS |
| 443 | TCP | Outbound HTTPS (Entra Cloud Sync, Intune, Autopilot) |
| 445 | TCP | SMB (signed) |
| 5985 | TCP | WinRM (lab management only) |
| 80 | TCP | osTicket |

## Phase 1 verification

```powershell
ipconfig /all                                              # Confirm static IP 192.168.100.5 on AD-1 and company.local DNS suffix
nslookup company.local                                     # Resolves company.local to 192.168.100.5
Get-DhcpServerv4Scope                                      # Confirm LAN-Clients scope (192.168.100.6 - 192.168.100.100) is Active
Get-DhcpServerv4OptionValue -ScopeId 192.168.100.0         # Confirm options 003, 006, 015, 051
Get-DhcpServerv4Lease -ScopeId 192.168.100.0               # Confirm active lease (192.168.100.6 to LAB-PC.company.local)
```
