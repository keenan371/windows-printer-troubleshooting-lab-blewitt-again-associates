# Windows Printer Troubleshooting | Reproducible Lab Walkthrough

I designed this walkthrough for anyone learning printer support, whether troubleshooting at home, supporting an office or preparing for a help desk interview. The recorded outputs are from the December 4, 2026 lab run; your environment may produce different addresses, timestamps or initial printer configurations. The exercises used AI-assisted remote execution, and the steps below allow independent manual reproduction.

> **Story vs. real:** the law firm (Blewitt, Again & Associates LLP) and its "court exhibits" are made up. The Windows computer, commands, errors and logs are real.

---

## Contents
- [What you need](#what-you-need)
- [Part A: Build the lab computer](#part-a-build-the-lab-computer)
- [Part B (optional): Remote access with OpenSSH, and why I used it](#part-b-optional-remote-access-with-openssh-and-why-i-used-it)
- [Part C: The lab, steps 1–15](#part-c-the-lab-steps-115)
- [Part D: Clean up](#part-d-clean-up)
- [Quick fix cheat sheet](#quick-fix-cheat-sheet)

---

## What you need
| Item | Why | Cost |
|---|---|---|
| A PC with 16 GB RAM (8 GB works, slower) | Runs the virtual computer | — |
| [Oracle VirtualBox](https://www.virtualbox.org/) | Makes a "computer inside your computer" you can break safely | Free |
| [Windows 11 Enterprise evaluation ISO](https://www.microsoft.com/en-us/evalcenter/download-windows-11-enterprise) | The operating system | Free for 90 days |
| About 2 hours the first time | Install ~45 min, lab ~45 min | — |

**Key words (plain English)**
- **VM (virtual machine):** an isolated virtual computer that can be restored to a snapshot.
- **Snapshot:** a save point for the VM. Take one before you break anything.
- **Print Spooler:** the Windows service that manages print jobs and queues.
- **Driver:** a translator between Windows and a specific printer model.
- **Port:** *where* the print job goes: a USB cable, a network address, or (in this lab) a file.
- **Event 307:** the line Windows writes in its print log when a document **really** printed. It verifies completion within the Windows print pipeline, not physical paper output.

---

## Part A: Build the lab computer
1. **Create the VM** in VirtualBox: *New* → name `BHC-WIN11-PRINTLAB` → pick the Windows 11 ISO → **4 GB RAM, 2 CPUs, 80 GB disk**, EFI on. Network: **NAT** (the default).
2. **Install Windows 11.** Make a local account (this lab used `bhcadmin`). Use your own password and write it somewhere safe. Don't put it in your notes or screenshots.
3. **Take a snapshot:** VirtualBox → *Machine → Take Snapshot* → `00-clean-install`.
4. **Open admin PowerShell:** Start → type `PowerShell` → right-click → **Run as administrator** → click *Yes*.
   - Most commands below need admin rights. If you get "Access is denied", you're not in an admin window.
5. **Take another snapshot:** `01-lab-ready`.

> 💡 *Why a VM?* A help-desk tech should never practice breaking things on a real person's PC. A snapshot gives you an "undo" for the whole computer.

---

## Part B (optional): Remote access with OpenSSH, and why I used it
**You don't need this part.** Typing the commands in Part C into the VM's own PowerShell window works exactly the same.

**Why I used it:** to get the test environment ready fast and capture clean, copy-paste-able output for every step, the commands in this run were sent **over SSH from the host laptop** (AI-assisted automation, run under my supervision). Every command is shown on screen in the VM and saved in a transcript, so nothing is hidden. The documented procedure can be reproduced manually.

It's also a real help-desk skill: remote support means fixing a PC without walking to it.

```powershell
# In the VM, admin PowerShell
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0   # install the SSH server (built into Windows)
Start-Service sshd
Set-Service sshd -StartupType Automatic
```
Then in VirtualBox: *Settings → Network → Advanced → Port Forwarding* → host `127.0.0.1:2223` → guest port `22`.

**Unexpected finding:** SSH was running but every connection hung. The cause:

| Firewall rule | Allowed on | The VM's network was |
|---|---|---|
| `OpenSSH-Server-In-TCP` (Windows' own) | **Private** only | **Public** |

So the fix was one more rule that allows port 22 on **any** profile:
```powershell
New-NetFirewallRule -Name BHC-SSH-In -DisplayName "BHC lab SSH (port 22)" -Direction Inbound -Protocol TCP -LocalPort 22 -Action Allow -Profile Any
```
Login uses an SSH **key** (`ssh-ed25519`, name `bhc-vm-connector`), not a password.

📸 Proof: [`13-why-openssh.png`](evidence/screenshots/13-why-openssh.png)

> ⚠️ **On a real client PC, don't leave this open.** Remove it when you're done:
> `Remove-NetFirewallRule -Name BHC-SSH-In; Stop-Service sshd; Set-Service sshd -StartupType Disabled`

---

## Part C: The lab, steps 1–15
Each step follows the same pattern: **type this → you should see → what it means → if yours is different.**

### Step 1: Starting point (are there any printers?)
```powershell
Get-Printer | Format-Table Name,DriverName,PortName -AutoSize
"Printers found: " + (Get-Printer | Measure-Object).Count
Get-Service Spooler | Format-Table Status,Name,StartType -AutoSize
```
**Recorded lab result:**
```
Printers found: 0
 Status Name    StartType
Running Spooler Automatic
```
**What it means:** the Print Spooler is running, but there are **zero printers**. On a fresh Windows 11 you'd normally see *Microsoft Print to PDF*. Something's missing.
📸 [`01-start-no-printers.png`](evidence/screenshots/01-start-no-printers.png)

### Step 2: Find out why there are no printers
```powershell
Get-WindowsOptionalFeature -Online -FeatureName Printing-PrintToPDFServices-Features | Format-List FeatureName,State
Test-Path C:\Windows\INF\prnms009.inf
Get-PrinterDriver | Format-Table Name,MajorVersion -AutoSize
```
**Recorded lab result:**
```
State : Enabled
False
(no "Microsoft Print To PDF" driver in the list)
```
**What it means:** Windows **says** Print-to-PDF is turned on, but its driver file (`prnms009.inf`) **is not on the disk**. The setting is on, but the part it needs is gone. The log backs this up. Later in the lab, Windows logged **Event 219**: *"Copying printer driver package … prnms009.Inf failed … HRESULT 0x800F024B"*. It keeps trying and failing every time the spooler starts.

**Initial remediation attempt and rollback:** turning the feature off and on failed with error **0x800f0922** and left Windows stuck waiting on a restart. The VM was restored from a snapshot. Lesson: *don't fight a broken component when Windows already has a working one built in.*
📸 [`02-diagnose-missing-pdf-driver.png`](evidence/screenshots/02-diagnose-missing-pdf-driver.png) · first-run screenshots in [`screenshots/`](screenshots/) (`ch1-*`)

### Step 3: Build a working printer from built-in parts
```powershell
wevtutil sl Microsoft-Windows-PrintService/Operational /e:true      # turn ON the print log (off by default)
Add-PrinterDriver -Name "Generic / Text Only"                        # a driver already inside Windows
New-Item C:\BHC\PrintOutput -ItemType Directory -Force               # folder for our "paper"
Add-PrinterPort -Name "C:\BHC\PrintOutput\BlewittCourtroom.prn"      # a port that writes to a file
Add-Printer -Name "Blewitt-Courtroom-Printer" -DriverName "Generic / Text Only" -PortName "C:\BHC\PrintOutput\BlewittCourtroom.prn"
Get-Printer | Format-Table Name,DriverName,PortName,PrinterStatus -AutoSize
```
**Recorded lab result:**
```
Blewitt-Courtroom-Printer Generic / Text Only C:\BHC\PrintOutput\BlewittCourtroom.prn  Normal
```
**What it means:** a printer = **driver** (translator) + **port** (destination). I used a file-backed port because no physical printer was available. Whatever "prints" lands in that file, and the output can be inspected to verify printing.
📸 [`03-build-printer.png`](evidence/screenshots/03-build-printer.png)

### Step 4: Baseline print (prove it works *before* you break it)
```powershell
"BLEWITT, AGAIN & ASSOCIATES LLP (fictional)","EXHIBIT A - Baseline test page","Printed: $(Get-Date)" | Out-Printer -Name "Blewitt-Courtroom-Printer"
Start-Sleep 4
Get-Content C:\BHC\PrintOutput\BlewittCourtroom.prn
Get-WinEvent -LogName Microsoft-Windows-PrintService/Operational -MaxEvents 20 | Where-Object Id -eq 307 | Select-Object -First 1 | Format-List TimeCreated,Id,Message
```
**Recorded lab result:**
```
EXHIBIT A - Baseline test page
TimeCreated : 12/4/2026 10:54:11 AM
Id          : 307
Message     : Document 2, Print Document owned by bhcadmin ... was printed on Blewitt-Courtroom-Printer ... Pages printed: 1.
```
**What it means:** two kinds of proof. The **output file** has our text, and **Event 307** says Windows finished the job. Take snapshot `04-printer-working-baseline` now.
📸 [`04-baseline-print.png`](evidence/screenshots/04-baseline-print.png)

### Step 5: INCIDENT. The Print Spooler goes down
```powershell
Stop-Service Spooler -Force                                   # staged service outage
Get-Service Spooler | Format-Table Status,Name,StartType -AutoSize
Get-Printer
"EXHIBIT B - should fail" | Out-Printer -Name "Blewitt-Courtroom-Printer"
```
**Recorded lab result:**
```
Stopped Spooler Automatic
Get-Printer : The spooler service is not reachable.  Ensure the spooler service is running.
Settings to access printer 'Blewitt-Courtroom-Printer' are not valid.
```
**What it means:** look at the **last error**. It's what the *user* sees, and it blames "printer settings". The real cause is a stopped service. This is why techs check the spooler first, no matter what the error says.
📸 [`05-spooler-stopped-failure.png`](evidence/screenshots/05-spooler-stopped-failure.png)

### Step 6: FIX. Start the spooler, keep it on, reprint
```powershell
Start-Service Spooler
Set-Service Spooler -StartupType Automatic      # so it comes back after a reboot
Get-Service Spooler | Format-Table Status,Name,StartType -AutoSize
"EXHIBIT B - Reprint after spooler fix","Printed: $(Get-Date)" | Out-Printer -Name "Blewitt-Courtroom-Printer"
Start-Sleep 4
Get-WinEvent -LogName Microsoft-Windows-PrintService/Operational -MaxEvents 20 | Where-Object Id -eq 307 | Select-Object -First 1 | Format-List TimeCreated,Id
```
**Recorded lab result:** `Running Spooler Automatic`, the reprint in the output file, and **Event 307 at 10:57:22 AM**.
**Why `Set-Service … Automatic`?** If someone set the spooler to *Disabled*, starting it fixes today and it breaks again tomorrow. Fix the cause, not just the symptom.
📸 [`06-spooler-fixed-reprint.png`](evidence/screenshots/06-spooler-fixed-reprint.png)

### Step 7: INCIDENT. Printer paused, jobs stuck in line
```powershell
Get-CimInstance Win32_Printer | Where-Object Name -eq "Blewitt-Courtroom-Printer" | Invoke-CimMethod -MethodName Pause
1..3 | ForEach-Object { "EXHIBIT C-$_ - filed $(Get-Date)" | Out-Printer -Name "Blewitt-Courtroom-Printer" }
Get-Printer -Name "Blewitt-Courtroom-Printer" | Format-Table Name,PrinterStatus,JobCount -AutoSize
Get-PrintJob -PrinterName "Blewitt-Courtroom-Printer" | Format-Table Id,DocumentName,JobStatus,SubmittedTime -AutoSize
Get-ChildItem C:\Windows\System32\spool\PRINTERS | Format-Table Name,Length -AutoSize
```
**Recorded lab result:**
```
Blewitt-Courtroom-Printer  Paused  3
FP00001.SHD 0 · FP00001.SPL 2088 · FP00002.SHD 0 · FP00002.SPL 2088 · FP00003.SHD 0 · FP00003.SPL 2088
```
**What it means:** each job is two files in the spool folder. **`.SPL`** is the print data waiting to go. **`.SHD`** is the "shipping label" (who sent it, which printer). Paused printer means the jobs sit there forever.
**The user's view** (Settings → Printers → *Open print queue*): the window title says **"Blewitt-Courtroom-Printer - Paused"** and **"3 document(s) in queue"**.
📸 [`07-queue-paused.png`](evidence/screenshots/07-queue-paused.png) · [`07b-queue-gui-paused.png`](evidence/screenshots/07b-queue-gui-paused.png)

### Step 8: FIX (gentle). Resume the printer
```powershell
Get-CimInstance Win32_Printer | Where-Object Name -eq "Blewitt-Courtroom-Printer" | Invoke-CimMethod -MethodName Resume
Start-Sleep 8
Get-Printer -Name "Blewitt-Courtroom-Printer" | Format-Table Name,PrinterStatus,JobCount -AutoSize
Get-WinEvent -LogName Microsoft-Windows-PrintService/Operational -MaxEvents 40 | Where-Object { $_.Id -eq 307 -and $_.TimeCreated -gt (Get-Date).AddMinutes(-3) } | Format-Table TimeCreated,Id
```
**Recorded lab result:** `Normal 0`, and **three Event 307s at 11:02:10 AM**, one per stuck exhibit.
**What it means:** I recommend trying the least disruptive remediation first. Resuming keeps everyone's documents.
📸 [`08-queue-resumed.png`](evidence/screenshots/08-queue-resumed.png)

### Step 9: FIX (hard). Clear a jammed spool folder
Use this when resume doesn't work, for example when a corrupt job blocks everything behind it.
```powershell
Stop-Service Spooler -Force
Remove-Item C:\Windows\System32\spool\PRINTERS\* -Force
"Files left in spool folder: " + (Get-ChildItem C:\Windows\System32\spool\PRINTERS | Measure-Object).Count
Start-Service Spooler
Get-Printer -Name "Blewitt-Courtroom-Printer" | Format-Table Name,PrinterStatus,JobCount -AutoSize
```
**Recorded lab result:** `Paused 2` before → `Files left in spool folder: 0` → `Normal 0` after.
⚠️ **This deletes every waiting job for every user.** Tell people first, and ask them to resend.
📸 [`09-clear-jammed-queue.png`](evidence/screenshots/09-clear-jammed-queue.png)

### Step 10: Read the printer's setup and the log trail
```powershell
Get-Printer -Name "Blewitt-Courtroom-Printer" | Format-List Name,DriverName,PortName,Shared,Type,PrinterStatus
Get-PrinterDriver -Name "Generic / Text Only" | Format-List Name,MajorVersion,InfPath
Get-WinEvent -LogName Microsoft-Windows-PrintService/Operational -MaxEvents 6 | Format-Table TimeCreated,Id
```
**Observed events and interpretation:**
| ID | Real message (shortened) | Meaning |
|---|---|---|
| 800 | job spooled | the job entered the queue |
| 303 | *Printer … was paused* | the printer was paused |
| 304 | *Printer … was resumed* | the printer resumed processing |
| 219 | *Copying printer driver package … prnms009.Inf failed … 0x800F024B* | the missing PDF driver from Step 2 |
| 307 | *… was printed … Pages printed: 1* | **it really printed** |

📸 [`10-config-and-logs.png`](evidence/screenshots/10-config-and-logs.png)

### Step 11: INCIDENT. "The internet works but websites don't" (DNS)
**First try, and the surprise:**
```powershell
Set-DnsClientServerAddress -InterfaceAlias Ethernet -ServerAddresses 10.0.2.99   # a DNS server that doesn't exist
Clear-DnsClientCache
Test-Connection 8.8.8.8 -Count 2          # works (36 ms)
Resolve-DnsName microsoft.com             # ...STILL WORKS?!
```
Names still resolved. `Get-DnsClientServerAddress` showed why: the PC also had an **IPv6** DNS server (`fd17:625c:f037:2::3`, from VirtualBox). When the IPv4 one died, Windows quietly used the IPv6 one.
📸 [`11a-dns-ipv6-fallback.png`](evidence/screenshots/11a-dns-ipv6-fallback.png)

**Second try (break both):**
```powershell
Set-DnsClientServerAddress -InterfaceAlias Ethernet -ServerAddresses 10.0.2.99,fd17:625c:f037:2::99
Clear-DnsClientCache
Test-Connection 8.8.8.8 -Count 2          # still works
Resolve-DnsName example.org               # timeout
Test-Connection example.org -Count 1      # "No such host is known"
```
**What it means:** **ping by IP works, ping by name fails = DNS problem.** This is a useful distinction when diagnosing reported internet outages. Lesson from the surprise: **check every DNS server the PC has, IPv6 included.**
📸 [`11b-dns-broken.png`](evidence/screenshots/11b-dns-broken.png)

### Step 12: FIX. DNS back to automatic
```powershell
Set-DnsClientServerAddress -InterfaceAlias Ethernet -ResetServerAddresses
ipconfig /flushdns
Resolve-DnsName microsoft.com -Type A
Test-NetConnection microsoft.com -Port 443
```
**Recorded lab result:** DNS back to `192.168.1.1`, `microsoft.com → 150.171.109.71`, `TcpTestSucceeded : True`.
📸 [`12-dns-fixed.png`](evidence/screenshots/12-dns-fixed.png)

### Step 13: IP, subnet, gateway, DHCP (from the first run)
See [`troubleshooting/CH3_network_witness.md`](troubleshooting/CH3_network_witness.md) for the real `ipconfig /all` breakdown, the layered ping test (loopback → self → gateway → internet → DNS → port), and the DHCP → static → DHCP switch. Printers should get a **static IP or a DHCP reservation**, so their address never moves.

### Step 14: How the lab was driven remotely
Covered in [Part B](#part-b-optional-remote-access-with-openssh-and-why-i-used-it). 📸 [`13-why-openssh.png`](evidence/screenshots/13-why-openssh.png)

### Step 15: Final verification (case dismissed)
```powershell
Get-Service Spooler | Format-Table Status,Name,StartType -AutoSize
Get-Printer | Format-Table Name,DriverName,PrinterStatus,JobCount -AutoSize
"FINAL - Order of the Court, test page" | Out-Printer -Name "Blewitt-Courtroom-Printer"; Start-Sleep 4
Get-WinEvent -LogName Microsoft-Windows-PrintService/Operational -MaxEvents 5 | Where-Object Id -eq 307 | Select-Object -First 1 | Format-List TimeCreated,Id
"DHCP: " + (Get-NetIPInterface -InterfaceAlias Ethernet -AddressFamily IPv4).Dhcp
```
**Recorded lab result:** `Running Automatic` · `Normal 0` · **Event 307 at 11:17:51 AM** · `DHCP: Enabled` · IP `10.0.2.15`.
Take snapshot `99-case-dismissed`. Close the ticket ([`support-tickets/BHC-001.md`](support-tickets/BHC-001.md)).
📸 [`14-final-verification.png`](evidence/screenshots/14-final-verification.png)

---

## Part D: Clean up
- Roll back to `00-clean-install` to run the lab again from scratch.
- If you used Part B, remove SSH (command in Part B).
- The Windows evaluation expires after 90 days. Delete the VM when done.

## Quick fix cheat sheet
| Symptom the user reports | First check | Fix |
|---|---|---|
| "Settings to access printer are not valid" | `Get-Service Spooler` | `Start-Service Spooler` + `Set-Service … Automatic` |
| Documents "stuck", nothing prints | `Get-Printer` → *Paused*? `Get-PrintJob` | Resume → if still stuck: stop spooler, clear `spool\PRINTERS`, start |
| No printers at all | `Get-PrinterDriver`, Event 219 | Reinstall driver / use a working built-in one |
| "Internet is down" | `ping 8.8.8.8` vs `ping google.com` | IP works, name fails → fix DNS, **check IPv6 DNS too** |
| Network printer vanished | printer's IP still the same? | Static IP / DHCP reservation, `Test-NetConnection <ip> -Port 9100` |

## How I documented the evidence
Each step ran in a visible PowerShell window on the VM's desktop. The window header shows the step name, computer name, user and **clock time**. VirtualBox then saved a screenshot of the VM's screen, and a transcript of the same window was saved to text. Helper script: [`scripts/evidence-capture-helper.ps1`](scripts/evidence-capture-helper.ps1). Transcripts: [`evidence/transcripts/`](evidence/transcripts/).
