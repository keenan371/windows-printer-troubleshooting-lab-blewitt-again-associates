# Your Honor, We Can't Print!
### Windows Printer Troubleshooting, Networking & Remote IT Support Lab
**Keenan McGriff | Technical case study**

<p align="center"><img src="assets/hero-wallpaper.png" alt="Courtroom hero art" width="85%"></p>

> **Incident scenario:** I designed this lab around a fictional support incident: Blewitt, Again & Associates LLP contacts BlueHippoCyber after a printing failure threatens an upcoming court hearing. Support ticket BHC-001 tracks diagnosis, remediation and verification in an isolated Windows 11 virtual environment.

**Status:** Lab exercises completed · First run 2026-12-04 2:12–2:26 AM ET · **Evidence re-walk 10:45–11:18 AM ET** (16 real screenshots + transcripts)

**Project documentation:** [Reproduction walkthrough](WALKTHROUGH.md) · [Evidence checklist](EVIDENCE_CHECKLIST.md) · [Execution log](LAB_LOG.md)

---

## Why I built this lab

I built this lab to demonstrate my technical support and troubleshooting skills. Knowing the answer to a technical question is one thing. Knowing how to apply that knowledge when something breaks is another.

I chose a fictional law firm and added a little humor to make the experience more engaging, but the technical problems are real and can happen in any business.

Through this lab, I demonstrate my approach to diagnosing printer failures, troubleshooting Windows services, identifying network issues, restoring functionality and documenting resolutions.

I wanted to show what I can do, not simply tell people what I know.


## Methodology and execution
- The environment is a Windows 11 VM in VirtualBox; the client scenario is fictional.
- I directed the lab scope and environment setup. AI-assisted automation executed and captured portions of the troubleshooting exercises remotely over SSH, including unattended runs. The repository preserves actual VM outputs, screenshots and transcripts.
- **Why SSH:** remote support is part of the job, and setting it up taught me a real lesson about firewall profiles (Windows' SSH rule only allows *Private* networks, and the VM was on *Public*). See [WALKTHROUGH Part B](WALKTHROUGH.md#part-b-optional-remote-access-with-openssh-and-why-i-used-it).
- The walkthrough provides a reproducible procedure for independent hands-on practice.

---

## Evidence at a glance

This case study demonstrates transferable Windows help desk and remote printer support skills. The recorded exercises use a file-backed printer, not physical Canon hardware.

| Evidence | Demonstrated outcome |
|---|---|
| [Driver diagnosis](evidence/screenshots/02-diagnose-missing-pdf-driver.png) | Isolate a missing driver despite an enabled Windows feature |
| [Printer creation](evidence/screenshots/03-build-printer.png) | Configure a driver, port and logical printer |
| [Spooler failure](evidence/screenshots/05-spooler-stopped-failure.png) and [recovery](evidence/screenshots/06-spooler-fixed-reprint.png) | Diagnose and restore printing services |
| [Paused queue](evidence/screenshots/07b-queue-gui-paused.png) and [recovery](evidence/screenshots/08-queue-resumed.png) | Restore queued jobs before considering destructive cleanup |
| [DNS failure](evidence/screenshots/11b-dns-broken.png) and [recovery](evidence/screenshots/12-dns-fixed.png) | Distinguish IP connectivity from name resolution |
| [Final verification](evidence/screenshots/14-final-verification.png) | Confirm service, queue and network recovery |

For interview fundamentals, customer support workflows and hardware troubleshooting procedures, see the [technical support competency guide](03_CANON_JD_MAPPING.md). Procedures not executed in the VM are explicitly identified there.

## Technical competencies covered
| Skill | Where | Help-desk use |
|---|---|---|
| Remote support over SSH + PowerShell | All chapters | Fix a PC without walking to it |
| Reading `Get-Printer`, drivers, ports | Ch1, Ch2 | "Is the printer even installed?" |
| Installing a built-in driver + creating a printer | Ch1 | Rebuild a missing printer |
| Print Spooler stop/start/startup type | Ch1B, Ch2 | #1 classic "can't print" fix |
| Clearing a stuck print queue | Ch2 | Jobs stuck "Printing…" forever |
| Event Viewer / PrintService log (Event 307) | Ch1–5 | Verify Windows print pipeline completion (not physical output) |
| IP, subnet mask, gateway, DHCP vs static | Ch3 | Interview networking basics |
| Layered ping testing | Ch3 | Find *which* layer is broken |
| Firewall profiles (Public vs Private) | Setup | Why remote access was blocked |
| Ticket documentation + verification | Ticket | Clean handoff and escalation |

---

## Lab environment
<p align="center"><img src="assets/architecture.svg" alt="Lab architecture diagram" width="90%"></p>

| Thing | Real value |
|---|---|
| Hypervisor | Oracle VirtualBox on the technician's laptop (no software installed on the host) |
| VM | `BHC-WIN11-PRINTLAB`, Windows 11 Enterprise LTSC **90-day evaluation**, build 26100 |
| Size | 4 GB RAM · 2 vCPU · 80 GB disk · EFI · NAT network |
| Remote access | Built-in Windows OpenSSH Server, key login, host `127.0.0.1:2223` → VM port 22 |
| "Paper" | A printer port that writes to a file: `C:\BHC\PrintOutput\BlewittCourtroom.prn` |
| Safety | VirtualBox snapshots before every break (`00-clean-install` … `99-case-dismissed`) |

Evidence: [`13-why-openssh.png`](evidence/screenshots/13-why-openssh.png)

**Setup surprise (real):** SSH was installed and running but connections hung. `Get-NetFirewallRule` showed Windows' SSH rule only works on **Private** networks, and the VM's network was **Public**. Fix: a rule allowing TCP 22 on any profile. Lesson: *firewall profile matters.*

---

## Incident 1: The Courtroom Crisis | Printer installation and driver troubleshooting
<img src="assets/scene-01-courtroom-crisis.png" alt="Chapter 1 art" width="70%">

**Incident 1A (REAL, not staged): no printers at all**
```powershell
Get-Printer                      # list printers  → nothing
(Get-Printer | Measure-Object).Count   # → 0
Get-Service Spooler              # → Running, Automatic
Get-WindowsOptionalFeature -Online -FeatureName Printing-PrintToPDFServices-Features   # → Enabled (!)
Get-PrinterDriver                # "Microsoft Print To PDF" driver is missing
Get-ChildItem C:\Windows\INF -Filter 'prnms009*'   # PDF driver file: not on disk
```
**What it means:** the spooler was fine. Windows *said* Print-to-PDF was on, but its driver files were never installed. First try (turn the feature off and on) failed with **0x800f0922** and left Windows waiting on a restart that hung. The VM was restored from a snapshot before an alternative remediation:

```powershell
Add-PrinterDriver -Name 'Generic / Text Only'     # built-in driver (prnge001.inf), nothing downloaded
Add-PrinterPort  -Name 'C:\BHC\PrintOutput\BlewittCourtroom.prn'
Add-Printer -Name 'Blewitt-Courtroom-Printer' -DriverName 'Generic / Text Only' -PortName 'C:\BHC\PrintOutput\BlewittCourtroom.prn'
```
Result: `Blewitt-Courtroom-Printer · Generic / Text Only · Normal` · Count: **1**

**Baseline print (prove "working" before breaking):**
```powershell
wevtutil sl Microsoft-Windows-PrintService/Operational /e:true   # turn on the print log
Get-Content C:\BHC\Motion_to_Suppress_DRAFT.txt | Out-Printer -Name 'Blewitt-Courtroom-Printer'
```
Real log: `Event 307 · 2:17:41 AM · "...was printed on Blewitt-Courtroom-Printer... Pages printed: 1"`. The output file contains `MOTION TO SUPPRESS BREATH TEST RESULTS (SYNTHETIC TEST DOCUMENT)`.

**Incident 1B (staged): the spooler goes down**
```powershell
Stop-Service Spooler -Force
Get-Content ... | Out-Printer ...   # ERROR: Settings to access printer 'Blewitt-Courtroom-Printer' are not valid.
Get-Printer                         # ERROR: The spooler service is not reachable.
```
That first error is what a user sees. It sounds like a printer settings problem, but the real cause is the stopped service.

<img src="evidence/screenshots/05-spooler-stopped-failure.png" alt="Real screenshot: spooler stopped, printing fails" width="80%">

**Log proof of the root cause (re-walk):** Event **219**: *"Copying printer driver package … prnms009.Inf failed … HRESULT 0x800F024B"*. Windows retries the missing PDF driver every time the spooler starts.

Details: [`troubleshooting/CH1_courtroom_crisis.md`](troubleshooting/CH1_courtroom_crisis.md) · Re-walk evidence: [01](evidence/screenshots/01-start-no-printers.png) · [02](evidence/screenshots/02-diagnose-missing-pdf-driver.png) · [03](evidence/screenshots/03-build-printer.png) · [04](evidence/screenshots/04-baseline-print.png) · [05](evidence/screenshots/05-spooler-stopped-failure.png)

---

## Incident 2: The Usual Suspects | Print Spooler and queue management
<img src="assets/scene-02-usual-suspects.png" alt="Chapter 2 art" width="70%">

**Fix the spooler**
```powershell
Get-Service Spooler                         # Stopped
Start-Service Spooler
Set-Service Spooler -StartupType Automatic  # comes back after reboot
```
Verified: reprint → `Event 307 · 2:19:39 AM`.

**Incident 2 (staged): stuck queue.** The exercise paused the printer and submitted three synthetic documents.
```
Name                      PrinterStatus JobCount
Blewitt-Courtroom-Printer        Paused        3
spool\PRINTERS: FP00001.SPL 2088 · FP00002.SPL 2088 · FP00003.SPL 2104
```
**Fix (Queue remediation):**
```powershell
Stop-Service Spooler -Force
Get-ChildItem C:\Windows\System32\spool\PRINTERS | Remove-Item -Force   # files left: 0
Start-Service Spooler
# resume printer (WMI Resume → ReturnValue 0)
```
Verified: `PrinterStatus Normal · JobCount 0` · test print `Event 307 · 2:21:19 AM`.
**Operational caution:** In a real office, deleting spool files deletes **everyone's** waiting jobs. Tell users first.

**Re-walk adds the gentle fix first:** *Resume* the printer → all 3 jobs printed (3× Event 307 at 11:02:10), nobody's documents lost. Clear the spool folder only when resume fails.

<img src="evidence/screenshots/07b-queue-gui-paused.png" alt="Real screenshot: Windows print queue window showing Paused, 3 documents in queue" width="80%">

Details: [`troubleshooting/CH2_usual_suspects.md`](troubleshooting/CH2_usual_suspects.md) · Re-walk evidence: [06](evidence/screenshots/06-spooler-fixed-reprint.png) · [07](evidence/screenshots/07-queue-paused.png) · [08](evidence/screenshots/08-queue-resumed.png) · [09](evidence/screenshots/09-clear-jammed-queue.png) · [10](evidence/screenshots/10-config-and-logs.png)

---

## Incident 3: The Network Witness | TCP/IP, DHCP, DNS and connectivity
<img src="assets/scene-03-network-witness.png" alt="Chapter 3 art" width="70%">
<p align="center"><img src="assets/network-diagram.svg" alt="Router vs switch and lab network diagram" width="90%"></p>

| What | Real value from `ipconfig /all` | Technical purpose |
|---|---|---|
| IPv4 address | `10.0.2.15` | Host IPv4 address |
| Subnet mask | `255.255.255.0` (/24) | Local subnet |
| Default gateway | `10.0.2.2` | Default route |
| DHCP enabled / server | `Yes` / `10.0.2.2` | Automatic address assignment |
| DNS server | `192.168.1.1` | Name resolution |
| MAC (VM / gateway) | `08-00-27-7C-55-C4` / `52-55-0a-00-02-02` | Link-layer identifier |

**Router vs switch:** a **switch** connects devices *inside one network* and delivers by MAC address. A **router** connects *different networks* (office ↔ internet) and delivers by IP address. A home "router" box is usually router + switch + Wi-Fi in one. In this lab, VirtualBox NAT plays router and DHCP server. There's no separate physical switch.

**Layered ping test, from inside out (all real):**
| Step | Target | Result | If it failed… |
|---|---|---|---|
| 1 | `127.0.0.1` loopback | 0 ms Pass | Windows network stack broken |
| 2 | `10.0.2.15` (me) | 0 ms Pass | adapter/IP problem |
| 3 | `10.0.2.2` gateway | 1 ms Pass | cable / Wi-Fi / switch / router |
| 4 | `8.8.8.8` internet | 29–34 ms Pass | router or ISP |
| 5 | `microsoft.com` name | 150.171.109.115 Pass | **DNS** |
| 6 | port 443 | `TcpTestSucceeded: True` Pass | firewall / service |

**DHCP → static → DHCP (real):**
```
2:24:55 BEFORE   10.0.2.15/24  PrefixOrigin Dhcp     DHCP Enabled
2:25:09 STATIC   10.0.2.15/24  PrefixOrigin Manual   DHCP Disabled   ping gateway True · ping 8.8.8.8 True
2:25:24 DHCP     10.0.2.15/24  PrefixOrigin Dhcp     DHCP Enabled    new lease 2:25:27 · ping 8.8.8.8 True
```
Why printers usually get a **static IP or DHCP reservation**: if a printer's address changes, every PC pointing at the old address can't find it.

**DNS incident (re-walk, real):** I pointed DNS at a dead server, but websites *still* loaded. Windows had a second DNS server on **IPv6** and quietly used it. After breaking both: `ping 8.8.8.8` Pass, `example.org` Fail *"No such host is known"*, which means it's a DNS problem. Reset + flush fixed it (port 443 `True`). **Lesson: check every DNS server, IPv6 included.**

<img src="evidence/screenshots/11b-dns-broken.png" alt="Real screenshot: IP works, name fails" width="80%">

Details: [`troubleshooting/CH3_network_witness.md`](troubleshooting/CH3_network_witness.md) · Re-walk evidence: [11a](evidence/screenshots/11a-dns-ipv6-fallback.png) · [11b](evidence/screenshots/11b-dns-broken.png) · [12](evidence/screenshots/12-dns-fixed.png)

---

## Incident 4: The Printer That Wasn't There | USB, Ethernet and wireless printers
<img src="assets/scene-04-printer-not-there.png" alt="Chapter 4 art" width="70%">

**Status: explained, not run.** This lab has no network printer, and the scope was trimmed to the 45-minute version, so the dead-IP-port demo (`Test-NetConnection <ip> -Port 9100`) was **not performed**. No results are claimed. How the three connection types work:

| Type | How it connects | Common failure | First checks |
|---|---|---|---|
| **USB** | Cable straight to one PC. Port shows as `USB001` | Driver missing, cable/port | Device Manager, reseat cable, reinstall driver |
| **Ethernet** | Cable to the switch, needs an IP | Printer IP changed (DHCP), wrong subnet | Printer's config page IP → `ping` → `Test-NetConnection IP -Port 9100` |
| **Wi-Fi** | Printer joins the router (WPS or its control panel) | On guest network or different band/subnet | Same as Ethernet, plus which Wi-Fi it joined |

---

## Incident 5: Case Dismissed | Final verification and ticket resolution
<img src="assets/scene-05-case-dismissed.png" alt="Chapter 5 art" width="70%">

**Final verification (real, 2:26:29 AM):**
```
Spooler   Running  Automatic
Blewitt-Courtroom-Printer  Generic / Text Only  Normal
Event 307 · 2:26:32 AM · Document 3 ... Pages printed: 1
Output contains: MOTION TO SUPPRESS BREATH TEST RESULTS (SYNTHETIC TEST DOCUMENT)
Network: PrefixOrigin Dhcp · internet reachable True
Total "printed" (307) events: 4
```
Snapshot saved: `99-case-dismissed`.

**Re-walk final check (11:17:44 AM):** Spooler `Running/Automatic` · printer `Normal 0` · final page printed · **Event 307 at 11:17:51** · `DHCP: Enabled`.

<img src="evidence/screenshots/14-final-verification.png" alt="Real screenshot: final verification" width="80%">

---

## Support ticket
<img src="assets/scene-06-ticket-resolved.png" alt="Ticket resolved art" width="55%">

Full ticket: [`support-tickets/BHC-001.md`](support-tickets/BHC-001.md). Status **Resolved**.

---

## Command reference
[`COMMANDS.md`](COMMANDS.md) lists each command, what it does, and why. The runnable copy is [`scripts/lab-commands.ps1`](scripts/lab-commands.ps1).

---

## Scope limitations
- A **physical printer** (paper jams, toner/ink, print heads, firmware, control panel)
- **USB** and **Wi-Fi** printer setup (no hardware), and the **network printer** demo (Ch4)
- **Canon-specific** drivers and tools, and **Mac**
- A live **phone call** with a customer
- **Print to PDF:** this evaluation image's PDF driver files were missing, so the lab used Windows' built-in *Generic / Text Only* driver printing to a file instead
- The commands were sent over SSH with AI-assisted automation (see [Methodology and execution](#methodology-and-execution)). The walkthrough documents the procedure for manual reproduction.
- Service start/stop events (7036) didn't appear in this build's System log, so the timing came from PrintService events instead

---

## Lessons learned
See [`lessons-learned.md`](lessons-learned.md).

<img src="assets/scene-07-lessons-learned.png" alt="Lessons learned art" width="60%">

---

## References
- Microsoft Learn, PrintManagement module (Get-Printer, Add-Printer, Add-PrinterDriver, Add-PrinterPort, Get-PrintJob): https://learn.microsoft.com/powershell/module/printmanagement/
- Microsoft Learn, Out-Printer: https://learn.microsoft.com/powershell/module/microsoft.powershell.utility/out-printer
- Microsoft Learn, Get-WinEvent: https://learn.microsoft.com/powershell/module/microsoft.powershell.diagnostics/get-winevent
- Microsoft Learn, NetTCPIP / Set-NetIPInterface / New-NetIPAddress: https://learn.microsoft.com/powershell/module/nettcpip/
- Microsoft Learn, Test-NetConnection: https://learn.microsoft.com/powershell/module/nettcpip/test-netconnection
- Microsoft Learn, Get started with OpenSSH for Windows: https://learn.microsoft.com/windows-server/administration/openssh/openssh_install_firstuse
- Microsoft Evaluation Center, Windows 11 Enterprise: https://www.microsoft.com/en-us/evalcenter/download-windows-11-enterprise
- VirtualBox manual, NAT networking and port forwarding: https://www.virtualbox.org/manual/
- Canon ITS public job postings for *Technical Printer Support Representative I* (duties summarized in [`03_CANON_JD_MAPPING.md`](03_CANON_JD_MAPPING.md))

---
<sub>Story, characters and firm are fictional. Art: AI-generated scene illustrations, kept separate from real screenshots and outputs. Built by Keenan McGriff · BlueHippoCyber.</sub>
