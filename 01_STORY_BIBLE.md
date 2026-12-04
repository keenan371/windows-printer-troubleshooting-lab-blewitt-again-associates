# Story bible: "Your Honor, We Can't Print!"

> **Story (fiction).** None of these people or cases are real.

**Client:** Blewitt, Again & Associates LLP, a small criminal-defense firm. They've called BlueHippoCyber before, hence "Again."
**Technician:** Keenan McGriff, BlueHippoCyber remote support (BHC).
**Case:** Ticket BHC-001. Court filings won't print, and a DUI hearing starts at 9:00 AM.
**Cast (art references):** the Judge (shades, cigar, steepled hands, unimpressed), two sweating attorneys seen from behind, one tired legal assistant who placed the call, and The Printer (warning light, paper spill).
**Tone:** funny and high-stakes on top, real IT underneath. The joke never replaces the work.

## Episode arc
| Chapter | Story beat | Real skill |
|---|---|---|
| 0: Pre-Trial | BHC gets the call and connects remotely | Remote session, snapshot, baseline |
| 1: The Courtroom Crisis | Documents won't print at 8:30 AM | Baseline print, ticket intake, reproduce failure |
| 2: The Usual Suspects | Interrogating the spooler, queue, driver and port | Spooler, queues, drivers, ports, Event Viewer, PowerShell |
| 3: The Network Witness | "Is this computer even on the network?" | IP, subnet mask, gateway, DHCP vs static, DNS, router vs switch |
| 4: The Printer That Wasn't There | The office printer "moved" and nobody told IT | TCP/IP port, port 9100, Test-NetConnection, USB/Ethernet/Wi-Fi explained |
| 5: Case Dismissed | Everything prints; the Judge grunts approval | Restore, verify, close ticket, escalation notes, lessons |

## Synthetic documents (to create inside the VM)
- `Motion_to_Suppress_DRAFT.txt`: "State v. J. Doe (FICTIONAL), DUI. Motion to suppress breath test results."
- `Hearing_Checklist.txt`: courtroom, time, exhibits A–C (all fictional).
