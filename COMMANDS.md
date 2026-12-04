# PowerShell and Networking Command Reference

| Command | What it does | Why I used it |
|---|---|---|
| `Get-Printer` | Lists installed printers | First check: is there a printer at all? |
| `Get-Service Spooler` | Shows the print service status | Check a common cause of printing failures |
| `Get-WindowsOptionalFeature -Online -FeatureName Printing-PrintToPDFServices-Features` | Shows whether Print-to-PDF is turned on | It said Enabled, but the driver was missing |
| `Get-PrinterDriver` | Lists installed printer drivers | Found the PDF driver was missing |
| `Get-ChildItem C:\Windows\INF -Filter 'prn*.inf'` | Lists driver setup files on disk | Proved the PDF driver package (prnms009) wasn't there |
| `Add-PrinterDriver -Name 'Generic / Text Only'` | Installs a built-in driver | Rebuild the printer without downloads |
| `Add-PrinterPort -Name 'C:\...\file.prn'` | Creates a port that writes to a file | Creates a verifiable file output |
| `Add-Printer -Name ... -DriverName ... -PortName ...` | Creates the printer | The fix for "no printer" |
| `wevtutil sl Microsoft-Windows-PrintService/Operational /e:true` | Turns on the print log | So Event 307 proves prints |
| `Out-Printer -Name ...` | Sends text to a printer | Baseline and verification prints |
| `Get-WinEvent -LogName Microsoft-Windows-PrintService/Operational` | Reads the print log | Event 307 records Windows print completion |
| `Stop-Service / Start-Service Spooler` | Stops or starts printing | Stage the outage, then fix it |
| `Set-Service Spooler -StartupType Automatic` | Starts the spooler at boot | Stops the problem coming back |
| `Get-PrintJob -PrinterName ...` | Lists jobs in the queue | See stuck jobs |
| `Win32_Printer Pause / Resume` (via `Invoke-CimMethod`) | Pauses or resumes a printer | Stage and undo the stuck queue |
| `Remove-Item C:\Windows\System32\spool\PRINTERS\*` | Deletes waiting spool files | Classic stuck-queue fix (spooler stopped first) |
| `ipconfig /all` | Full IP details | IP, mask, gateway, DHCP, DNS, MAC |
| `Get-NetIPConfiguration`, `Get-NetIPAddress`, `Get-NetRoute` | The PowerShell way to see IP settings | PrefixOrigin shows Dhcp vs Manual |
| `arp -a` | IP-to-MAC table | Shows the router's MAC on the local network |
| `Test-Connection <ip>` (ping) | Is a device answering? | Layered connectivity test |
| `Resolve-DnsName <name>` | DNS lookup | Name-to-IP check |
| `Test-NetConnection <host> -Port 443` | Tests a TCP port | Is a service reachable? (9100 for printers) |
| `Set-NetIPInterface -Dhcp Disabled/Enabled`, `New-NetIPAddress`, `Set-DnsClientServerAddress` | Switches between static and DHCP | DHCP vs static demo |
| `ipconfig /release` + `ipconfig /renew` | Gets a fresh DHCP lease | Return to DHCP |
| `Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0` | Installs SSH server (inside the VM) | Remote/headless support |
| `Get-NetFirewallRule`, `New-NetFirewallRule` | Views or adds firewall rules | Found the Private-only SSH rule, allowed port 22 |
| `Register-ScheduledTask` / `Start-ScheduledTask` | Runs a script on its own | Change IP without killing the remote session |
