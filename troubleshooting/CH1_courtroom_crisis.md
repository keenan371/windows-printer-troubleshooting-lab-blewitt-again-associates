# Printer Installation and Driver Troubleshooting | The Courtroom Crisis

> **Fictional support scenario:** 8:30 AM. The legal assistant clicks Print and nothing happens. BlueHippoCyber connects remotely.

## Incident 1A: "There's no printer at all" (REAL, not staged)
I planned a simulated spooler outage, but the initial environment revealed an actual printer configuration fault.

### Step 1.1: Am I an administrator? What printers exist? Is the spooler running?
```powershell
([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole('Administrators')
Get-Printer | Format-Table Name,DriverName,PortName,PrinterStatus -AutoSize
Get-Service Spooler | Format-Table Name,Status,StartType -AutoSize
```
**Why:** fixing services needs admin rights, so confirm them first. `Get-Printer` lists every printer Windows knows about. The Spooler is the service that accepts print jobs.

**Real output** (`screenshots/ch1-01-no-printers.png`):
- Admin: `True`
- Get-Printer: **nothing returned**
- Spooler: `Running`, `Automatic`

**What it means:** the spooler is healthy, but there's no printer to send a job to. A user would see an empty printer list in the Print dialog. Lesson: "can't print" doesn't always mean the spooler.

### Step 1.1b/c: Count printers, check the Print-to-PDF feature, list drivers
```powershell
(Get-Printer | Measure-Object).Count
Get-WindowsOptionalFeature -Online | Where-Object FeatureName -like 'Printing*' | Format-Table FeatureName,State
Get-PrinterDriver | Format-Table Name
```
**Real output** (`screenshots/ch1-02-feature-enabled-but-no-pdf-driver.png`):
- Printer count: **0**
- `Printing-PrintToPDFServices-Features`: **Enabled**
- Drivers present: Universal Print Class Driver, Microsoft Virtual Print Class Driver, Microsoft IPP Class Driver, Microsoft enhanced Point and Print compatibility driver (x2). **"Microsoft Print To PDF" driver is missing.**

**What it means:** Windows *says* the feature is on, but its printer and driver never got created. This matches a known pattern where a feature is marked installed but its pieces are missing or broken.

### Step 1.2: Fix attempt, turn the feature off and back on
```powershell
Disable-WindowsOptionalFeature -Online -FeatureName Printing-PrintToPDFServices-Features -NoRestart
Enable-WindowsOptionalFeature  -Online -FeatureName Printing-PrintToPDFServices-Features -NoRestart
```
**Real output** (`screenshots/ch1-03-enable-error-0x800f0922.png`):
- Disable: `RestartNeeded : False`
- Enable: **failed, error code 0x800f0922**

### Step 1.2b: Check the state
**Real output** (`screenshots/ch1-04-disabled-restart-required.png`): `State: Disabled`, `RestartRequired: Possible`.

**What it means:** The feature operation returned 0x800f0922 and left a possible restart requirement; the error alone does not establish its cause. The removal has to finish with a restart before the feature can be added back. **Help-desk lesson: some fixes need a reboot. Tell the customer before you restart their machine.**

### Step 1.3: Restart (in progress)
`Restart-Computer -Force` was sent at 21:26. As of 21:28 the VM showed the desktop but wouldn't launch apps, which looks like a slow shutdown while Windows finishes the feature removal. **Not yet verified.**

## Original pending tasks (historical; see completed run below)
- [ ] After the restart: `Enable-WindowsOptionalFeature ... Printing-PrintToPDFServices-Features`, then `Get-Printer` should show "Microsoft Print to PDF"
- [ ] Synthetic court docs + baseline print to PDF
- [ ] Incident 1B: staged spooler outage (Stop-Service Spooler) + capture the user-facing error

---
## Completed remediation | December 4, 2026
- 01:33 Restored snapshot `02-toolkit-desktop` (before the feature toggle). The VM was healthy again, with the original problem still present.
- Headless SSH set up (see LAB_LOG). Re-checked over SSH: `Get-Printer` count **0**, Spooler Running/Automatic, PDF feature **Enabled**, drivers list has no "Microsoft Print To PDF".
- **Root cause found:** the PDF driver package isn't on disk. `C:\Windows\INF` has prnge001 and prnms002–015 but **no prnms009** (the Print-to-PDF driver). Toggling the feature had nothing to reinstall from, which explains 0x800f0922 and the hung restart.
- **Fix (no download, built-in parts):**
  - `Add-PrinterDriver 'Generic / Text Only'` → InfPath `...\prnge001.inf_amd64_2563056e8fb32eda\prnge001.inf`
  - `Add-PrinterPort 'C:\BHC\PrintOutput\BlewittCourtroom.prn'`
  - `Add-Printer 'Blewitt-Courtroom-Printer'` → Status Normal, count 1
  - Test: `Microsoft Virtual Print Class Driver` failed on a file port; `Universal Print Class Driver` and `Microsoft IPP Class Driver` worked. Those test printers were removed.
- **Baseline:** PrintService Operational log enabled. Printed `Motion_to_Suppress_DRAFT.txt` → Event 307 at 2:17:41 AM, file 349 bytes, contains the motion title.
- **Incident 1B:** `Stop-Service Spooler -Force` → print error "Settings to access printer 'Blewitt-Courtroom-Printer' are not valid."; `Get-Printer` error "The spooler service is not reachable."
