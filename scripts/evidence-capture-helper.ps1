function Show-Step {
  param([string]$Name,[string[]]$Commands,[string]$Title='',[int]$Wait=12)
  $ProgressPreference='SilentlyContinue'
  $d='C:\BHC\steps'; $e='C:\BHC\evidence'; New-Item -ItemType Directory -Force $d,$e | Out-Null
  $lines=@("`$Host.UI.RawUI.WindowTitle='BHC LAB - $Name'","Clear-Host","Start-Transcript -Path '$e\$Name.txt' -Force | Out-Null",
    "Write-Host '=== BHC Printer Support Lab | $Title ===' -ForegroundColor Cyan",
    "Write-Host ('Host: '+`$env:COMPUTERNAME+'   User: '+`$env:USERNAME+'   Time: '+(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')) -ForegroundColor DarkCyan","Write-Host ''")
  foreach($c in $Commands){ $esc=$c.Replace("'","''"); $lines+="Write-Host 'PS C:\> $esc' -ForegroundColor Yellow"; $lines+="try { $c 2>&1 | Out-Host } catch { Write-Host `$_ -ForegroundColor Red }" }
  $lines+="Write-Host ''"; $lines+="Stop-Transcript | Out-Null"
  $f="$d\$Name.ps1"; Set-Content $f $lines -Encoding UTF8
  $act=New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoExit -ExecutionPolicy Bypass -File `"$f`""
  $p=New-ScheduledTaskPrincipal -UserId "$env:COMPUTERNAME\$env:USERNAME" -LogonType Interactive -RunLevel Highest
  Register-ScheduledTask -TaskName 'BHC-Show' -Action $act -Principal $p -Force | Out-Null
  Get-Process powershell -ErrorAction SilentlyContinue | Where-Object { $_.SessionId -eq 1 } | Stop-Process -Force
  Stop-ScheduledTask 'BHC-Show' -ErrorAction SilentlyContinue; Start-Sleep 2; Start-ScheduledTask 'BHC-Show'
  for($k=0;$k -lt 40;$k++){ Start-Sleep 1; if((Test-Path "$e\$Name.txt") -and (Get-Content "$e\$Name.txt" -Raw) -match 'Windows PowerShell transcript end'){break} }
  Start-Sleep 2; Get-Content "$e\$Name.txt" | Select-Object -Skip 18 | Where-Object { $_ -notmatch '^\*{5}|^Windows PowerShell transcript|^End time' }
}
