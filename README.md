# SOC Detection Lab

![Splunk](https://img.shields.io/badge/SIEM-Splunk-black?logo=splunk&logoColor=white)
![MITRE ATT&CK](https://img.shields.io/badge/Mapped_to-MITRE_ATT%26CK-red)
![Sigma](https://img.shields.io/badge/Rules-Sigma-00a4ef)
![Atomic Red Team](https://img.shields.io/badge/Attacks-Atomic_Red_Team-d29922)
![Security+](https://img.shields.io/badge/CompTIA-Security%2B-e4002b)
![Status](https://img.shields.io/badge/Status-Active-3fb950)

> A home-built security operations lab where I attack a fictional bank, then catch myself doing it.

I built an isolated Active Directory network for a made-up bank, **Mangrove Savings & Trust**, wired it into Splunk, and started writing detections for real attacker techniques. Every detection here was built by running the actual attack, watching what it left in the logs, and tuning a rule until it fired on the threat and stayed quiet on normal activity.

This repo is the detection content, the setup notes, and the lessons from the things that broke along the way.

---

## Why I built this

I want to be a detection engineer. Reading about attacks is not the same as seeing what they look like in a SIEM at 2 a.m. So I built the environment where I could do both sides: run the attack, then hunt it.

The goal was not to collect tools. It was to understand the full loop: **attack, telemetry, detection, alert, tune.**

---

## Architecture

```mermaid
flowchart LR
    subgraph LAB["Isolated Lab Network - VMnet2 - 172.16.10.0/24"]
        direction TB
        DC["DC01<br/>Windows Server 2025<br/>Domain Controller<br/>mangrove.local<br/>Sysmon + Forwarder"]
        TELLER["TELLER-01<br/>Windows 11<br/>Domain Workstation<br/>Atomic Red Team<br/>Sysmon + Forwarder"]
        SPLUNK["SPLUNK01<br/>Ubuntu<br/>Splunk Enterprise<br/>Indexes: sysmon, wineventlog"]

        TELLER -->|"attacks"| DC
        DC -->|"logs"| SPLUNK
        TELLER -->|"logs"| SPLUNK
    end

    style LAB fill:#0d1117,stroke:#30363d,color:#c9d1d9
    style DC fill:#161b22,stroke:#f85149,color:#c9d1d9
    style TELLER fill:#161b22,stroke:#d29922,color:#c9d1d9
    style SPLUNK fill:#161b22,stroke:#3fb950,color:#c9d1d9
```

The network is fully isolated. No lab traffic touches any real network, and attack tools never run anywhere but here.

---

## The environment

| Host | OS | Role |
| --- | --- | --- |
| **DC01** | Windows Server 2025 | Domain controller for `mangrove.local`, DNS, 11 fictional bank employees across Tellers / Loan Officers / IT / Executives |
| **TELLER-01** | Windows 11 Enterprise | Domain-joined workstation, attack origin, runs Atomic Red Team |
| **SPLUNK01** | Ubuntu | Splunk Enterprise, receives forwarded logs on port 9997 |

**Logging pipeline:** Sysmon (SwiftOnSecurity config) and Windows Security logs on each endpoint, shipped by the Splunk Universal Forwarder into dedicated `sysmon` and `wineventlog` indexes.

**Attack simulation:** [Atomic Red Team](https://github.com/redcanaryco/atomic-red-team), run against the domain and mapped to [MITRE ATT&CK](https://attack.mitre.org/).

---

## Detections

| Technique | ATT&CK ID | What it catches | Detection |
| --- | --- | --- | --- |
| Encoded PowerShell | [T1059.001](https://attack.mitre.org/techniques/T1059/001/) | PowerShell run with `-EncodedCommand`, the scrambled commands attackers use to hide from log review | [Sigma](detections/sigma/encoded_powershell.yml) / [Splunk](detections/splunk/encoded_powershell.spl) |
| Password Spraying | [T1110.003](https://attack.mitre.org/techniques/T1110/003/) | One source failing logins against many accounts in a short window | [Sigma](detections/sigma/password_spray.yml) / [Splunk](detections/splunk/password_spray.spl) |

Each detection is a saved, scheduled Splunk alert that fires on live activity. Both have been verified firing end to end.

---

## What broke, and what it taught me

The detections were the easy part. The real learning was in the failures.

**Silent log loss, twice.** My logs quietly disappeared with no error at all. Once the forwarder lacked permission to read the Security log. Once a single mislabeled source meant every field came back empty. I only caught both because the numbers looked off, not because anything alerted me.
> *Takeaway: a quiet dashboard does not mean nothing is happening. Sometimes it means the cameras are off.*

**The attack fired but logged nothing.** My first password spray test ran cleanly and produced zero usable events. I had to switch to a technique that generated real failed-logon events, and confirm they landed before building anything on top.
> *Takeaway: the attack running is not the same as the telemetry existing. Verify the signal before you trust the detection.*

**A hard crash mid-build.** The host crashed during a session. I restored the domain controller from a snapshot and kept going, which proved out the whole snapshot and recovery workflow.
> *Takeaway: build your rollback plan before you need it.*

Full build notes and troubleshooting are in [docs/setup-log.md](docs/setup-log.md).

---

## Repo structure

```
soc-detection-lab/
├── detections/
│   ├── sigma/        # Portable detection rules (Sigma format)
│   └── splunk/       # Splunk SPL searches
├── scripts/          # Lab setup automation
└── docs/
    └── setup-log.md  # Build log, config, and troubleshooting
```

---

## Tech stack

`Windows Server 2025` · `Windows 11` · `Active Directory` · `Splunk Enterprise` · `Sysmon` · `Atomic Red Team` · `Sigma` · `MITRE ATT&CK` · `PowerShell`

---

## About me

I am an incoming cybersecurity student at the University of South Florida, CompTIA Security+ certified, working toward a career in SOC and detection engineering. This lab is where I practice.

**Next up:** credential access detections, a vulnerable web app tier, and a full case study emulating a real-world attack framework.
