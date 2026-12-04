# Chapter plan: play-by-play (commands explained)

Status key: **PLANNED** = not run yet. Results get pasted from the real VM only.
All commands run in **PowerShell (Admin)** inside the VM unless marked.

---
## Chapter 0: Pre-Trial (setup and speed). PLANNED
**Why:** a slow lab box makes a bad video. Fix performance first.
| Step | Command / action | What it does / why |
|---|---|---|
| 0.1 | Wait for first-boot work to finish (Task Manager → Performance, CPU under 10%) | New Windows runs a virus scan, search indexing and update checks for 30–60 min. That's the slowness Keenan sees. |
| 0.2 | `powercfg /setactive SCHEME_MIN` | Switches the VM to the High Performance power plan. |
| 0.3 | Settings → Accessibility → Visual effects → turn off Animation and Transparency | Less screen drawing, which matters because the VM has no real graphics card. |
| 0.4 | Host: power the VM off, then VirtualBox → Settings → System → Processor: 4 CPUs; Display → Video Memory 128 MB | More processors for the VM. The laptop has 28 threads, so this is safe. |
| 0.5 | Set the hero wallpaper (copied in through a VirtualBox shared folder, read-only) | Branding for the recording. |
| 0.6 | Snapshot `01-lab-ready` | A known-good restore point before we break anything. |

## Chapter 1: The Courtroom Crisis. PLANNED
| Step | Command | What it does / what the output means |
|---|---|---|
| 1.1 | `Get-Printer \| Format-Table Name,DriverName,PortName,PrinterStatus` | Lists every printer Windows knows about. We expect **Microsoft Print to PDF** on port `PORTPROMPT:`. If it's missing, that's a finding. |
| 1.2 | Create the synthetic documents (`Motion_to_Suppress_DRAFT.txt`) on the Desktop, then print from Notepad to PDF | **Baseline**: prove printing works before we break it. You can't call something broken without knowing what "working" looks like. |
| 1.3 | Open ticket BHC-001 (intake questions: what, when, error text, what changed, how many users) | Customer-support procedure: gather facts before touching anything. |
| 1.4 | `Stop-Service Spooler -Force` | **Simulates the outage.** The Print Spooler is the Windows service that receives every print job and hands it to the printer. No spooler, no printing. |
| 1.5 | Try to print again and capture the error | Evidence of the real failure the user would see. |

## Chapter 2: The Usual Suspects. PLANNED
| Step | Command | Meaning |
|---|---|---|
| 2.1 | `Get-Service Spooler` | `Status: Stopped` confirms suspect #1. |
| 2.2 | `Get-WinEvent -LogName System -MaxEvents 20 \| Where-Object ProviderName -eq 'Service Control Manager'` | Windows logs every service start and stop. Shows *when* the spooler stopped. |
| 2.3 | `Start-Service Spooler; Get-Service Spooler` | The fix: Status should read Running. |
| 2.4 | `Set-Service Spooler -StartupType Automatic` | Makes sure it comes back after a reboot. A common root cause is the startup type set to Disabled. |
| 2.5 | Second incident: pause the printer, then print 3 jobs. `Get-PrintJob -PrinterName "Microsoft Print to PDF"` | Shows the **stuck queue**: jobs sitting there, never printing. |
| 2.6 | Clear the stuck queue the support-desk way: `Stop-Service Spooler`, delete `C:\Windows\System32\spool\PRINTERS\*`, `Start-Service Spooler` | The textbook fix for a jammed queue. |
| 2.7 | `Get-PrinterDriver`, `Get-PrinterPort` | Driver = the translator between Windows and the printer model. Port = where the job is sent (a file, USB, or an IP address). |
| 2.8 | Event Viewer → Applications and Services → Microsoft → Windows → PrintService → **Operational** (enable it), then reprint. `Get-WinEvent -LogName Microsoft-Windows-PrintService/Operational -MaxEvents 10` | Event 307 = a document printed. This is the proof log. |

## Chapter 3: The Network Witness (networking fundamentals). PLANNED
| Step | Command | Meaning |
|---|---|---|
| 3.1 | `ipconfig /all` | Shows the IP address, **subnet mask**, default gateway, DNS servers, and **DHCP Enabled: Yes/No**. On VirtualBox NAT expect 10.0.2.15, mask 255.255.255.0, gateway 10.0.2.2, DHCP Yes. |
| 3.2 | Explainer: **IP** = the device's address. **Subnet mask** = which part of the address is "my street" (255.255.255.0 means the first 3 numbers are the street, so 10.0.2.x neighbors talk directly). **Gateway** = the router, the door off the street. | |
| 3.3 | Explainer: **Switch** connects devices *inside* one network (same street) and forwards by MAC address. **Router** connects *different* networks (your office to the internet) and forwards by IP. A home "router" box is usually router + switch + Wi-Fi in one. | Diagram: `assets/network-diagram.svg` |
| 3.4 | `ping 10.0.2.2` then `ping 8.8.8.8` then `ping google.com` | Tests in layers: the gateway, then the internet, then name lookup. Where it fails tells you which layer is broken. |
| 3.5 | **Break DNS:** `Set-DnsClientServerAddress -InterfaceAlias Ethernet -ServerAddresses 10.0.2.99` then `nslookup google.com` | Expected: `ping 8.8.8.8` works but `google.com` fails. Internet is fine, name lookup is broken, so it's a DNS problem. |
| 3.6 | **Fix:** `Set-DnsClientServerAddress -InterfaceAlias Ethernet -ResetServerAddresses`, `ipconfig /flushdns` | Back to the DNS server DHCP provides. |
| 3.7 | **Static IP:** `New-NetIPAddress -InterfaceAlias Ethernet -IPAddress 10.0.2.50 -PrefixLength 24 -DefaultGateway 10.0.2.2` | Printers usually get a static IP (or a DHCP reservation) so their address never changes. Prefix 24 = mask 255.255.255.0. |
| 3.8 | **Back to DHCP:** `Set-NetIPInterface -InterfaceAlias Ethernet -Dhcp Enabled`, `ipconfig /release`, `ipconfig /renew` | DHCP = the router hands out addresses automatically. Release and renew asks for a fresh one. |

## Chapter 4: The Printer That Wasn't There. PLANNED
**Honest setup:** no real network printer exists. We create a *real* Windows printer whose port points at `10.0.2.250`, an address with nothing behind it. That reproduces "printer offline / moved / changed IP," the most common network printer ticket.
| Step | Command | Meaning |
|---|---|---|
| 4.1 | `Add-PrinterPort -Name IP_10.0.2.250 -PrinterHostAddress 10.0.2.250` | A Standard TCP/IP port: jobs get sent over the network to that IP. |
| 4.2 | `Add-Printer -Name "Courtroom-Laser" -DriverName "Generic / Text Only" -PortName IP_10.0.2.250` | Uses a driver built into Windows. Nothing gets installed. |
| 4.3 | Print a document, then `Get-PrintJob -PrinterName Courtroom-Laser` | The job sits with an error status. |
| 4.4 | `Test-NetConnection 10.0.2.250 -Port 9100` | Port 9100 = RAW printing, the port most network printers listen on. `TcpTestSucceeded: False` means nothing answered, so the printer is unreachable. |
| 4.5 | Diagnosis tree: is the printer on? Same subnet? IP changed (DHCP gave it a new one)? Cable/Wi-Fi? | Then the **escalation note**: on-site or hardware checks we can't do remotely. |
| 4.6 | Resolution: remove the dead printer and its port, re-point to the correct IP (in a real office, the printer's printed config page shows its IP) | `Remove-Printer`, `Remove-PrinterPort` |
| 4.7 | Explainers: **USB** (direct cable, shows as port USB001, driver auto-installs); **Ethernet** (cable to the switch, needs an IP); **Wi-Fi** (printer joins the router by WPS or its control panel, needs an IP). Common Wi-Fi failure: the printer is on the guest network or a different band/subnet from the PC. | Not simulated: no hardware. |

## Chapter 5: Case Dismissed. PLANNED
- Print the court document successfully. Evidence: the PDF opens, plus PrintService event 307.
- `Get-Service Spooler` Running/Automatic, `Get-Printer` clean, the network back on DHCP.
- Close BHC-001 with root cause, fix, verification, prevention.
- Customer close-out message (plain English), plus escalation notes.
- Lessons learned and transferable help-desk skills.
- Snapshot `99-case-dismissed`.
