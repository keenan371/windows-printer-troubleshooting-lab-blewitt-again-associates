# TCP/IP, DHCP, DNS and Connectivity | The Network Witness

## 3.1 ipconfig /all (key lines)
```
Host Name: BHC-PRINTLAB · Intel(R) PRO/1000 MT Desktop Adapter · MAC 08-00-27-7C-55-C4
DHCP Enabled: Yes · IPv4 10.0.2.15 · Subnet 255.255.255.0
Lease Obtained Fri 1:51:51 AM · Expires Sat 1:56:26 AM
Default Gateway (IPv6 line shown): fe80::2%4 · IPv4 default route NextHop 10.0.2.2 (Get-NetRoute)
DHCP Server 10.0.2.2 · DNS Servers 192.168.1.1
```
## 3.3 ARP
`10.0.2.2 → 52-55-0a-00-02-02 dynamic`. ARP maps an IP to a MAC address. It's how the PC finds the router's network card on the local network.

## 3.5 Layered tests
loopback 0 ms · self 0 ms · gateway 1 ms · 8.8.8.8 29–34 ms · DNS microsoft.com → 150.171.109.115 · TCP 443 TcpTestSucceeded True.

## 3.6–3.8 DHCP → static → DHCP
Ran as a one-time scheduled task (SYSTEM), so changing the IP wouldn't cut the SSH session. Log: `C:\BHC\ch3-dhcp-static.log`.
```
2:24:55 BEFORE  10.0.2.15/24 Dhcp   · DHCP Enabled
2:25:09 STATIC  10.0.2.15/24 Manual · DHCP Disabled · ping gw True · ping 8.8.8.8 True
2:25:24 DHCP    10.0.2.15/24 Dhcp   · DHCP Enabled · Lease Obtained 2:25:27 · ping 8.8.8.8 True
```
Static was set to the **same** address on purpose. VirtualBox's port forward (SSH) targets 10.0.2.15, so a different static IP would have cut remote access. My takeaway is to plan address changes carefully when supporting a device remotely.

## Technical support interview review
- **IP address:** a device's address on a network.
- **Subnet mask:** splits the address into network part and host part. 255.255.255.0 = /24 = 254 usable hosts.
- **Default gateway:** the router address used to reach other networks.
- **DHCP:** automatically assigns IP, mask, gateway and DNS for a lease time. **Static:** set by hand. Printers and servers should be static or reserved.
- **DNS:** turns names into IPs. "Ping by IP works, by name fails" = DNS problem.
- **Switch:** same network, forwards by MAC (Layer 2). **Router:** between networks, forwards by IP (Layer 3).
