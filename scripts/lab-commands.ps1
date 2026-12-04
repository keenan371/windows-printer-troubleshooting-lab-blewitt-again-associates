# Your Honor, We Can't Print! : lab commands (run in an elevated PowerShell inside the LAB VM only)
# Fictional firm. Do not run against production machines.

# --- Ch1: diagnose ---
Get-Printer | Format-Table Name,DriverName,PortName,PrinterStatus -AutoSize
Get-Service Spooler
Get-WindowsOptionalFeature -Online -FeatureName Printing-PrintToPDFServices-Features
Get-PrinterDriver | Format-Table Name
# --- Ch1: rebuild printer from built-in parts ---
New-Item C:\BHC\PrintOutput -ItemType Directory -Force | Out-Null
Add-PrinterDriver -Name 'Generic / Text Only'
Add-PrinterPort  -Name 'C:\BHC\PrintOutput\BlewittCourtroom.prn'
Add-Printer -Name 'Blewitt-Courtroom-Printer' -DriverName 'Generic / Text Only' -PortName 'C:\BHC\PrintOutput\BlewittCourtroom.prn'
wevtutil sl Microsoft-Windows-PrintService/Operational /e:true
'MOTION TO SUPPRESS (SYNTHETIC TEST DOCUMENT)' | Out-Printer -Name 'Blewitt-Courtroom-Printer'
Get-WinEvent -LogName Microsoft-Windows-PrintService/Operational -MaxEvents 5 | Format-Table TimeCreated,Id,Message -Wrap
# --- Ch1B/Ch2: spooler outage + fix ---
Stop-Service Spooler -Force
Start-Service Spooler; Set-Service Spooler -StartupType Automatic
# --- Ch2: stuck queue ---
$p = Get-CimInstance Win32_Printer -Filter "Name='Blewitt-Courtroom-Printer'"
$p | Invoke-CimMethod -MethodName Pause
1..3 | ForEach-Object { "Exhibit $_ (FICTIONAL)" | Out-Printer -Name 'Blewitt-Courtroom-Printer' }
Get-PrintJob -PrinterName 'Blewitt-Courtroom-Printer'
Stop-Service Spooler -Force
Get-ChildItem C:\Windows\System32\spool\PRINTERS | Remove-Item -Force
Start-Service Spooler
$p | Invoke-CimMethod -MethodName Resume
# --- Ch3: network ---
ipconfig /all
Get-NetRoute -AddressFamily IPv4 -DestinationPrefix 0.0.0.0/0
arp -a
Test-Connection 127.0.0.1 -Count 2; Test-Connection 10.0.2.2 -Count 2; Test-Connection 8.8.8.8 -Count 2
Resolve-DnsName microsoft.com -Type A
Test-NetConnection microsoft.com -Port 443
# DHCP/static round trip: see C:\BHC\ch3-dhcp-static.ps1 (run as a scheduled task when remoted in)
