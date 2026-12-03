# Setup Log

## 2026-11-30
- Created isolated host-only network (VMnet2, 172.16.10.0/24)
- Built DC01 (Windows Server 2025), promoted to domain controller for mangrove.local
- Created 11 fictional bank employees across 5 departments (scripts/create-users.ps1)

## 2026-12-01
- Built TELLER-01 (Windows 11 Enterprise), joined to mangrove.local
- Installed Sysmon v15.22 on DC01 and TELLER-01 using the SwiftOnSecurity config
- Confirmed Sysmon logs are admin-only (domain user mlopez gets Access Denied)
- Built SPLUNK01 (Ubuntu, Splunk Enterprise 10.6) with 10 GB developer license, indexes sysmon and wineventlog, receiving on 9997
- Installed Universal Forwarders on DC01 and TELLER-01 (configs/inputs.conf)
- Troubleshooting: Security log missing because forwarder ran as a low-privilege service account; fixed by running it as LocalSystem
  
## 2026-12-02
- Installed Atomic Red Team on TELLER-01 (Defender AMSI blocked the installer script; paused real-time protection for install only)
- Fixed Sysmon field parsing: source had to be XmlWinEventLog:Microsoft-Windows-Sysmon/Operational for the Sysmon add-on to extract fields
- First detection: Encoded PowerShell (T1059.001). Atomic test 17 caught in Splunk; scheduled alert fires every 5 minutes

## 2026-12-03 — Password Spray Detection (T1110.003)

Built a second detection: password spraying against the domain.

**Attack:** Atomic Red Team T1110.003. First tried Test 1 (net use to IPC$), which ran but produced no usable 4625 events on DC01. Switched to Test 3 (LDAP bind with NTLM), which installs RSAT and tries one password against every domain user. This generated clean 4625 failed-logon events, one per account.

**Lesson:** The attack firing does not guarantee the telemetry you expect. Test 1 "worked" (showed dots) but logged nothing useful. Always verify the events landed before building the detection, and pick the test that produces the signal you can actually detect.

**Detection logic:** Count distinct accounts failing from one source in a 5-minute window. A real user mistyping their own password shows 1 distinct account. A spray shows many. Threshold set at 5.

**Result:** Caught the spray from 172.16.10.20 (TELLER-01): 12 failed logons across 13 distinct accounts. Saved as scheduled Splunk alert "Password Spray Detection", cron every 5 minutes, triggers on >0 results. Confirmed firing in Trigger History.

**Also hit:** A hard crash (Kernel-Power 41) on the host mid-session. Restored DC01 from the "First detection working" snapshot, which proved out the snapshot workflow. One-off, no recurrence.