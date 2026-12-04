# Scene art recommendations (match the hero wallpaper)

**Style lock (from `assets/hero-wallpaper.png`):** gritty ink-and-paint illustration, heavy black shadows, dark wood courtroom, smoke haze, dim warm light from above. Neon-green or cyan CRT terminal panels float in the upper corners with monospace text. Red stays for errors and the title accent only. Characters are caricatured (big ears, sweat drops), seen from behind or exaggerated. The printer is the "defendant" with a red warning light. Aspect 16:9 for video and GitHub, plus a 1:1 crop for social.

Reuse the same Judge, the same two attorneys and the same printer in every scene. Consistency sells the series.

| # | Scene / use | Prompt idea | Terminal panel text (left / right) |
|---|---|---|---|
| 1 | **Ch.1 "The Courtroom Crisis"**, chapter card | Legal assistant at a cluttered desk at 8:30 AM, wall clock reading 8:30, printer flashing red, phone to ear, attorneys pacing behind | `> Job status: ERROR` / `[ ] Open ticket BHC-001` |
| 2 | **Ch.2 "The Usual Suspects"** | Police-lineup wall with five "suspects" as characters: Spooler (sleepy guy), Queue (a long line of paper people), Driver (chauffeur), Port (dock worker), Event Log (court stenographer). Judge squints at them | `> Get-Service Spooler` / `Status: Stopped` |
| 3 | **Ch.3 "The Network Witness"** | A router on the witness stand under oath, hand on a manual; a switch sits beside it like a court clerk passing papers; cables like rope across the floor | `> ipconfig /all` / `Subnet 255.255.255.0` |
| 4 | **Ch.4 "The Printer That Wasn't There"** | Empty spot on a desk with a chalk outline shaped like a printer; detective with a flashlight; one dangling Ethernet cable | `> Test-NetConnection 9100` / `TcpTestSucceeded: False` |
| 5 | **Ch.5 "Case Dismissed"** | Judge slams the gavel, a clean printed page flies up, attorneys celebrate, printer light green | `> Test page: PRINTED` / `[x] all items checked` |
| 6 | **Ticket card / thumbnail** | Close-up of the Judge holding a printed ticket "BHC-001: RESOLVED", stamp in red | none |
| 7 | **"Lessons Learned" end card** | BHC tech silhouette walking out of the courthouse at dusk, cyan laptop glow | `> exit` |
| 8 | **Thumbnail (YouTube)** | Judge's face huge on the left, red "WE CAN'T PRINT!" text, glowing printer on the right, 3 words max | none |

Note: technical diagrams (architecture, troubleshooting flowchart, network map) are built as SVG/Mermaid in the BHC navy/cyan style, not in the painted style. They're for accuracy, not mood.
