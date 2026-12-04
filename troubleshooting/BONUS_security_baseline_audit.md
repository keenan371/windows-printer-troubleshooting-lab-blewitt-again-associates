# Bonus: Endpoint security baseline audit (real, 2026-12-04 06:49 ET)
> Story: BlueHippoCyber's follow-up visit to Blewitt, Again & Associates after the printer fix.

Snapshot taken first: `10-before-security-audit`.

| # | Check | Real result | Verdict |
|---|---|---|---|
| 1 | Firewall (Domain/Private/Public) | Enabled on all 3 | ✅ |
| 2 | Defender AV + real-time | On; signatures 12/3 8:35 PM; **no scan ever run** | ⚠️ |
| 3 | Local admins | Administrator (disabled), bhcadmin | ✅ |
| 4 | Guest / built-in Administrator | Both disabled | ✅ |
| 5 | Password policy | **Min length 0**, **history none**, max age 42, lockout after **10** | ❌ |
| 6 | SMBv1 / SMB signing | SMBv1 off, signing required | ✅ |
| 7 | Remote Desktop | Off (fDenyTSConnections=1) | ✅ |
| 8 | BitLocker C: | FullyEncrypted, **ProtectionStatus Off** (no active key protector) | ⚠️ escalate |
| 9 | Listening ports | 22 sshd (our lab rule), 135, 139, 445 (file sharing), 5040, 7680, RPC 49664–49670 | ⚠️ 22 is lab-only |
| 10 | Screen lock on idle | **Not set** | ❌ |
| 11 | Audit policy | Logon Success+Failure, Lockout Success, Group Mgmt Success | ✅ |
| 12 | Updates | KB5129195, KB5124007, KB5127690 installed 12/4 | ✅ |
| 13 | UAC | On (EnableLUA=1) | ✅ |

## Fixes: verified 2026-12-04 ~07:00–07:11 ET (re-checked over SSH)
The 06:50 fix command did apply before the interruption. Re-audit results:

| Check | Before | After (real output) | Verdict |
|---|---|---|---|
| Min password length | 0 | 14 | ✅ |
| Password history | none | 24 | ✅ |
| Lockout threshold | 10 | 5 (15-min duration/window) | ✅ |
| Screen lock on idle | not set | InactivityTimeoutSecs = 900 | ✅ |
| Defender quick scan | never run | Scan started 06:50, resumed after saved-state, finished 07:10:19 (Event 1001). 0 threats. Real-time on. | ✅ |
| BitLocker C: | Protection Off | Still "Used Space Only Encrypted / Protection Off" | ⚠️ escalated |

Snapshots: `11-security-policies-applied` (before the scan finished), `12-security-hardened-verified` (final). Rollback point is still `10-before-security-audit`.

**Escalation: BitLocker.** The disk is encrypted but has no active key protector, which means anyone holding the disk can unlock it. The fix is to add a TPM protector and save the recovery key somewhere safe (AD/Entra or the client's vault). It needs the client's approval and a place to store the key, so it isn't a silent remote fix.

## Notes
- The lab password (stored in the vault) is weak and would fail a 14-character policy. Lab only, never reuse.
- BitLocker "Off" needs a key protector (TPM) plus a recovery key saved somewhere safe. That's an escalation item, not a quick remote fix.
- Port 22 open on any profile was added for this lab. On a real client PC, remove `BHC-SSH-In`.
