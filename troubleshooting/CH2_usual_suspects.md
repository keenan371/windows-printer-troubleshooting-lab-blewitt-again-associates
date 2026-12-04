# Print Spooler, Queue, Drivers and Ports | The Usual Suspects

> **Story (fiction):** The judge lines up five suspects: Spooler, Queue, Driver, Port, Event Log.

## 1. Print Spooler service
| Command | Why | Real output |
|---|---|---|
| `Get-Service Spooler` | Is the Print Spooler running? | `Stopped / Automatic` |
| `Get-WinEvent System, SCM 7036` | When did it stop? | **No events found** (none logged in this build) |
| `Start-Service Spooler; Set-Service Spooler -StartupType Automatic` | Fix, and stay fixed after reboot | `Running / Automatic` |
| reprint + `Get-WinEvent PrintService/Operational` | Verify | Event 307, 2:19:39 AM, Pages printed: 1 |

## 2. Print queue (simulated incident)
Stage: printer paused (WMI `Pause`, ReturnValue 0) and 3 fictional exhibits printed. An additional `Suspend-PrintJob` command returned an error (wrong parameters).

Diagnosis:
```
Blewitt-Courtroom-Printer  Paused  JobCount 3
Jobs 3,4,5 "document" Normal 2:20:13–2:20:15 AM
spool\PRINTERS: FP00001.SHD 0, FP00001.SPL 2088, FP00002.SHD 0, FP00002.SPL 2088, FP00003.SHD 0, FP00003.SPL 2104
```
`.SPL` = the print data waiting. `.SHD` = the job's "shipping label" (who, which printer).

Recorded remediation: stop spooler → delete spool files (files left: 0) → start spooler → resume printer (ReturnValue 0).
Verify: `Normal / JobCount 0`, test print Event 307 at 2:21:19 AM.

## 3. Driver and port configuration
```
Drivers: Universal Print Class Driver (v4), Microsoft Virtual Print Class Driver (v4), Microsoft IPP Class Driver (v4),
         Microsoft enhanced Point and Print compatibility driver (v3, x2), Generic / Text Only (v3)
Ports:   COM1-4, FILE:, LPT1-3, PORTPROMPT:, C:\BHC\PrintOutput\BlewittCourtroom.prn
```
**Driver** = translator from Windows to the printer's language. **Port** = where the job goes: a file, a USB or LPT cable, or a network IP.

## 4. PrintService event logs
PrintService/Operational events seen: 800 Spooling job → 801 Printing job → 842 sent through print processor (winprint, error 0x0) → 805 Rendering → **307 printed**.
