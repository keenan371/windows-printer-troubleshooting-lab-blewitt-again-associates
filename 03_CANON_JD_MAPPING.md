# Technical Support Competencies | Canon ITS Role Mapping

I included this mapping to connect the lab with common technical support responsibilities. These skills are transferable beyond Canon and the legal industry.

Source: public Canon ITS postings for *Technical Printer Support Representative I* (Inkjet / Laser / Remote), checked 2026-12-03. Summary of the duties: support customers by phone, email and chat; troubleshoot routine and complex printer issues aiming for first-call resolution; research issues using software and network tools; document interactions and resolutions; escalate appropriate cases and follow up; know Windows/Mac PC operating systems.

| Canon responsibility | Where in this lab | Lab coverage |
|---|---|---|
| Professional support via phone/email/chat | Ticket BHC-001 customer updates (written), call script in Ch.1 | Partly: written updates yes, live call no |
| Troubleshoot printer issues, first-call resolution | Ch.1–2 spooler, queue, driver, port | Yes (Windows side) |
| Research using software and network tools | Ch.2 PowerShell + Event Viewer; Ch.3–4 ipconfig, ping, nslookup, Test-NetConnection | Yes |
| Document interactions and resolutions | `support-tickets/BHC-001.md`, Notion log | Yes |
| Escalate appropriate cases, follow up | Ch.4 escalation note (hardware/on-site) | Yes, as documentation |
| Windows / Mac OS knowledge | Windows 11 throughout | Windows yes; **Mac no** |
| Inkjet/laser hardware (paper jams, ink, print heads, firmware, Wi-Fi setup on the printer panel) | Explained in Ch.4 notes only | **No**: no physical printer |
| Canon-specific tools (Canon drivers, IJ Network tools, Canon CRM) | n/a | **No**: proprietary or needs a real Canon device |
| USB printer connection | Explained (Ch.4) | **No**: no USB printer |
| Wi-Fi printer setup (WPS, printer joins the router) | Explained (Ch.4) | **No**: VM has no Wi-Fi and no printer |

## Networking competency mapping → where they're covered
- Router vs switch → Ch.3 explainer + diagram
- IP address and subnet mask → Ch.3, run on the VM's real `ipconfig /all`
- DHCP vs static IP → Ch.3, switch the VM to static and back
- DNS → Ch.3, break DNS on purpose, diagnose with nslookup, fix
- Network connectivity → Ch.3–4 ping, Test-NetConnection
