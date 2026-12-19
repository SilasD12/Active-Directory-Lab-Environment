# Network and IP Plan

Network layout, DHCP options, DNS configuration, and routing for the `company.local` (`COMPANY`) lab.

## Core Rules

1. The lab subnet (`192.168.100.0/24`) is isolated from the home LAN. Hypervisor DHCP is disabled so `AD-1` is the only DHCP server on the virtual network.
2. Servers (`AD-1`, `FS-01`) use static IPs outside the DHCP pool; client workstations receive leases from `AD-1`.
3. Domain clients use `192.168.100.5` (`AD-1`) as their sole DNS server — never a router or public DNS server.
4. Outbound HTTPS (`443/TCP`) is allowed through the gateway for Windows Updates.
5. The existing `osTicket` container stays on its Incus subnet (`10.126.148.0/24`) and is reachable from the lab via host routing.

## IP Address Plan

| Address | Host / Use | Assignment |
| --- | --- | --- |
| `192.168.100.1` | Virtual network gateway (libvirt host) | Static |
| `192.168.100.2 - .4` | Reserved for core infrastructure | Reserved |
| `192.168.100.5` | `AD-1.company.local` (DC / DNS / DHCP) | Static |
| `192.168.100.6 - .100` | `LAN-Clients` DHCP scope | Dynamic |
| `192.168.100.6` | `LAB-PC.company.local` | Active DHCP lease |
| `192.168.100.101` | `FS-01.company.local` (Member File Server) | Static |
| `192.168.100.102 - .254` | Reserved for additional servers / static hosts | Reserved |
| `10.126.148.11` | `osTicket` container (Incus bridge) | Static |

## DHCP Configuration (`AD-1`)

- **Authorized Server:** `AD-1.company.local` (`192.168.100.5`)
- **Scope Name:** `LAN-Clients` (`192.168.100.0/24`, mask `255.255.255.0`)
- **Address Pool:** `192.168.100.6 - 192.168.100.100`
- **Lease Duration:** 8 days (`691200` seconds)
- **Scope Options:**
  - `003 Router`: `192.168.100.1`
  - `006 DNS Servers`: `192.168.100.5`
  - `015 DNS Domain Name`: `company.local`
  - `051 Lease`: `691200`

## DNS Configuration (`AD-1`)

- **AD-Integrated Forward Lookup Zones:** `company.local` and `_msdcs.company.local`
- `AD-1` uses `127.0.0.1` for local DNS resolution; clients receive `192.168.100.5` via DHCP Option `006`.
- `AD-1` holds the PDC Emulator role for domain time sync (Kerberos fails if client clock skew exceeds 5 minutes).

## Routing to `osTicket`

The lab VMs run on `192.168.100.0/24` (libvirt `virbr1`) while `osTicket` runs on `10.126.148.0/24` (Incus `incusbr0`):
- Host has `net.ipv4.ip_forward = 1` with firewall forwarding allowed between `virbr1` and `incusbr0`.
- Windows VMs have a persistent static route for `10.126.148.0/24` via `192.168.100.1`.
- Verified from `LAB-PC` with `ping 10.126.148.11` and `http://10.126.148.11/`.

## Key Ports Used

| Port | Protocol | Service |
| --- | --- | --- |
| 53 | UDP/TCP | DNS |
| 67/68 | UDP | DHCP |
| 80 | TCP | osTicket web UI |
| 88 | TCP/UDP | Kerberos authentication |
| 123 | UDP | NTP time sync |
| 135 | TCP | RPC |
| 389 / 636 | TCP | LDAP / LDAPS |
| 443 | TCP | Outbound HTTPS (Windows Updates) |
| 445 | TCP | SMB file shares |
| 5985 | TCP | WinRM (lab management) |

## Verification Commands

```powershell
ipconfig /all                                          # Confirm IP, DNS server, and company.local suffix
nslookup company.local                                 # Confirm resolution to 192.168.100.5
Resolve-DnsName _ldap._tcp.dc._msdcs.company.local -Type SRV
Get-DhcpServerv4Scope                                  # Confirm LAN-Clients scope is Active
Get-DhcpServerv4OptionValue -ScopeId 192.168.100.0     # Confirm options 003, 006, 015, 051
Get-DhcpServerv4Lease -ScopeId 192.168.100.0           # Confirm active lease for LAB-PC
```
