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
