# Evidence Checklist

Every claim in this lab maps to a real file. Run: **2026-12-04, 10:45–11:18 AM ET**, VM `BHC-PRINTLAB` (Windows 11 Enterprise LTSC eval, build 26100).
Screenshots are VirtualBox captures of the VM screen. Each console header shows the computer name, user and clock time. Text proof: [`evidence/transcripts/rewalk-2026-12-04.txt`](evidence/transcripts/rewalk-2026-12-04.txt).

## The 6 required items
| ✅ | Checklist item | Proof (real values) | Screenshot |
|---|---|---|---|
| ✅ | **VM and baseline print** | 0 printers at start → printer built from built-in driver → baseline page in output file + **Event 307 at 10:54:11** | [01](evidence/screenshots/01-start-no-printers.png) · [02](evidence/screenshots/02-diagnose-missing-pdf-driver.png) · [03](evidence/screenshots/03-build-printer.png) · [04](evidence/screenshots/04-baseline-print.png) |
| ✅ | **Spooler stopped / failure** | `Stopped` · *"The spooler service is not reachable"* · user error *"Settings to access printer … are not valid"* | [05](evidence/screenshots/05-spooler-stopped-failure.png) |
| ✅ | **Spooler running / successful reprint** | `Running / Automatic` · reprint in file · **Event 307 at 10:57:22** | [06](evidence/screenshots/06-spooler-fixed-reprint.png) |
| ✅ | **Queue paused and resumed** | `Paused · JobCount 3` + 3 `.SPL/.SHD` pairs · GUI *"Paused / 3 document(s) in queue"* → Resume → `Normal 0` + **3× Event 307 at 11:02:10** · jammed-queue clear: 2 jobs → 0 files → `Normal 0` | [07](evidence/screenshots/07-queue-paused.png) · [07b](evidence/screenshots/07b-queue-gui-paused.png) · [08](evidence/screenshots/08-queue-resumed.png) · [09](evidence/screenshots/09-clear-jammed-queue.png) |
| ✅ | **Printer configuration and relevant logs** | Driver *Generic / Text Only* (`prnge001.inf`), file port, Local, not shared · events **800, 303 (paused), 304 (resumed), 219 (PDF driver copy failed 0x800F024B), 307** | [10](evidence/screenshots/10-config-and-logs.png) |
| ✅ | **Final verification** | Spooler `Running/Automatic` · printer `Normal 0` · final page printed · **Event 307 at 11:17:51** · IP `10.0.2.15`, `DHCP: Enabled` · snapshot `21-rewalk-case-dismissed` | [14](evidence/screenshots/14-final-verification.png) |

## Extra evidence (beyond the checklist)
| Item | Proof | Screenshot |
|---|---|---|
| DNS failure, first try | Dead IPv4 DNS but names **still resolved**: Windows fell back to the IPv6 DNS server `fd17:625c:f037:2::3` | [11a](evidence/screenshots/11a-dns-ipv6-fallback.png) |
| DNS failure, real | Both DNS servers dead: `8.8.8.8` replies (36/30 ms), `example.org` → *timeout* / *No such host is known* | [11b](evidence/screenshots/11b-dns-broken.png) |
| DNS fixed | Reset + flush → `microsoft.com 150.171.109.71`, port 443 `True` | [12](evidence/screenshots/12-dns-fixed.png) |
| How the lab was driven (OpenSSH) | `sshd Running` · Windows rule = **Private** only, network = **Public** → `BHC-SSH-In` (Any) · key login `bhc-vm-connector` | [13](evidence/screenshots/13-why-openssh.png) |
| First run (2:12–2:26 AM) | Original Ch1 GUI screenshots + DHCP→static→DHCP log | [`screenshots/`](screenshots/) · [`LAB_LOG.md`](LAB_LOG.md) |

## Honest limits
- **No physical printer.** The port writes to a file, so "printed" means the job finished and Event 307 was logged.
- **Microsoft Print to PDF** couldn't be used: its driver package is missing from this evaluation image (Event 219).
- **Network printer (port 9100) demo:** explained only, not run.
- Commands were sent over SSH (AI-assisted, run under my supervision) and shown in a visible window on the VM. The walkthrough video repeats them by hand.
