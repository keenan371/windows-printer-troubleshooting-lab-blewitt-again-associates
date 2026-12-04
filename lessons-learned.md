# Lessons learned | My troubleshooting approach

I designed this lab to develop a repeatable diagnostic process that applies to any Windows printer support incident, not only the fictional law firm. These are the takeaways I draw from the recorded exercises.


1. **I start with the printing pipeline.** Is there a printer → is the spooler running → are jobs stuck → driver and port → network. Check in that order.
2. **I establish a baseline before remediation.** You can't call something fixed if you never proved what "working" looks like (Event 307).
3. **Error messages can point the wrong way.** A stopped spooler showed up as "printer settings are not valid."
4. **Some fixes need a restart, and restarts can hang.** Warn the customer, and have a rollback (snapshot or backup).
5. **Look for missing files, not just "off" switches.** The PDF feature said Enabled, but its driver package wasn't on disk.
6. **Firewall profiles matter.** Windows' SSH rule was Private-only, and the VM network was Public.
7. **Preserve remote connectivity.** Changing the IP of the machine you're remoted into can disconnect you. Run it as a scheduled task or keep the same IP.
8. **Clearing the spool folder deletes everyone's jobs.** Tell people first.
9. **I document the incident as it progresses.** Times, commands, results. That's your proof and your handoff.
10. **I distinguish verified results from untested scenarios.** Honest limits build trust, in interviews too.

## Transferable help-desk skills
Remote troubleshooting · PowerShell · Windows services · print queues · drivers and ports · Event Viewer · TCP/IP, DHCP, DNS · layered connectivity testing · firewall profiles · ticket documentation · escalation · verification.
