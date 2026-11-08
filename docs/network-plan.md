# Network and IP plan

Target design for the isolated LCF lab. First pass — confirm the host before building.

## Design rules

1. The lab network is isolated from the home LAN. The DC is the only DHCP server; the hypervisor's DHCP is off.
2. `LCF-DC01` is static; everything else gets its address from the DC.
3. Domain clients use `192.168.100.5` for DNS only. No router or public DNS on a domain client.
4. `LCF-FOG01` is static and is the PXE boot target.
5. osTicket stays on its existing Incus network and is reached through the lab host, not exposed to the home LAN.

## Subnet

| Item | Value |
| --- | --- |
| Network | `192.168.100.0/24` |
| Gateway | `192.168.100.1` |
| Broadcast | `192.168.100.255` |
| Usable | `192.168.100.1 – 192.168.100.254` |
| Domain | `lcf.local` |

`192.168.100.0/24` matches the existing libvirt lab network (`virbr1`), so the old DC/client addresses can be reused. If the host is rebuilt, keep the subnet to avoid redoing the osTicket route.

## Address plan

| Address | Device | Assignment |
| --- | --- | --- |
| `192.168.100.1` | Lab host / virtual network gateway | Static (hypervisor) |
| `192.168.100.5` | `LCF-DC01` | Static |
| `192.168.100.6` | `LCF-FOG01` | Static |
| `192.168.100.100 – .200` | DHCP pool | Dynamic |
| `192.168.100.110` | `LCF-WS-001` | DHCP reservation |
| `192.168.100.111` | `LCF-KS-001` | DHCP reservation |
| `192.168.100.112+` | Physical test PC | DHCP |
| `10.126.148.11` | osTicket container | Static on Incus bridge |

## DHCP

- Scope: `192.168.100.0/24`, range `192.168.100.100 – 192.168.100.200`.
- Exclusions: `.1 – .99` (infrastructure), `.201 – .254` (future).
- Lease: 8 days.
- Options:
  - `003 Router` = `192.168.100.1`
  - `006 DNS Servers` = `192.168.100.5`
  - `015 DNS Domain Name` = `lcf.local`
  - `051 Lease` = 8 days
  - Phase 3: `066 Boot Server Host Name` = `192.168.100.6`, `067 Bootfile Name` = `ipxe.efi` (UEFI) or `undionly.kpxe` (BIOS)
- Authorize the DHCP server in AD (`Add-DhcpServerInDC`); an unauthorized server will not lease to domain clients.
- Do not run DHCP on the hypervisor's default network. On Fusion, use a custom vmnet with DHCP off; on UTM, use an isolated network with DHCP off; on libvirt, use an isolated network with no `<dhcp>` block.

## DNS

- AD-integrated zone `lcf.local` on `LCF-DC01`.
- Reverse zone `100.168.192.in-addr.arpa`.
- Forwarders: `1.1.1.1`, `8.8.8.8` only if the lab needs internet; otherwise none.
- Clients: `192.168.100.5` only. Remove any public DNS from the client NIC.
- Time: the DC holds the PDC emulator role; clients sync to `LCF-DC01`. Kerberos fails past five minutes of skew.
- Verify: `nslookup lcf.local`, `nslookup lcf-dc01.lcf.local`, `Resolve-DnsName _ldap._tcp.dc._msdcs.lcf.local -Type SRV`.

## osTicket route

The existing osTicket container is on `10.126.148.0/24` (Incus), while the lab is on `192.168.100.0/24` (libvirt). The lab host routes between them:

- Host: `net.ipv4.ip_forward = 1`; firewall allows forwarding between `virbr1` and `incusbr0`.
- Windows VMs: persistent route `10.126.148.0/24` via `192.168.100.1`.
- Verify from `LCF-WS-001`: `ping 10.126.148.11`, then open `http://10.126.148.11/`.

If the host is rebuilt or osTicket is moved onto the lab subnet, update this section and the static route.

## Ports used

| Port | Protocol | Purpose |
| --- | --- | --- |
| 53 | UDP/TCP | DNS |
| 67/68 | UDP | DHCP |
| 88 | TCP/UDP | Kerberos |
| 123 | UDP | NTP |
| 135 | TCP | RPC |
| 389/636 | TCP | LDAP / LDAPS |
| 445 | TCP | SMB |
| 5985 | TCP | WinRM (lab only) |
| 80 | TCP | osTicket |

## Phase 1 verification

```powershell
ipconfig /all          # DHCP Server and DNS Server must both be 192.168.100.5
nslookup lcf.local
Resolve-DnsName _ldap._tcp.dc._msdcs.lcf.local -Type SRV
Test-ComputerSecureChannel -Verbose
gpresult /r
net use E: \\LCF-DC01\Engineering
```
