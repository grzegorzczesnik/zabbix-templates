# Changelog – QNAP QTS by SNMP (until 4.5.0: SNMP QNAP TVS-473e)

---

## 🇬🇧 English Version

### v5.5.0 – 2026-12-31

**Zabbix Version:** 8.0

Nothing from 5.4.0 is removed and no item key or tag of 5.4.0 changes; UUIDs of existing elements are unchanged; import over 5.4.0 keeps history.

#### ✨ Added

- Item **Processes: Memory raw data** (`walk[1.3.6.1.2.1.25.4.2.1.2,1.3.6.1.2.1.25.5.1.1.2]`, every 15 minutes, history *Do not store*, timeout 10 s, tags `component: system`, `scope: raw`).
- Item prototype **{process}: Memory used** in *Process Discovery* (dependent on *Processes: Memory raw data*, JavaScript sum of `hrSWRunPerfMem` of all processes with that name × 1024, unit B, history 90d, tags `component: application`, `scope: performance`).
- Trigger prototype **{volume}: Status is Warning** (Average): `find(/QNAP QTS by SNMP/qnap.volume.status[{#SNMPINDEX}],,"regexp","^Warning")=1`.
- Dashboard *Services*: widget **Memory of applications** (*Top items*, `*: Memory used`).

#### 🔧 Changed

- Trigger prototype **{volume}: Status is not Ready** → **{volume}: Status is critical** (High, same UUID): expression `last(/QNAP QTS by SNMP/qnap.volume.status[{#SNMPINDEX}])<>"Ready" and find(/QNAP QTS by SNMP/qnap.volume.status[{#SNMPINDEX}],,"regexp","^Warning")=0` (was `<>"Ready"` only); description.
- README: tested up to QTS 5.2.12; new known issues (memory of applications, delayed storage items during snapshot deletion, maintenance period for QTS updates, delayed firmware upgrade flag).

#### 🧪 Tests (TVS-473e and TS-251)

- *Processes: Memory raw data*: walk returns name (`STRING`) and memory (`INTEGER`) lines; *Memory used* on TVS-473e for 7 processes and on TS-251 for 4, all above 0.
- Comparison with `snmpget` per PID (TVS-473e): mysqld 243.73 MB = 243.73 MB, smbd 39.74 MB = 39.74 MB, Plex 70.13 / 70.04 MB; RTRR +14 MB in `snmpget` = one short extra process (*Running instances* unchanged at 2).
- Readings every 15 minutes in the history; one missed reading during snapshot deletion on the NAS, after which the timeout was set to 10 s.
- *Administration → Queue*: after the snapshot deletion ended, the queue of both proxies empty.
- Volume status, expression test: `Warning` / `find()`=1 → *Warning* TRUE, *critical* FALSE; `Error` / 0 → *critical* TRUE; `Ready` / 0 → both FALSE. On TVS-473e (volume at the QTS 80 % space alert threshold): High *Status is not Ready* closed, Average *Status is Warning* opened.
- QTS 5.2.11.3683 → 5.2.12.3715 on TVS-473e: no item *Not supported*, *Firmware version has changed* with both versions in the event name, UPS values and service flags (GET) unchanged.

#### ℹ️ Design notes

- One SNMP walk with two columns, so names and memory come from the same moment (PIDs change); the raw text (about 2200 lines) is not stored.
- No trigger on application memory yet: first collect what is normal on each NAS.
- *Status is Warning* is Average, not High: in practice it means a nearly full volume, which *Low free space* reports too.

---

### v5.4.0 – 2026-12-28

**Zabbix Version:** 8.0

Nothing from 5.3.0 is removed and no item key or tag of 5.3.0 changes; UUIDs of existing elements are unchanged; import over 5.3.0 keeps history.

#### ✨ Added

- Macros **{$POOL.FULL.TREND}** and **{$VFS.FULL.TREND}** = `7d` (period of the free space trend for the fill-up forecast, max. `31d`, context per pool / volume).
- Item **Service status: NFS v4 enabled in QTS** (`1.3.6.1.4.1.55062.1.14.2.0`, every hour, history 90d, value map *QNAP Service Enabled*, *Discard unchanged with heartbeat* 1d, tags `component: application`, `scope: inventory`).
- Dashboard: tile **NFS** (TCP port 2049) on *Network & Services*; tiles **SSH** (0 green, 1 yellow), **NFS v2/v3** and **NFS v4** (no thresholds) on *Services*.

#### 🔧 Changed

- Item prototypes **Pool {#POOLID}: Time until full** and **{volume}: Time until full**: formula `timeleft(//qnap.pool.free[{#SNMPINDEX}],{$POOL.FULL.TREND:"{#POOLID}"},0)` and `timeleft(//qnap.volume.free[{#SNMPINDEX}],{$VFS.FULL.TREND:"{#VOLUMENAME}"},0)` (was `7d`); descriptions.
- Trigger **NFS service is down**: expression `max(/QNAP QTS by SNMP/net.tcp.service[tcp,,2049],3m)=0 and (last(/QNAP QTS by SNMP/qnap.nfs.enabled)=1 or last(/QNAP QTS by SNMP/qnap.nfs.v4.enabled)=1) and {$QNAP.NFS.CONTROL}=1` (was NFS v2/v3 only); description.
- Items **Virtualization: Running VMs** and **Containers: Running containers**: *Discard unchanged with heartbeat* `5m` (was `1h`).
- Descriptions: item *Service status: NFS v2/v3 enabled in QTS*, trigger prototypes *Will be full in less than … days* (pool and volume), macros `{$POOL.FULL.DAYS.WARN}` and `{$VFS.FULL.DAYS.WARN}`.
- Dashboard: *System Overview* – top row widths rebalanced (CPU model shown in full, ICMP ping and SNMP availability tiles wider); *Network & Services* – SMB and QTS web tiles narrower, value 24 %, time 7 %, description 6 % (QTS web tile with a shorter description), unit 20 % in *ICMP loss*; *Services* – counters 1/3 wide in the top row, service tiles in one row at the bottom; *Storage: Logical* – *Time until full* labels custom size 16 %, *Pool status* without decimals.

#### 🧪 Tests (TVS-473e and TS-251, QTS 5.2)

- *Time until full* with the macro in the formula: all pools and volumes on both NAS have values, none *Not supported*; values equal to those with `7d`.
- Host macro `{$VFS.FULL.TREND:"[Volume VM_Data, Pool 1]"}` = `14d` on TVS-473e: *VM_Data (Pool 1): Time until full* 19d 15h → 13d 3h, other volumes unchanged; macro removed – 19d 15h again.
- NFS flags, GET and Zabbix: TVS-473e – NFS v2/v3 `1`, NFS v4 `1`, port 2049 *Up*; TS-251 – NFS v2/v3 `0`, NFS v4 `0`, port 2049 *Down*.
- *NFS service is down*, expression test: port 0, v2/v3 0, v4 1 → TRUE; port 0, v2/v3 0, v4 0 → FALSE; port 1, v2/v3 0, v4 1 → FALSE. No NFS problem on either host after the change.
- *VMs and containers* graph over 30 minutes: data for both lines after the heartbeat change.
- No new problems on either host after the changes; all dashboard pages with data.

#### ℹ️ Design notes

- A longer trend is not always calmer: on VM_Data 14 days gave a shorter forecast than 7 days, because free space fell faster in the week before. The period is therefore a macro with context, not a new default.
- Trigger dependencies on *No SNMP data collection* were not added to the value triggers: without new data they raise no new problems.

---

### v5.3.0 – 2026-12-23

**Zabbix Version:** 8.0

Nothing from 5.2.0 is removed and no item key or tag of 5.2.0 changes; UUIDs of existing elements are unchanged; import over 5.2.0 keeps history.

#### ✨ Added

- Calculated item **SNMP: Requests with wrong community per hour** (`sum(//qnap.snmp.bad_community,1h)`, every 5 minutes, history 90d).
- Discovery rule **Process Discovery** (dependent on *Processes: Raw data*, JavaScript: unique process names from `hrSWRunName`, filter *And*: `{#PROCNAME}` matches `{$QNAP.PROC.NAME.MATCHES}` and does not match `{$QNAP.PROC.NAME.NOT_MATCHES}`, *Disable lost resources* Never, *Delete lost resources* 7 days); item prototype **{#PROCNAME}: Running instances** (JavaScript counts processes with that name, *Discard unchanged with heartbeat* 1h); trigger prototype **Process {#PROCNAME} is not running** (Average, `last(…)=0`, manual close, depends on *No SNMP data collection*); macros **{$QNAP.PROC.NAME.MATCHES}** = `^(RTRR|dataBackupd|qsyncsrvd|mysqld|smbd|upsd|Plex Media Serv)$` and **{$QNAP.PROC.NAME.NOT_MATCHES}** = `CHANGE_IF_NEEDED`.
- Items **Service status: Telnet enabled in QTS** (`1.3.6.1.4.1.55062.1.14.8.0`), **FTP enabled in QTS** (`14.10.0`), **FTP without encryption allowed** (`14.11.0`), **FTP anonymous access enabled** (`14.15.0`) and **SSH enabled in QTS** (`14.5.0`) (every hour, value map *QNAP Service Enabled*, *Discard unchanged with heartbeat* 1d, tags `component: application`, `scope: security`).
- Triggers **Telnet is enabled** (High), **FTP without encryption is enabled** (Warning, FTP enabled and standard FTP allowed), **Anonymous FTP access is enabled** (High, FTP enabled and anonymous access), **SSH is enabled** (Warning), all depending on *No SNMP data collection*; macros **{$QNAP.TELNET.CONTROL}**, **{$QNAP.FTP.CONTROL}**, **{$QNAP.SSH.CONTROL}** = 1.
- Dashboard page **Services**: item value tiles *Running VMs*, *Running containers*, *Wrong community (1h)* (0 green, 1 red), *Telnet* (0 green, 1 red), *FTP* and *FTP without TLS* (0 green, 1 yellow); honeycomb **Processes** (items `*: Running instances`, 0 red, 1 green); graphs **VMs and containers** (lines) and **SNMP wrong community** (bars, per hour); **Service problems** (tag `scope` = `security` or `component` = `application`).

#### 🔧 Changed

- Trigger **SNMP requests with a wrong community**: expression `last(/QNAP QTS by SNMP/qnap.snmp.bad_community.1h)>{$QNAP.SNMP.BADCOMM.MAX}` (was `sum(…,1h)>…`), *Operational data* `Last hour: {ITEM.LASTVALUE1}` (was `Last 5 minutes:`), description names Zabbix network discovery rules with SNMP checks as a possible source.
- Item **Processes: Raw data**: description mentions *Process Discovery*.
- Dashboard pages **System Overview**, **Network & Services**, **UPS**: smaller description and time fonts in item value widgets.

#### 🧪 Tests (TVS-473e and TS-251, QTS 5.2)

- *SNMP requests with a wrong community*: host macro `{$QNAP.SNMP.BADCOMM.MAX}` = -1 on TVS-473e – problem with *Last hour: 0*; macro removed – resolved. Source of the earlier requests on TVS-473e: a Zabbix network discovery rule with SNMP checks.
- QTS-MIB services, GET: TVS-473e and TS-251 – Telnet `0`, FTP `0`, standard FTP `1`, FTP SSL/TLS `0`, anonymous `0`, SSH `0`; the same in the QTS GUI (Telnet, FTP and SSH off).
- SSH enabled in QTS on TVS-473e – *SSH is enabled on QNAP TVS-473e*; disabled – resolved.
- *Process Discovery*: TVS-473e – `dataBackupd` 1, `mysqld` 3, `Plex Media Serv` 1, `qsyncsrvd` 2, `RTRR` 2, `smbd` 4, `upsd` 1; TS-251 – `mysqld` 3, `qsyncsrvd` 2, `smbd` 2, `upsd` 1; the same counts in the walk of `hrSWRunName`.
- Plex Media Server stopped in App Center – *Process Plex Media Serv is not running on QNAP TVS-473e* (*Running instances: 0*), at the same time *Number of running containers decreased: 2 → 1* (Plex runs in a container); started again – resolved, item discovered again.
- `RTRR: Running instances` over 7 days – min 2, avg 2.021, max 4; never 0.
- Dashboard page *Services* on TVS-473e and TS-251 – all widgets with data.

#### ℹ️ Design notes

- With the default *And/Or* filter Zabbix ORs the two conditions on `{#PROCNAME}`, and every process was discovered (`grep`, `head` with 0 → false problems); the filter uses *And*.
- A lost process is not disabled (*Disable lost resources* Never), so its item gets 0 and the trigger fires; checked with Plex.
- Not added: "update available" for QTS applications – column 5 of applicationsTable (*latest version*) for QKVM showed 4.2.1.127 = installed while App Center offered 4.2.1.148, also after refreshing App Center; columns 7–12 and scalars `15.1.0`–`15.5.0`, `12.22.0`–`12.25.0` return *No Such Object*.

### v5.2.0 – 2026-12-13

**Zabbix Version:** 8.0

Nothing from 5.1.0 is removed and no item key, tag or trigger expression of 5.1.0 changes; UUIDs of existing elements are unchanged; import over 5.1.0 keeps history.

#### ✨ Added

- Item **SNMP: Requests with wrong community** (`1.3.6.1.2.1.11.4.0`, every 5 minutes, *Simple change*) and trigger **SNMP requests with a wrong community** (Warning, `sum(…,1h)>{$QNAP.SNMP.BADCOMM.MAX}`, depends on *No SNMP data collection*); macro **{$QNAP.SNMP.BADCOMM.MAX}** = 0.
- Item **Processes: Raw data** (`walk[1.3.6.1.2.1.25.4.2.1.2]`, every 5 minutes, history 1d) and dependent items **Virtualization: Running VMs** and **Containers: Running containers** (JavaScript counts processes `qemu-system-x86` and `containerd-shim`, *Discard unchanged with heartbeat* 1h).
- Triggers **Number of running VMs decreased** and **Number of running containers decreased** (Warning, `last(…)<last(…,#2)`, event name `…: {FUNCTION.VALUE2} → {FUNCTION.VALUE1}`, OK event generation None, manual close, depend on *No SNMP data collection*).
- Dashboard page **UPS**: item value widgets (model, connection with red/green threshold, status, manufacture date, battery type, battery warning level), gauges **Battery charge** (0 red, 50 yellow, 90 green) and **UPS load** (0 green, 60 yellow, 80 red), graph **Battery charge and load** (legend min/avg/max, simple triggers, problems), **UPS problems** (tag `component` contains `power`).

#### 🧪 Tests (TVS-473e, QTS 5.2)

- `snmpInBadCommunityNames` 549 → 569, snmpd uptime 22 d 20:45 → 23 d 17:06 (no restart).
- *SNMP requests with a wrong community on QNAP TVS-473e* opened (still open, *Last 5 minutes: 0* – at least one wrong request every hour); created before the severity was set, so this event is *Not classified*.
- walk of `hrSWRunName` – 1110 lines in 1.1 s; `hrSWRunParameters` – 1116 lines in 3.7 s (not used).
- 6 × `qemu-system-x86`, 2 × `containerd-shim`; Virtualization Station 6 running VMs, Container Station 2 running containers.
- VM *limesurvey* stopped – problem *Number of running VMs decreased on QNAP TVS-473e: 6 → 5*; VM started again, problem closed manually.
- dashboard page *UPS* on TVS-473e: `Back-UPS XS 1400U`, *Connected*, `ok`, battery 100 %, load 13–14 %.

#### ℹ️ Design notes

- VM UUIDs are in `hrSWRunParameters` (`-name guest=<UUID>`, verified against Virtualization Station); per-VM items were postponed (separate 3.7 s walk, manual UUID → name mapping).
- Not added: power supply table of NAS-MIB (`…24681.1.4.1.1.1.1.3`, one row per enclosure, fan/temperature `-1`/`0`, status always `0`), UPS battery age.

### v5.1.0 – 2026-12-12

**Zabbix Version:** 8.0

Nothing from 5.0.0 is removed and no item key or tag changes; UUIDs of existing elements are unchanged; import over 5.0.0 keeps history.

#### ✨ Added

- Item prototype **{volume}: Thin volume** in *Logical Volume Discovery* (`1.3.6.1.4.1.55062.1.10.9.1.7.{#SNMPINDEX}`, every hour, *Discard unchanged with heartbeat* 24h, value map **QNAP Volume Thin**: 0 = No (thick or static), 1 = Yes (thin)).
- Items **UPS: Connection** (`1.3.6.1.4.1.55062.1.13.1.0`, float, every 2 minutes, value map **QNAP UPS Connection**: 1 = Connected, -1 = Not detected) and **UPS: Status** (`…1.12.20.0`, text, every 2 minutes, *Discard unchanged with heartbeat* 1h); trigger **UPS is not detected** (Average, `last(…)=-1 and {$QNAP.UPS.CONTROL}=1`, depends on *No SNMP data collection*); macro **{$QNAP.UPS.CONTROL}** = 1.
- Items **UPS: Model**, **UPS: Manufacturer**, **UPS: Serial number**, **UPS: Manufacture date**, **UPS: Battery type** (`…1.13.2.0`, `13.3.0`, `13.4.0`, `13.5.0`, `13.9.0`, text, every hour; preprocessing: *Check for not supported value* → discard, *Trim*, *Discard unchanged with heartbeat* 1d) and **UPS: Load**, **UPS: Battery charge** (`13.6.0`, `13.7.0`, %, every 2 minutes), **UPS: Battery charge warning level** (`13.8.0`, %, every hour) (preprocessing: *Check for not supported value* → discard, regular expression `^\s*([0-9]+)\s*$` → discard on fail).
- Triggers **UPS battery charge is below the warning level** (High, charge < warning level while the UPS is detected) and **High UPS load (>{$QNAP.UPS.LOAD.MAX}% for 15m)** (Warning), both depending on *UPS is not detected*; macro **{$QNAP.UPS.LOAD.MAX}** = 80.
- Item **Service status: NFS v2/v3 enabled in QTS** (`…1.14.1.0`, every hour, *Discard unchanged with heartbeat* 1d, value map **QNAP Service Enabled**: 0 = No, 1 = Yes).

#### 🔧 Changed

- Trigger **NFS service is down**: expression `max(…net.tcp.service[tcp,,2049],3m)=0 and last(…qnap.nfs.enabled)=1 and {$QNAP.NFS.CONTROL}=1`, new description.
- Template description ends with the project page link.

#### 🧪 Tests (TVS-473e and TS-251, QTS 5.2)

- QTS-MIB volume table column 7 – TVS-473e 17 × `0`, TS-251 2 × `1`; QTS GUI: TVS-473e *Thick*, TS-251 *Thin*. QTS MIB file: `volumeThin` = no(0) / yes(1).
- TVS-473e (APC Back-UPS XS 1400U, USB): connected `"ok"` / `1`; USB unplugged `"unknown"` / `-1`; plugged in `"ok"` / `1`. QTS logs both as *Information* events.
- `nfsV2V3IsEnabled` – TVS-473e `1` (NFS used), TS-251 `0` (NFS not used).
- full `snmpwalk` of both NAS – `13.2`–`13.9` registered in snmpd but not returned by walk; NUT (`usbhid-ups -a qnapups`, `upsd`) runs on both.
- GET `13.2`–`13.9` – TS-251 `Back-UPS XS 700U`, load `3`, charge `100`, warning level `50`, `PbAc`; TVS-473e `Back-UPS XS 1400U`, load `14`, charge `100`, warning level `50`, `PbAc`.

#### ℹ️ Design notes

- Not added: `sysPowerStatus` (always 0, failure cannot be tested with one power supply), SSD cache flag of volumes and SSD cache statistics `10.10`–`10.17` (cache not used; `-1` on a USB volume), NFS v4/SSH/Telnet/FTP flags `14.2`–`14.19` (not returned by QTS 5.2).
- UPS on battery, UPS data with the UPS unplugged and *Network UPS slave* not tested; see *Known issues* in README.

### v5.0.0 – 2026-12-12

**Zabbix Version:** 8.0

Major release because of the new template name. Nothing from 4.5.0 is removed and no item key, tag or trigger expression changes; UUIDs are unchanged; import over 4.5.0 keeps history. Version 4.6.0 was not released separately; its changes are part of 5.0.0.

#### ✨ Added

- Items **Swap: Total** (`1.3.6.1.2.1.25.2.3.1.5.10`, ×1024, every hour, *Discard unchanged with heartbeat* 1d), **Swap: Used** (`…6.10`, ×1024, every 5 minutes, *Discard unchanged with heartbeat* 1d), **Swap utilization** (calculated, rounded to 0.1 % with JavaScript) and trigger **High swap utilization (>{$SWAP.UTIL.MAX}% for 15m)** (Warning, recovery 5 points below); macro **{$SWAP.UTIL.MAX}** = 50.
- Item **Service status: NFS (file sharing)** (`net.tcp.service[tcp,,2049]`, every minute, value map *Service State*) and trigger **NFS service is down** (High, `max(…,3m)=0 and {$QNAP.NFS.CONTROL}=1`, depends on *Host is unavailable*); macro **{$QNAP.NFS.CONTROL}** = 1.
- Item **CPU model** (`1.3.6.1.2.1.25.3.2.1.3.196608`, text, once a day, JavaScript removes the vendor prefix, (R)/(TM), *Embedded*/*CPU*/*Processor* and the integrated graphics name, inventory field *Hardware*); widget **CPU Model** on *System Overview*.
- Dashboard: *System Overview* – **Firmware upgrade** (item value), **Swap** (gauge, 50/80 %), **QTS applications** (top items, `App *: Version`); *Storage: Logical* – **Pool status** (honeycomb, thresholds -3 red, -1 yellow, 0 green, 1 red).

#### 🔧 Changed

- Template renamed **SNMP QNAP TVS-473e** → **QNAP QTS by SNMP** (template name and visible name), dashboard **QNAP TVS-473e Overview** → **QNAP QTS Overview**, file `SNMP QNAP TVS-473e.yaml` → `QNAP QTS by SNMP.yaml`; new template description (QNAP NAS running QTS, tested models listed); trigger expressions and widgets refer to the new name.
- *System Overview* top row rearranged: Model name, CPU model, System uptime, Firmware version, ICMP ping, SNMP availability.
- Trigger **Firmware version has changed** and trigger prototype **App {#APPNAME}: Version changed**: event name `…: {FUNCTION.VALUE2} → {FUNCTION.VALUE1}` (versions at the time of the event), Operational data `Now: {ITEM.LASTVALUE1}` removed, new descriptions. Expressions unchanged.

#### 🧪 Tests (TVS-473e and TS-251, QTS 5.2)

- `snmpwalk` of `hrStorage` – *Swap space* index 10, allocation unit 1024 on both (TVS-473e ~29.3 GiB, 10.8 % used; TS-251 ~22.9 GiB, 0.02 %).
- TCP 2049 from OVH (Proxmox) – LAN address unreachable, public address open. *NFS service is down* on TS-251 (NFS not used), resolved after `{$QNAP.NFS.CONTROL}` = 0 on the host; TVS-473e *Up (1)*.
- `hrDeviceDescr` – index 196608 on both; *CPU model*: `AMD R-Series RX-421BD` (TVS-473e), `Intel Celeron J1800 @ 2.41GHz` (TS-251 expected, JavaScript checked offline).
- rename in the GUI – all 141 references to the template name updated by Zabbix, the set of UUIDs identical to the last export before the rename.
- event name test with JavaScript `value + '-test'` on the application version prototype: `… 3.4.1640 → 3.4.1640-test` and `… 3.4.1640-test → 3.4.1640` on all applications of both NAS; no `*UNKNOWN*`.
- `{$SWAP.UTIL.MAX}` = 5 on TVS-473e – Warning (`Current: 12.2093 %`), resolved after the macro was removed.
- *Top items* shows text values (application versions).

#### ℹ️ Design notes

- Fixed `hrStorage` index 10 for swap (as index 11 for *Memory: Available*); file system entries are not used – their indexes shift with snapshot mounts (over 190 on TVS-473e).
- Not added: QTS system partitions (high usage of `/mnt/ext` is normal), `hrDeviceStatus`/`hrDeviceErrors` (not reported for drives), USB drive status from QTS-MIB (*Abnormal* on a working USB stick), the QTS-MIB table `10.30` (meaning unknown).
- The NFS check covers the service on the NAS (LAN side), not the path of remote clients.
- The import of 5.0.0 over a Zabbix that has *SNMP QNAP TVS-473e* was not tested; README recommends renaming the template by hand before the import.

---

### v4.5.0 – 2026-12-07

**Zabbix Version:** 8.0

Minor release. Nothing from 4.4.0 is removed and no item key, tag or trigger expression changes; import over 4.4.0 keeps history. One template trigger changes (*Firmware version has changed*).

#### ✨ Added

- *Storage Pool Discovery*: item prototype **Pool {#POOLID}: Status** (SNMP `1.3.6.1.4.1.55062.1.10.7.1.5.{#SNMPINDEX}`, every 5 minutes, *Discard unchanged with heartbeat* 10m, no trends), value map **QNAP Pool Status** (0 Ready, -1 Warning, -2 Not ready, -3 Error).
- Trigger prototypes **Pool {#POOLID}: Status is Warning** (Warning, `=-1`), **Pool {#POOLID}: Status is critical (Not ready/Error)** (High, `<-1` or `>0`), **Pool {#POOLID}: Status is not responding (No data)** (Average, 30 minutes, depends on *Host is unavailable* and *No SNMP data collection*); Operational data `Status: {ITEM.LASTVALUE1}` on the first two.
- Item **QTS applications: Raw data** (`walk[]` of applicationsTable columns 2, 3, 5, every hour, JavaScript → JSON list sorted by name) and macros **{$QNAP.APP.NAME.MATCHES}** (`.*`) and **{$QNAP.APP.NAME.NOT_MATCHES}** (`CHANGE_IF_NEEDED`).
- Discovery rule **QTS Application Discovery** (dependent, `{#APPNAME}` → `$.name`, delete lost resources 30d): item prototype **App {#APPNAME}: Version** (text, 90d, *Discard unchanged with heartbeat* 1d) and trigger prototype **App {#APPNAME}: Version changed** (Information, OK event generation None, multiple problems, manual close, Operational data `Now: {ITEM.LASTVALUE1}`).
- Item **Firmware: Upgrade available** (SNMP `1.3.6.1.4.1.55062.1.12.7.0`, every hour, *Discard unchanged with heartbeat* 1d, value map **QNAP Firmware Upgrade** 0 No, 1 Yes) and trigger **QTS firmware upgrade available** (Information, `=1`).

#### 🔧 Changed

- Trigger **Firmware version has changed**: Operational data `Previous version: {ITEM.VALUE2}, New version: {ITEM.VALUE1}` → `Now: {ITEM.LASTVALUE1}` (`{ITEM.VALUE2}` gave the current value, so both versions were the same); OK event generation *Expression* → *None* (it closed itself at the next stored value, after up to a day); new description. Expression unchanged.

#### 🧪 Tests (TVS-473e and TS-251, QTS 5.2)

- `snmpwalk` of the pool table (column 5 = 0 on all pools) and applicationsTable (21 and 19 applications); JavaScript checked offline on both outputs.
- `firmwareUpgradeAvailable` = 1 on TS-251 (update pending), 0 on TVS-473e; *QTS firmware upgrade available* on TS-251, resolved after the update to 5.2.11.3683.
- *App ClamAV: Version changed* on TVS-473e, `0.103.11.50` → `0.103.11.81` (real update).
- pool status test on TVS-473e (JavaScript replacing the value): Warning, then High; both resolved after the test; High on TS-251.

#### ℹ️ Design notes

- Application keys use the name (`qnap.app.version["{#APPNAME}"]`), not the SNMP index, which shifts when an application is uninstalled.
- No "update available" for applications: column 5 (*latest version*) never showed a newer version, and differs between the two NAS for the same installed version (QsyncServer 5.0.0.11: 5.0.0.11 on TVS-473e, 5.0.0.9 on TS-251). Column 6 is a display permission, not a running state.
- The new firmware number is not in SNMP (only `firmwareUpgradeAvailable` 0/1), so the trigger has no version.

---

### v4.4.0 – 2026-12-05

**Zabbix Version:** 8.0

Minor release. Nothing from 4.3.0 is removed and no item key is renamed; five temperature triggers lose the value in their name (expressions unchanged), import over 4.3.0 keeps history. Two USB discovery rules change *Disable lost resources*; fan discovery becomes a dependent rule with enclosure names (item keys and history kept).

#### ✨ Added

- **SMART Power-On Hours Discovery** (`qnap.smart.poweron.discovery`, dependent on *SMART attributes: Raw data*, filter `{#SMARTATTR}` matches `^(Power-On_Hours|Power_On_Hours|Power On Hours)$`, lifetime 30d):
  - item prototype **{#SMARTDEV}: Power-on time** (`qnap.smart.poweron["{#SMARTDEV}"]`, units `s`, history 90d): JSONPath, JavaScript `v % 4294967296` (lower 32 bits = hours; Seagate packs the value, smartctl format `msec24hour32` – TS-251 `/dev/sda` raw 234415020113585 = 65201 h), multiplier 3600, discard unchanged with heartbeat 1d;
  - trigger prototype **{#SMARTDEV}: Drive power-on time is long** (Information, `last()>={$SMART.POWERON.INFO}`, no manual close, *Open QTS* link, tags `component: disk`, `scope: health`).
- **SMART NVMe Health Discovery** (`qnap.smart.nvme.health.discovery`, dependent, filter `^Available Spare$` – one row per NVMe drive, lifetime 30d):
  - **{#SMARTDEV}: Available spare** (`qnap.smart.nvme.spare["{#SMARTDEV}"]`, %, history 90d, JSONPath on `Available Spare`, discard unchanged 1d); trigger **NVMe available spare is low** (Warning, `last()<{$SMART.NVME.SPARE.WARN}`, no manual close);
  - **{#SMARTDEV}: Unsafe shutdowns** (`qnap.smart.nvme.unsafe["{#SMARTDEV}"]`, history 90d, JSONPath on `Unsafe Shutdowns`, discard unchanged 1d); trigger **NVMe unsafe shutdown detected** (Warning, `last(#1)>last(#2)`, OK event generation *None*, *Multiple*, manual close).
- Macros `{$SMART.POWERON.INFO}` (220752000 s = 7 years) and `{$SMART.NVME.SPARE.WARN}` (50).
- **Fans: Raw data** (`qnap.fan.walk`) – SNMP `walk[]` of the legacy NAS-MIB fan enclosure column `1.3.6.1.4.1.24681.1.4.1.1.1.1.2.2.1.3` and enclosure ID and model `1.3.6.1.4.1.24681.1.4.1.1.1.1.1.2.1.2/.3`, every 1h, history 1d, tags `component: fan`, `scope: health`; JavaScript joins fans to enclosures by enclosure ID and returns LLD rows `{#SNMPINDEX}`, `{#FANID}` (row number, as before) and `{#FANENC}` (enclosure model; `enclosure N` when unknown). Verified: TVS-473e – `TVS-473`, `QM2-2P-244A`; TS-251 – `TS-251`.
- Verified: TVS-473e – 6 *Power-on time* items (`sda`, `sdc`, `sdd` about 7 years, `sdb` 3 months, `nvme0n1`/`nvme1n1` about 2 years 5 months), 2 × *Available spare* (100 %) and *Unsafe shutdowns* (3); TS-251 – 2 *Power-on time* items (`sda` about 7 years 5 months, `sdb` about 2 years 1 month), no NVMe.

#### 🔧 Changed

- *Fan Discovery (System and Expansion)*: type SNMP agent → **Dependent item** on *Fans: Raw data* (same key `qnap.fan.discovery.all`); item, trigger and graph prototype names `Fan {#FANID} ({#FANENC}): …`. Item keys unchanged – the existing items were taken over with their IDs and history (TVS-473e *Fan 1: Speed* itemid 70018 before and after). On TVS-473e Fan 1 = system fan, Fan 2 = QM2 card fan (compared with QTS).
- *Speed is too low or stopped*: `max(…qnap.fan.speed[{#FANID}],15m)<{$FAN.SPEED.MIN:"{#FANID}"}` (was `last<{$FAN.SPEED.MIN}`); `({ITEM.VALUE1})` removed from the name (speed is in operational data). Tested with host macro `{$FAN.SPEED.MIN:"1"}` = 5000: problem only for Fan 1, resolved by itself after the macro was removed.
- *Fan N: Status code*: discard unchanged with heartbeat 1h.
- *CPU Core N: Usage*: update interval 1m → 5m; description explains that QTS calculates the cores differently from *CPU usage* (TVS-473e, one hour: cores avg 56–75 %, CPU usage avg 49.5 %, same curve).
- Descriptions of the fan items, the speed trigger, the rule and `{$FAN.SPEED.MIN}` updated (row number, enclosure, 15 minutes, context).
- *External Drive Discovery (USB/eSATA)* and *USB Drive Hardware Discovery*: *Disable lost resources* *Never* → *Immediately* (*Delete lost resources* stays 365d). Verified on TVS-473e: items of the removed stick were disabled; after re-connecting (rear port 4) Zabbix enabled the same items (same item IDs) and renamed them to the new port.
- Trigger **CPU temperature is high** and **System temperature is high** (disabled): name without `({ITEM.VALUE1})`, operational data `Current: {ITEM.LASTVALUE1}`.
- *System Component Discovery*, trigger prototype **{#COMPNAME}: Temperature is high**: name without `({ITEM.VALUE1})`, operational data `Current: {ITEM.LASTVALUE1}`.
- *Physical Drive Discovery*, trigger prototypes **{#DRIVESLOT}: Temperature is critical** and **{#DRIVESLOT}: Temperature is high**: names without `({ITEM.VALUE1})`, operational data `Current: {ITEM.LASTVALUE1}`; the dependency *high* → *critical* is kept.
- *Disk Performance Discovery*, item prototype **{volume}: IOPS**: units `IOPS` (was empty).
- Verified on TVS-473e with host macros: `{$TEMP.CPU.CRIT}` = 30 – Warning *CPU temperature is high*, `Current: 60 °C`, resolved after the macro was removed; `{$TEMP.SYSTEM.CRIT}` = 30 – one Warning *TVS-473: Temperature is high*, `Current: 43 °C`, resolved, no problem for QM2-2P-244A; `{$TEMP.DISK.CRIT:"HDD1"}` = 30 – High *HDD1: Temperature is critical*, `Current: 36 °C`, resolved after the macro was removed; `{$TEMP.DISK.WARN:"HDD1"}` = 30 – Warning *HDD1: Temperature is high*, `Current: 36 °C`, resolved after the macro was removed. With both HDD1 macros set at once both problems were raised at the same time – the dependency *high* → *critical* does not hold back *high* when both change on the same value. *Docker_Data (Pool 2): IOPS* = `1 IOPS` in *Latest data*.

#### 📊 Dashboard

- *Hardware Health*: the fan speed graph prototype widget follows the renamed prototype `Fan {#FANID} ({#FANENC}): Speed`.
- *Storage: SMART*: third *Top items* widget **Drive age and NVMe health** (x 0, y 12, width 72, height 10, widget header shown, no column header, sorted by item name, limit 100): `/dev/*: Power-on time` (yellow `FBC02D` from 157680000 = 5 years, orange `FB8C00` from 220752000 = 7 years), `/dev/*: Available spare`, `/dev/*: Unsafe shutdowns`.

#### ℹ️ Design notes

- Drive age is Information only, with one threshold (7 years); a two-level age alarm (Information 5 years, Warning 7 years) was tried in the test version and dropped: age alone is not a reason to replace a drive.
- The CPU fan of the TVS-473 (shown by QTS) is not in any SNMP table (NAS-MIB and QTS-MIB), so it has no item; only *CPU temperature is high* protects it indirectly.
- State triggers (*Drive power-on time is long*, *NVMe available spare is low*) have no manual close: the value is read every hour, and a manually closed problem would come back with the next value.
- *Ethernet Interface Discovery* keeps `^eth[0-3]$`: on TVS-473e `eth4` (ifIndex 6) is down with ifHighSpeed 0, and QTS shows four adapters (Intel I211), all connected. `ifDescr` = interface name and `ifAlias` is empty, so the NIC model cannot be shown.
- Not changed after review: intervals, the remaining SMART attributes (NVMe *Data Units Written* was considered and dropped), `walk[]` conversion of SNMP rules, item keys by `{#SNMPINDEX}`.

---

### v4.3.0 – 2026-11-30

**Zabbix Version:** 8.0

Minor release. Nothing from 4.2.0 is renamed or removed from items and triggers; import over 4.2.0 only adds elements and keeps history. The template dashboard changes (see *Dashboard*).

#### ✨ Added

- **USB drives: Raw data** (`qnap.usb.walk`) – SNMP `walk[]` of the QTS drive tables (legacy enclosure column `1.3.6.1.4.1.24681.1.4.1.1.1.1.5.2.1.3`, QTS-MIB slot, model and serial `1.3.6.1.4.1.55062.1.10.2.1.2/.4/.5`), every 2m, history 1d, tags `component: external`, `scope: audit`; *SNMP walk to JSON* and JavaScript that keeps rows whose enclosure matches `{$QNAP.DRIVE.ENC.USB}`, removes the interface in brackets from the model and sorts by port.
- **USB drives: Connected count** (`qnap.usb.count`) – dependent, `$.length()`, discard unchanged with heartbeat 1h.
- **USB drives: List** (`qnap.usb.list`) – dependent, text, history 90d; JavaScript returns the number of drives, then `port N: model (serial)` joined with `; `, e.g. `1 drive: port 4: Kingston DataTraveler 2.0 (C8600088614DEF606A15A200)`, or `0 drives`; discard unchanged with heartbeat 1h.
- Trigger **USB drives changed on {HOST.NAME}** on *USB drives: List* (Warning, `last(#1)<>last(#2)`, event name `USB drives changed on {HOST.NAME}: now {ITEM.LASTVALUE1}`, operational data `Now connected: {ITEM.LASTVALUE1}`, OK event generation *None*, *Multiple*, manual close, *Open QTS* link, tags `component: external`, `scope: audit`). Verified on TVS-473e: port 4, removed, port 1, removed – one event per change, each with the list after the change.
- *SMART Error Counters Discovery* also discovers **Reported_Uncorrect_Error** (SMART 187) and **End-to-End_Error** (184); short names `Reported unc.` and `End-to-End` in the JavaScript of *SMART attributes: Raw data*. 7 new items on TVS-473e, 4 on TS-251, all 0; raw values checked as plain counters before adding.

#### 🔧 Changed

- *External Drive Discovery (USB/eSATA)* and *USB Drive Hardware Discovery*: update interval 1h → 15m.
- Description of *SMART Error Counters Discovery* lists 187 and 184.

#### 📊 Dashboard

- New page **Storage: SMART** after *Storage: Physical*, two *Top items* widgets (layout vertical, sorted by item name, limit 100, no column header):
  - *SMART error counters* – the seven error counter patterns (`/dev/*: Current_Pending_Sector`, `Uncorrectable_Sector_Count`, `Offline_Uncorrectable`, `Media and Data Integrity Errors`, `Criti*al Warning`, `Reported_Uncorrect_Error`, `End-to-End_Error`), red (`FF465C`) from 1;
  - *Reallocated sectors and NVMe wear* – `/dev/*: Reallocated sectors` (yellow from 1) and `/dev/*: Percentage used` (yellow from 70, red from 80).
- *Storage: Physical*: honeycombs *Reallocated sectors*, *SMART error counters* and *NVMe wear* removed (replaced by *Storage: SMART*).

---

### v4.2.0 – 2026-11-28

**Zabbix Version:** 8.0

Minor release. Nothing from 4.1.0 is renamed or removed; import over 4.1.0 only adds elements and keeps history.

#### ✨ Added

- **SMART attributes: Raw data** (`qnap.smart.walk`) – SNMP `walk[]` of the QTS-MIB SMART table `1.3.6.1.4.1.55062.1.10.3.1` (columns 2 device, 3 attribute name, 8 raw value), every 1h, history 1d; preprocessing *SNMP walk to JSON* and JavaScript that renames the fields to `dev`, `attr`, `raw`. Verified: 124 attributes of 4 HDD, 2 NVMe and a USB stick.
- Three dependent discovery rules on this item (LLD macros `{#SMARTDEV}` = `$.dev`, `{#SMARTATTR}` = `$.attr`, `{#SMARTSHORT}` = `$.short` – a short attribute name added by the JavaScript step (`Pending`, `Uncorrectable`, `Offline uncorr.`, `Media errors`, `Critical warn`; the full name for other attributes); dependent item prototypes select the value with JSONPath `$[?(@.dev == '{#SMARTDEV}' && @.attr == '{#SMARTATTR}')].raw.first()`, discard unchanged 1d, history 90d):
  - **SMART Reallocated Sectors Discovery** (`Retired_Block_Count`, `Reallocated_Sector_Ct`) – `{#SMARTDEV}: Reallocated sectors`; trigger *Reallocated sector count has increased* (Warning, `last(#1)>last(#2)`, no recovery, manual close);
  - **SMART Error Counters Discovery** (`Current_Pending_Sector`, `Uncorrectable_Sector_Count`, `Offline_Uncorrectable`, `Media and Data Integrity Errors`, `Critial Warning`, `Critical Warning`) – `{#SMARTDEV} {#SMARTSHORT}: {#SMARTATTR}`, e.g. `/dev/sda Pending: Current_Pending_Sector`; trigger *{#SMARTATTR} is above zero* (High);
  - **SMART NVMe Wear Discovery** (`Percentage Used`) – `{#SMARTDEV}: Percentage used`; trigger *NVMe wear is high (>={$SMART.NVME.USED.WARN}%)* (Warning).
  - 18 items on the test NAS; `/dev/sda` (HDD3) shows 8 reallocated sectors, all error counters 0, NVMe wear 5 %.
- Macro `{$SMART.NVME.USED.WARN}` (80).
- Trigger prototype **{volume}: Status is not responding (No data)** in *Logical Volume Discovery* (Average, `nodata(…qnap.volume.status…,2h)`, depends on *Host is unavailable* and *No SNMP data collection*, manual close); 17 triggers on the test NAS.
- Trigger **SMART attributes are not responding (No data)** on *SMART attributes: Raw data* (Average, `nodata(…qnap.smart.walk,2h)=1 or length(last(…qnap.smart.walk))<=2` – no value for 2 hours or an empty list; depends on *Host is unavailable* and *No SNMP data collection*, manual close).
- Items **ICMP loss** (`icmppingloss`, %) and **ICMP response time** (`icmppingsec`, s), every 1m; triggers *High ICMP ping loss* (`min(5m) > {$ICMP_LOSS_WARN}` and `< 100`) and *High ICMP ping response time* (`avg(5m) > {$ICMP_RESPONSE_TIME_WARN}`), Warning, both depend on *Host is unavailable*. Macros `{$ICMP_LOSS_WARN}` (20) and `{$ICMP_RESPONSE_TIME_WARN}` (0.15).
- Calculated item prototypes **Pool {#POOLID}: Time until full** (`qnap.pool.timeleft[{#SNMPINDEX}]`) and **{volume}: Time until full** (`qnap.volume.timeleft[{#SNMPINDEX}]`): `timeleft(…free…,7d,0)`, every 30m, units `s`; preprocessing *In range* 0–315360000 s with `-1` on fail; value map **QNAP Time Until Full** (`-1` = *Not decreasing*).

#### 🔧 Changed

- *Will be full in less than N days* (pool and volume) use the *Time until full* items instead of `timeleft()` in the expression; same thresholds and recovery (problem below N days, closes above 2×N days or when *Not decreasing*). *Operational data* = `Time until full: {ITEM.LASTVALUE1}, Free: {ITEM.LASTVALUE3}`; *Allow manual close* enabled.
- Drive temperature triggers, their recovery expressions, descriptions and the *Temperature* item description use `{$TEMP.DISK.WARN:"{#DRIVESLOT}"}` and `{$TEMP.DISK.CRIT:"{#DRIVESLOT}"}`; macro descriptions mention the context. Without host macros with context nothing changes (50/60 °C).

#### 📊 Dashboard

- *Storage: Physical*: honeycombs *Reallocated sectors* (`/dev/*: Reallocated sectors`, green 0, yellow from 1), *SMART error counters* (five item patterns, labels such as `sda Pending` or `nvme0n1 Critical warn` with label size 18 and value size 40 so full names fit, green 0, red from 1) and *NVMe wear* (`/dev/nvme*: Percentage used`, yellow from 70, red from 80), one row under *HDD Temperatures*.
- *Network & Services*: graph *ICMP response time* (min/avg/max in the legend) and item tile *ICMP loss* with sparkline (yellow from 1 %, red from 20 %).
- *Storage: Logical*: honeycomb *Time until full* (`*: Time until full`, full width under *IOPS*/*Latency*; red under 30 days, yellow 30–60 days, green above 60 days or *Not decreasing*).

---

### v4.1.0 – 2026-11-27

**Zabbix Version:** 8.0

Minor release. Nothing from 4.0.0 is renamed or removed; import over 4.0.0 only adds elements and keeps history.

#### ✨ Added

- **Trigger prototype *{volume}: High I/O latency (>{$VOL.LATENCY.WARN:"{#VOLNAME}"} ms for 15m)*** in *Disk Performance Discovery* (Warning, `scope: performance`, *Open QTS* link, operational data *Current*):
  - expression `min(…qnap.disk.latency[{#SNMPINDEX}],15m) > {$VOL.LATENCY.WARN:"{#VOLNAME}"}`;
  - recovery `max(…,15m) < {$VOL.LATENCY.WARN:"{#VOLNAME}"}*0.8`;
  - 17 triggers created on the test NAS.
- Macro `{$VOL.LATENCY.WARN}` (50 ms) with context per volume; default chosen from 7 days of latency data (HDD volumes up to 41 ms sustained, single peaks about 65 ms, NVMe below 5 ms).
- **USB Drive Hardware Discovery** (`qnap.usb.drive.discovery`) – USB drives from the QTS drive table (LLD macros `{#USBENC}` from the legacy enclosure column, `{#USBPORT}` from the QTS-MIB slot column; filter `{#USBENC}` matches `{$QNAP.DRIVE.ENC.USB}`; items kept 365 days, never disabled):
  - `USB port N: Serial number` – `qnap.usb.drive.serial[{#SNMPINDEX}]`, QTS-MIB `1.3.6.1.4.1.55062.1.10.2.1.5`, every 1h, discard unchanged 1d;
  - `USB port N: Model` – `qnap.usb.drive.model[{#SNMPINDEX}]`, QTS-MIB `1.3.6.1.4.1.55062.1.10.2.1.4`, interface in brackets removed by regex;
  - verified with a Kingston DataTraveler in USB port 4.
- Macro `{$QNAP.DRIVE.ENC.USB}` (`^33$`).

#### 🔧 Changed

- Operational data added: *Interface is down* (`Current state`), *High bandwidth utilization* (`In`, `Out`), *Fan: Speed is too low or stopped* (`Current speed`), *USB drive: Low free space* (`Free` / `Total`).

---

### v4.0.0 – 2026-11-27

**Zabbix Version:** 8.0

Major release. It contains the unpublished work versions 3.1.0–3.4.0 and the changes below. Keys of existing items are unchanged, so history is kept, but trigger names, external drive item names and some `scope` tags changed – read *Upgrade notes (3.0.0 → 4.0.0)* in the README before importing.

#### ✨ Added

- **Storage Pool Discovery** (`qnap.pool.discovery`) – discovers storage pools from the QTS-MIB pool table `1.3.6.1.4.1.55062.1.10.7.1`:
  - `Pool N: Total capacity` – `qnap.pool.total[{#SNMPINDEX}]`, bytes;
  - `Pool N: Free space` – `qnap.pool.free[{#SNMPINDEX}]`, bytes (matches the free pool space shown in QTS Storage & Snapshots);
  - `Pool N: Space utilization` – `qnap.pool.util[{#SNMPINDEX}]`, calculated, %;
  - triggers *Pool N: Low free space* (Warning) and *Pool N: Critically low free space* (High); Warning depends on High.
- Macros `{$POOL.FREE.MIN.WARN}` (20) and `{$POOL.FREE.MIN.CRIT}` (10), with context per pool number.
- **Fill-up forecast** – trigger prototypes *Pool N: Will be full in less than {$POOL.FULL.DAYS.WARN} days* and *{volume}: Will be full in less than {$VFS.FULL.DAYS.WARN} days* (Warning):
  - expression `timeleft(…free…,7d,0) < {$…FULL.DAYS.WARN:"…"}*86400`, recovery when the forecast is longer than twice the threshold;
  - each depends on *Critically low free space* of the same pool or volume.
- Macros `{$POOL.FULL.DAYS.WARN}` (30), `{$VFS.FULL.DAYS.WARN}` (30), `{$NET.IF.ERRORS.WARN}` (2), `{$NET.IF.CONTROL}` (1), `{$QNAP.WEB.SCHEME}` (`http`); the first four support context.
- **Open QTS** menu link (`{$QNAP.WEB.SCHEME}://{HOST.CONN}:{$QNAP.WEB.PORT}/`) in 24 triggers and trigger prototypes (storage, drives, fans, temperatures, traps, firmware, restart). Network and *No data* triggers have no link.
- *System Component Discovery*: override *Watchdog exclusion for QM2 cards* also stops the temperature item for QM2 cards (they report `-100`).
- **Volume status** – item prototype *{volume}: Status* (`qnap.volume.status[{#SNMPINDEX}]`, QTS-MIB `1.3.6.1.4.1.55062.1.10.9.1.5`, text) and trigger prototype *{volume}: Status is not Ready* (High, *Open QTS* link).
- **Memory: Available** (`vm.memory.available`) – HOST-RESOURCES-MIB `hrStorage` *Available memory* (index 11), KB × 1024.
- Trigger **High memory utilization (>{$MEMORY.UTIL.MAX}% for 5m)** (Average), recovery below threshold − 5 %, depends on *Memory metrics are not responding*; macro `{$MEMORY.UTIL.MAX}` (90).
- **Drive serial number** – item prototype *{#DRIVESLOT}: Serial number* (`qnap.drive.serial[{#DRIVESLOT}]`, QTS-MIB `1.3.6.1.4.1.55062.1.10.2.1.5`, every 24h, `scope: inventory`); same index as the QTS drive table (verified).
- Macro `{$QNAP.DRIVE.ENC.EXCLUDE}` (`^33$`) – QNAP enclosure IDs skipped by *Physical Drive Discovery* (33 = USB).

#### 🔧 Changed

- **Physical Drive Discovery skips USB drives:** a connected USB drive appears in the QTS drive table (enclosure 33, SMART `Abnormal`, no slot label) and the rule failed with *item prototype with the same key already exists* (verified). New LLD macro `{#DRIVEENC}` (`1.3.6.1.4.1.24681.1.4.1.1.1.1.5.2.1.3`) and filter: `{#DRIVEENC}` does not match `{$QNAP.DRIVE.ENC.EXCLUDE}`, `{#DRIVESLOT}` exists.
- **External drives in exact bytes:** *Free space*, *Total size* and *Status* read the QTS-MIB volume table `1.3.6.1.4.1.55062.1.10.9.1` (columns 4, 3 and 5; sizes KB × 1024) instead of text from `1.3.6.1.4.1.24681.1.2.17.1`; JavaScript preprocessing removed. Same index in both tables (verified with an 8 GB USB drive; equal to `hrStorage` to the byte).
- **External drive names:** new LLD macro `{#EXTLABEL}` (volume label, QTS-MIB column 8); items `USB drive {#EXTLABEL} (port N): Free space / Total size / Status`, triggers `…: Connected`, `…: Status is not Ready` (status in operational data), `…: Low free space (<{$EXT.FREE.MIN}%)`. Port taken from the QTS name with `regsub`.
- *SNMP Agent is unreachable* → **No SNMP data collection** (name used in the Zabbix templates); all dependencies updated.
- *Fan N: System reports failure (Error Code: …)* → **Fan N: System reports failure**; status code in operational data, so every problem has the same name.
- *Physical Drive Discovery* description: slot labels verified (`HDD1`–`HDD4` = 3.5" bays 1–4, `HDD5`–`HDD6` = QM2 M.2 slots).
- **Volumes in exact bytes:** *{volume}: Free space* and *{volume}: Total size* read the QTS-MIB volume table `1.3.6.1.4.1.55062.1.10.9.1` (columns 4 and 3, KB × 1024) instead of parsing text from `1.3.6.1.4.1.24681.1.2.17.1`; JavaScript preprocessing removed. Same index in both tables (verified on 17 volumes, max. difference 0.08 %). Volume names still come from the legacy table.
- **High error rate** (*Ethernet Interface Discovery*): fires when inbound or outbound errors stay above `{$NET.IF.ERRORS.WARN}` errors/s for 5 minutes (was: any error in 5 minutes); severity High → **Warning**; recovery below 80 % of the threshold; operational data `In: … , Out: …`.
- **Memory utilization** is calculated from *Memory: Available* (kernel estimate of available memory, as in the Zabbix Linux templates) instead of *Memory: Free* from the QNAP MIB, which is slightly higher than the memory that can really be reclaimed (test NAS: Free 13.6 GB, Available 12.7 GB; utilization 55.9 % → 58.8 %). *Memory metrics are not responding* now watches *Memory: Available*.
- *SMB service is down* and *QTS web interface is down* depend only on *Host is unavailable* (was also *SNMP Agent is unreachable*, now *No SNMP data collection*, which hid TCP check alerts when only the QTS SNMP service hung).
- *Fan N: Speed is too low or stopped* depends on *Fan N: System reports failure*.
- *High bandwidth utilization*: recovery below `{$NET.IF.UTIL.MAX}` − 10 (was a fixed 70 %).
- *High CPU utilization*: operational data `Current: …`.
- Sentence case in item and trigger names, e.g. *ICMP ping*, *Service status: SMB (file sharing)*, *SMART status code*, *Is global spare*, *Fan N: Status code*, *RAID N: Total capacity*, *SMB service is down*, *QTS web interface is down*, *CPU usage data is not responding*. Keys unchanged.
- JavaScript preprocessing (SMART status text, RAID status): comments and error message in English.
- **Interface is down:** fires only when `{$NET.IF.CONTROL:"{#IFNAME}"}` = 1.
- **Drive temperature triggers:** 5 °C hysteresis (recovery expressions).
- **Trigger names** – all end with `on {HOST.NAME}`; renamed: *Host is unavailable*, *System has been restarted*, *Interface speed changed*, *High bandwidth utilization*, *High error rate*, *Drive Health is NOT Good* → *SMART status is not Good*, *Temperature is critical/high* (bracket position).
- Operational data: *Interface speed changed* `Current: …`, *SMART status is not Good* `Status: …`, volume *Low free space* `Free: … / Total: …`.
- Tag `scope`: `health` → `availability` in the *No data* triggers of system components, SMART status, fan speed and RAID status.
- *Drive temperature No data* trigger: `on {HOST.NAME}` and *Allow manual close* like the other *No data* triggers.
- RAID item and trigger names unified to `RAID N: …`.
- *Is Global Spare*: update interval 1h with *Discard unchanged with heartbeat*.
- Item prototype **RAID N: Free Space** is created disabled; its description explains why (QTS reports 0 – the whole RAID group is allocated to a pool).
- Descriptions of the template and of *RAID Group Discovery* updated (RAID groups are no longer called storage pools).

#### 📊 Dashboard

- *System Overview*: problem list **QTS events (SNMP traps)** – problems with the `qts_module` tag, all severities including Information, `qts_module` shown first.
- *Storage: Logical*: **Free Space** honeycomb – free space per volume with the short volume names.
- *Hardware Health*: **Temperatures** graph – CPU and system temperature over time with trigger lines.
- *Active Alerts* hides problems with the `qts_module` tag, so trap events are not shown twice.
- *Network & Services*: the separate *Inbound* and *Outbound* graphs are merged into one **Network Traffic** graph; outbound is drawn below zero with the Zabbix 8.0 data set option *Invert values*.
- *Storage: Logical*: widget heights aligned.
- Slideshow no longer starts automatically.
- *Storage: Logical*: **Pool Free Space** honeycomb.
- *Space Utilization (%)* also lists pools (pattern `*: Space utilization`).
- *System Overview*: storage health row – honeycombs **Disk SMART Status**, **RAID Groups Status** and **Pools** (pool utilization, yellow from 80 %, red from 90 %, matching `{$POOL.FREE.MIN.WARN}`/`{$POOL.FREE.MIN.CRIT}`).
- *Network & Services*: **Interface Health** list – negotiated speed and inbound/outbound errors per port.
- *Disk SMART Status*: value `-1` (Error) is red instead of grey.
- *RAID Groups Status*: value `0` (Unknown/Error) is red instead of grey.
- Gauge *CPU Temperature*: yellow from 75 °C, red from 85 °C (was 60/80), matching `{$TEMP.CPU.CRIT}`.
- Gauge *System Temp*: yellow from 60 °C, red from 65 °C (was 65/85), matching `{$TEMP.SYSTEM.CRIT}`.
- *Hottest Drives*: yellow from 50 °C, red from 60 °C (was 45/60/75), matching `{$TEMP.DISK.WARN}`/`{$TEMP.DISK.CRIT}`.
- One colour palette on all pages; *Hardware Health* (fans, CPU cores) used different shades.
- *Storage: Logical* reordered: RAID status and utilization, then pool and volume free space, then IOPS and latency.
- *Interface Health*: errors green at 0, yellow above 0, red from 2 errors/s (matching `{$NET.IF.ERRORS.WARN}`).

#### 🗑 Removed

- Graph prototype with a pie chart of a single drive temperature (*Physical Drive Discovery*).
- *Hardware Health*: *CPU Temperature* and *System Temp* gauges (they duplicated the gauges on *System Overview*).

---

### v3.0.0 – 2026-11-24

**Zabbix Version:** 8.0

Major release: SNMP trap support for QTS events, consistent naming, tagging and bilingual documentation, fewer false and duplicate alerts, and all hard-coded thresholds moved to macros. The export format is now Zabbix 8.0, so the template no longer imports into 7.4. Item keys are unchanged, so history is kept when you update an existing host – see *Upgrade notes* in the README.

#### ⚠️ Breaking

- **Requires Zabbix 8.0+** (export format `8.0`; it cannot be imported into Zabbix 7.4).
- **SNMP traps need a receiver** on the Zabbix server or proxy: `snmptrapd` with `zabbix_trap_handler.sh`, `SNMPTrapperFile` and `StartSNMPTrapper=1` – see the README. Without it the trap items simply stay empty.

#### ✨ Added

- **SNMP traps (QTS-MIB, enterprise 55062)**, split by QTS event level:
  - `System: Last SNMP trap (Error)` – `snmptrap["55062\.1\.12\.2\.0\.4\b"]`, trigger *QNAP error* (High);
  - `System: Last SNMP trap (Warning)` – `snmptrap["55062\.1\.12\.2\.0\.2\b"]`, trigger *QNAP warning* (Warning);
  - `System: Last SNMP trap (other)` – `snmptrap.fallback`, trigger *QNAP SNMP trap (other)* (Information).
  - The QTS message text is shown in the problem name, and the QTS module (e.g. `Security Center`, `Storage & Snapshots`) is extracted into the `qts_module` tag.
  - Trap triggers use *Multiple* problem generation and no recovery – every QTS event is its own problem and is closed manually.
- **Macros:** `{$NET.IF.UTIL.MAX}` (80), `{$FAN.SPEED.MIN}` (200), `{$EXT.FREE.MIN}` (10) – they replace hard-coded thresholds.
- **Documentation:** template description; EN/PL descriptions on all items, triggers, discovery rules and macros (10 items had none).

#### 🐞 Fixed

- **RAID status:** the JavaScript mapping also accepts `Initializing` (previously only `Initialing`); an unknown spelling produced `0` and a false *Critical* problem.
- Value map `QNAP RAID Status`: label `7 → Initialing` corrected to `Initializing`.
- **Interface speed** read from `ifHighSpeed` (×1 000 000) instead of the 32-bit `ifSpeed`, which caps at 4.29 Gbps.
- **Volume size parsing** (*Free space*, *Total size*): the result is rounded to whole bytes and a non-numeric value raises an error instead of storing `NaN`.
- **USB drive capacity** items had no unit – now `B`.
- Trigger names: missing parenthesis in *Temperature is high* and *CPU temperature is high*, stray space in *Fan … Speed is too low*.

#### 🔧 Changed

- **Interface is down:** fires on a change to a non-up state (instead of only after `Up` in the previous value) and closes when the port is `Up` again (recovery expression).
- **Volume names** shortened in item, trigger and graph names: `[Volume QTS, Pool 1]` → `QTS (Pool 1)`. Context macros still use the full name (`{$VFS.FREE.MIN.WARN:"[Volume QTS, Pool 1]"}`).
- **Polling intervals:** temperatures (drives, components) 5m → 10m; volume capacity 15m → 30m; volume IOPS and latency set explicitly to 5m.
- `{$NET.IF.IFNAME.MATCHES}`: `^eth[0-3]+$` → `^eth[0-3]$` (the four onboard ports; same result on TVS-473e, clearer intent).
- **Tags:** every item, trigger and prototype carries `component` + `scope`; `cause` tag added where relevant.
- *RAID maintenance or synchronization in progress* no longer depends on the critical RAID trigger.
- Dashboard: slideshow starts automatically.

#### 🗑 Removed / disabled

- *System temperature is high* – disabled by default; the same alert comes from System Component Discovery for the main unit.
- *External Drive Connected* – trigger prototype not discovered by default (it was a permanently open Information problem).
- Unused value map `QNAP PSU Status` (TVS-473e does not report a PSU over SNMP).

---

### v2.0.1 – 2026-05-16

#### 🐛 Bug Fixes

- **Value map `QNAP RAID Status`:** Added missing entry `11 → Failed`. Previously, when a RAID array entered the critical Failed state, Zabbix displayed a raw numeric value instead of a human-readable label.
- **Trigger `SMB Service is Down on {HOST.NAME}`:** Added missing `opdata` and `description` fields with a diagnostic instruction. This trigger was the only one in the template lacking these fields.

#### 📝 Improved Item Descriptions

- **`{#DRIVESLOT}: SMART Status Code`** — Replaced placeholder `ok` with a proper bilingual description explaining the numeric code logic and the relationship with the SMART Status Text item.
- **`{#VOLUMENAME}: Free space`** — Replaced placeholder `un` with a bilingual description documenting the JavaScript preprocessing and the purpose of the item.
- **`{#VOLUMENAME}: Total size`** — Replaced placeholder `un` with a bilingual description documenting the JavaScript preprocessing and the purpose of the item.

---

### v2.0.0

**Zabbix Version:** 7.4

Version 2.0.0 is a major overhaul of the alerting logic and polling performance. The main goal was to eliminate false positives and make the template truly production-ready by addressing the quirks of the QTS SNMP agent.

#### 🛠️ Fixes & Optimizations

- **Database Throttling:** Added `Discard unchanged with heartbeat` (from 1h to 24h) to all static inventory items. This significantly reduces DB I/O for data that rarely changes (like model names or serial numbers).
- **Polling Rate Tuning:** Item intervals were adjusted to prevent choking the QTS `snmpd` daemon under heavy load. Critical metrics (Network, CPU) are polled every 1m, hardware health (Disks, Fans, RAID) every 5m, and capacity metrics every 15m.
- **Negative Error Code Support:** Changed LLD data types for Fans and SMART codes from `Unsigned` to `Numeric (float)`. QNAP uses `-1` to report hardware failures, which previously caused items to become "Not Supported".

#### 🧠 Advanced Logic (JavaScript Preprocessing)

- **Multi-State RAID Parser:** RAID statuses are now handled by a custom JS script that maps 11 native QTS textual states into strict numeric values. This allows Zabbix to distinguish between a failure (e.g., Degraded) and standard maintenance (e.g., Rebuilding).
- **USB Drive Parser:** QNAP reports USB drive capacity as a string (e.g., "1.50 TB"). A JS script now parses these strings into raw bytes on the fly, allowing capacity triggers to work correctly.

#### 🛡️ Alert Fatigue Reduction

- **Service Dependency Tree:** Network/Agent failures now suppress child alerts. If Ping or SNMP goes down, alerts for SMB, QTS Web, or `nodata` triggers are automatically hidden.
- **Network Hysteresis:** The `Interface is down` trigger now only reacts to ports that were previously `Up` (`last(#2)=1`). Empty switch ports no longer generate false alarms.
- **Performance Spike Filtering:** Network bandwidth (`>80%`) and CPU utilization (`>90%`) triggers now use `min(10m)` and `avg(10m)` functions to ignore short spikes and only alert on sustained loads.

---

## 🇵🇱 Polska Wersja

### v5.5.0 – 31.12.2026

**Wersja Zabbix:** 8.0

Nic z 5.4.0 nie jest usuwane, żaden klucz itemu ani tag z 5.4.0 się nie zmienia; UUID istniejących elementów bez zmian; import na 5.4.0 zachowuje historię.

#### ✨ Dodane

- Item **Processes: Memory raw data** (`walk[1.3.6.1.2.1.25.4.2.1.2,1.3.6.1.2.1.25.5.1.1.2]`, co 15 minut, historia *Do not store*, timeout 10 s, tagi `component: system`, `scope: raw`).
- Prototyp itemu **{proces}: Memory used** w *Process Discovery* (zależny od *Processes: Memory raw data*, JavaScript sumuje `hrSWRunPerfMem` wszystkich procesów o tej nazwie × 1024, jednostka B, historia 90d, tagi `component: application`, `scope: performance`).
- Prototyp triggera **{wolumen}: Status is Warning** (Average): `find(/QNAP QTS by SNMP/qnap.volume.status[{#SNMPINDEX}],,"regexp","^Warning")=1`.
- Dashboard *Services*: widget **Memory of applications** (*Top items*, `*: Memory used`).

#### 🔧 Zmienione

- Prototyp triggera **{wolumen}: Status is not Ready** → **{wolumen}: Status is critical** (High, ten sam UUID): wyrażenie `last(/QNAP QTS by SNMP/qnap.volume.status[{#SNMPINDEX}])<>"Ready" and find(/QNAP QTS by SNMP/qnap.volume.status[{#SNMPINDEX}],,"regexp","^Warning")=0` (było tylko `<>"Ready"`); opis.
- README: sprawdzone do QTS 5.2.12; nowe znane problemy (pamięć aplikacji, opóźnione itemy pamięci masowej przy usuwaniu migawek, okres serwisowy na czas aktualizacji QTS, opóźniona flaga aktualizacji firmware).

#### 🧪 Testy (TVS-473e i TS-251)

- *Processes: Memory raw data*: walk zwraca linie nazw (`STRING`) i pamięci (`INTEGER`); *Memory used* na TVS-473e dla 7 procesów, na TS-251 dla 4, wszystkie powyżej 0.
- Porównanie z `snmpget` dla każdego PID (TVS-473e): mysqld 243,73 MB = 243,73 MB, smbd 39,74 MB = 39,74 MB, Plex 70,13 / 70,04 MB; RTRR +14 MB w `snmpget` = jeden krótki dodatkowy proces (*Running instances* bez zmian, 2).
- W historii odczyty co 15 minut; jeden brakujący odczyt w czasie usuwania migawek na NAS-ie, po którym ustawiono timeout 10 s.
- *Administration → Queue*: po zakończeniu usuwania migawek kolejka obu proxy pusta.
- Status wolumenu, test wyrażeń: `Warning` / `find()`=1 → *Warning* TRUE, *critical* FALSE; `Error` / 0 → *critical* TRUE; `Ready` / 0 → oba FALSE. Na TVS-473e (wolumen na progu alarmu pojemności QTS 80 %): High *Status is not Ready* zamknięty, otwarty Average *Status is Warning*.
- QTS 5.2.11.3683 → 5.2.12.3715 na TVS-473e: żaden item nie jest *Not supported*, *Firmware version has changed* z obiema wersjami w nazwie zdarzenia, wartości UPS i flagi usług (GET) bez zmian.

#### ℹ️ Uwagi projektowe

- Jeden walk SNMP z dwiema kolumnami, więc nazwy i pamięć są z tej samej chwili (PID-y się zmieniają); surowy tekst (ok. 2200 linii) nie jest zapisywany.
- Na razie bez triggera na pamięć aplikacji: najpierw trzeba zebrać, jakie wartości są normalne na każdym NAS-ie.
- *Status is Warning* ma Average, nie High: w praktyce oznacza prawie pełny wolumen, który zgłasza też *Low free space*.

---

### v5.4.0 – 28.12.2026

**Wersja Zabbix:** 8.0

Nic z 5.3.0 nie jest usuwane, żaden klucz itemu ani tag z 5.3.0 się nie zmienia; UUID istniejących elementów bez zmian; import na 5.3.0 zachowuje historię.

#### ✨ Dodane

- Makra **{$POOL.FULL.TREND}** i **{$VFS.FULL.TREND}** = `7d` (okres trendu wolnego miejsca do prognozy zapełnienia, maks. `31d`, kontekst dla puli / wolumenu).
- Item **Service status: NFS v4 enabled in QTS** (`1.3.6.1.4.1.55062.1.14.2.0`, co godzinę, historia 90d, value map *QNAP Service Enabled*, *Discard unchanged with heartbeat* 1d, tagi `component: application`, `scope: inventory`).
- Dashboard: kafelek **NFS** (port TCP 2049) na *Network & Services*; kafelki **SSH** (0 zielony, 1 żółty), **NFS v2/v3** i **NFS v4** (bez progów) na *Services*.

#### 🔧 Zmienione

- Prototypy itemów **Pool {#POOLID}: Time until full** i **{wolumen}: Time until full**: formuła `timeleft(//qnap.pool.free[{#SNMPINDEX}],{$POOL.FULL.TREND:"{#POOLID}"},0)` i `timeleft(//qnap.volume.free[{#SNMPINDEX}],{$VFS.FULL.TREND:"{#VOLUMENAME}"},0)` (było `7d`); opisy.
- Trigger **NFS service is down**: wyrażenie `max(/QNAP QTS by SNMP/net.tcp.service[tcp,,2049],3m)=0 and (last(/QNAP QTS by SNMP/qnap.nfs.enabled)=1 or last(/QNAP QTS by SNMP/qnap.nfs.v4.enabled)=1) and {$QNAP.NFS.CONTROL}=1` (było tylko NFS v2/v3); opis.
- Itemy **Virtualization: Running VMs** i **Containers: Running containers**: *Discard unchanged with heartbeat* `5m` (było `1h`).
- Opisy: item *Service status: NFS v2/v3 enabled in QTS*, prototypy triggerów *Will be full in less than … days* (pula i wolumen), makra `{$POOL.FULL.DAYS.WARN}` i `{$VFS.FULL.DAYS.WARN}`.
- Dashboard: *System Overview* – nowy podział szerokości w górnym rzędzie (*CPU model* w całości, szersze kafelki ICMP ping i SNMP availability); *Network & Services* – węższe kafelki SMB i WWW QTS, wartość 24 %, czas 7 %, opis 6 % (kafelek WWW z krótszym opisem), jednostka 20 % w *ICMP loss*; *Services* – liczniki na 1/3 szerokości w górnym rzędzie, kafelki usług w jednym rzędzie na dole; *Storage: Logical* – etykiety *Time until full* w stałym rozmiarze 16 %, *Pool status* bez miejsc po przecinku.

#### 🧪 Testy (TVS-473e i TS-251, QTS 5.2)

- *Time until full* z makrem w formule: wszystkie pule i wolumeny na obu NAS-ach mają wartości, żaden nie jest *Not supported*; wartości takie jak przy `7d`.
- Makro hosta `{$VFS.FULL.TREND:"[Volume VM_Data, Pool 1]"}` = `14d` na TVS-473e: *VM_Data (Pool 1): Time until full* 19d 15h → 13d 3h, pozostałe wolumeny bez zmian; po usunięciu makra znowu 19d 15h.
- Flagi NFS, GET i Zabbix: TVS-473e – NFS v2/v3 `1`, NFS v4 `1`, port 2049 *Up*; TS-251 – NFS v2/v3 `0`, NFS v4 `0`, port 2049 *Down*.
- *NFS service is down*, test wyrażenia: port 0, v2/v3 0, v4 1 → TRUE; port 0, v2/v3 0, v4 0 → FALSE; port 1, v2/v3 0, v4 1 → FALSE. Po zmianie brak problemu NFS na obu hostach.
- Wykres *VMs and containers* z 30 minut: dane obu linii po zmianie heartbeatu.
- Po zmianach brak nowych problemów na obu hostach; wszystkie strony dashboardu z danymi.

#### ℹ️ Uwagi projektowe

- Dłuższy trend nie zawsze jest spokojniejszy: na VM_Data 14 dni dało krótszą prognozę niż 7 dni, bo tydzień wcześniej miejsca ubywało szybciej. Dlatego okres jest makrem z kontekstem, a nie nową wartością domyślną.
- Zależności od *No SNMP data collection* nie zostały dodane do triggerów wartości: bez nowych danych nie tworzą one nowych problemów.

---

### v5.3.0 – 23.12.2026

**Wersja Zabbix:** 8.0

Nic z 5.2.0 nie jest usuwane, żaden klucz itemu ani tag z 5.2.0 się nie zmienia; UUID istniejących elementów bez zmian; import na 5.2.0 zachowuje historię.

#### ✨ Dodane

- Item obliczany **SNMP: Requests with wrong community per hour** (`sum(//qnap.snmp.bad_community,1h)`, co 5 minut, historia 90d).
- Reguła **Process Discovery** (zależna od *Processes: Raw data*, JavaScript: unikalne nazwy procesów z `hrSWRunName`, filtr *And*: `{#PROCNAME}` pasuje do `{$QNAP.PROC.NAME.MATCHES}` i nie pasuje do `{$QNAP.PROC.NAME.NOT_MATCHES}`, *Disable lost resources* Never, *Delete lost resources* 7 dni); prototyp itemu **{#PROCNAME}: Running instances** (JavaScript liczy procesy o tej nazwie, *Discard unchanged with heartbeat* 1h); prototyp triggera **Process {#PROCNAME} is not running** (Average, `last(…)=0`, zamykany ręcznie, zależy od *No SNMP data collection*); makra **{$QNAP.PROC.NAME.MATCHES}** = `^(RTRR|dataBackupd|qsyncsrvd|mysqld|smbd|upsd|Plex Media Serv)$` i **{$QNAP.PROC.NAME.NOT_MATCHES}** = `CHANGE_IF_NEEDED`.
- Itemy **Service status: Telnet enabled in QTS** (`1.3.6.1.4.1.55062.1.14.8.0`), **FTP enabled in QTS** (`14.10.0`), **FTP without encryption allowed** (`14.11.0`), **FTP anonymous access enabled** (`14.15.0`) i **SSH enabled in QTS** (`14.5.0`) (co godzinę, value map *QNAP Service Enabled*, *Discard unchanged with heartbeat* 1d, tagi `component: application`, `scope: security`).
- Triggery **Telnet is enabled** (High), **FTP without encryption is enabled** (Warning, FTP włączony i dozwolony zwykły FTP), **Anonymous FTP access is enabled** (High, FTP włączony i dostęp anonimowy), **SSH is enabled** (Warning), wszystkie zależne od *No SNMP data collection*; makra **{$QNAP.TELNET.CONTROL}**, **{$QNAP.FTP.CONTROL}**, **{$QNAP.SSH.CONTROL}** = 1.
- Strona dashboardu **Services**: kafelki item value *Running VMs*, *Running containers*, *Wrong community (1h)* (0 zielony, 1 czerwony), *Telnet* (0 zielony, 1 czerwony), *FTP* i *FTP without TLS* (0 zielony, 1 żółty); honeycomb **Processes** (itemy `*: Running instances`, 0 czerwony, 1 zielony); wykresy **VMs and containers** (linie) i **SNMP wrong community** (słupki, na godzinę); **Service problems** (tag `scope` = `security` albo `component` = `application`).

#### 🔧 Zmienione

- Trigger **SNMP requests with a wrong community**: wyrażenie `last(/QNAP QTS by SNMP/qnap.snmp.bad_community.1h)>{$QNAP.SNMP.BADCOMM.MAX}` (było `sum(…,1h)>…`), *Operational data* `Last hour: {ITEM.LASTVALUE1}` (było `Last 5 minutes:`), opis wymienia reguły network discovery Zabbixa z testami SNMP jako możliwe źródło.
- Item **Processes: Raw data**: opis wspomina *Process Discovery*.
- Strony dashboardu **System Overview**, **Network & Services**, **UPS**: mniejsza czcionka opisu i czasu w widgetach item value.

#### 🧪 Testy (TVS-473e i TS-251, QTS 5.2)

- *SNMP requests with a wrong community*: makro hosta `{$QNAP.SNMP.BADCOMM.MAX}` = -1 na TVS-473e – problem z *Last hour: 0*; makro usunięte – zamknięty. Źródło wcześniejszych zapytań na TVS-473e: reguła network discovery Zabbixa z testami SNMP.
- Usługi QTS-MIB, GET: TVS-473e i TS-251 – Telnet `0`, FTP `0`, zwykły FTP `1`, FTP SSL/TLS `0`, anonimowy `0`, SSH `0`; to samo w GUI QTS (Telnet, FTP i SSH wyłączone).
- włączony SSH w QTS na TVS-473e – *SSH is enabled on QNAP TVS-473e*; wyłączony – zamknięty.
- *Process Discovery*: TVS-473e – `dataBackupd` 1, `mysqld` 3, `Plex Media Serv` 1, `qsyncsrvd` 2, `RTRR` 2, `smbd` 4, `upsd` 1; TS-251 – `mysqld` 3, `qsyncsrvd` 2, `smbd` 2, `upsd` 1; te same liczby w walku `hrSWRunName`.
- Plex Media Server zatrzymany w App Center – *Process Plex Media Serv is not running on QNAP TVS-473e* (*Running instances: 0*), jednocześnie *Number of running containers decreased: 2 → 1* (Plex działa w kontenerze); uruchomiony ponownie – zamknięty, item znowu odkryty.
- `RTRR: Running instances` przez 7 dni – min 2, średnio 2,021, max 4; nigdy 0.
- strona dashboardu *Services* na TVS-473e i TS-251 – wszystkie widgety z danymi.

#### ℹ️ Uwagi projektowe

- Przy domyślnym filtrze *And/Or* Zabbix łączy dwa warunki na `{#PROCNAME}` przez OR i odkrywane były wszystkie procesy (`grep`, `head` z 0 → fałszywe problemy); filtr używa *And*.
- Utracony proces nie jest wyłączany (*Disable lost resources* Never), więc jego item dostaje 0 i włącza się trigger; sprawdzone na Pleksie.
- Pominięte: „dostępna aktualizacja” aplikacji QTS – kolumna 5 tabeli applicationsTable (*latest version*) dla QKVM pokazała 4.2.1.127 = zainstalowana, a App Center proponował 4.2.1.148, także po odświeżeniu App Center; kolumny 7–12 i skalary `15.1.0`–`15.5.0`, `12.22.0`–`12.25.0` zwracają *No Such Object*.

### v5.2.0 – 13.12.2026

**Wersja Zabbix:** 8.0

Nic z 5.1.0 nie jest usuwane, żaden klucz itemu, tag ani wyrażenie triggera z 5.1.0 się nie zmienia; UUID istniejących elementów bez zmian; import na 5.1.0 zachowuje historię.

#### ✨ Dodane

- Item **SNMP: Requests with wrong community** (`1.3.6.1.2.1.11.4.0`, co 5 minut, *Simple change*) i trigger **SNMP requests with a wrong community** (Warning, `sum(…,1h)>{$QNAP.SNMP.BADCOMM.MAX}`, zależy od *No SNMP data collection*); makro **{$QNAP.SNMP.BADCOMM.MAX}** = 0.
- Item **Processes: Raw data** (`walk[1.3.6.1.2.1.25.4.2.1.2]`, co 5 minut, historia 1d) i itemy zależne **Virtualization: Running VMs** oraz **Containers: Running containers** (JavaScript liczy procesy `qemu-system-x86` i `containerd-shim`, *Discard unchanged with heartbeat* 1h).
- Triggery **Number of running VMs decreased** i **Number of running containers decreased** (Warning, `last(…)<last(…,#2)`, nazwa zdarzenia `…: {FUNCTION.VALUE2} → {FUNCTION.VALUE1}`, OK event generation None, zamykane ręcznie, zależne od *No SNMP data collection*).
- Strona dashboardu **UPS**: widgety item value (model, połączenie z progiem czerwony/zielony, status, data produkcji, typ baterii, próg ostrzeżenia baterii), wskaźniki **Battery charge** (0 czerwony, 50 żółty, 90 zielony) i **UPS load** (0 zielony, 60 żółty, 80 czerwony), wykres **Battery charge and load** (legenda min/avg/max, simple triggers, problemy), **UPS problems** (tag `component` zawiera `power`).

#### 🧪 Testy (TVS-473e, QTS 5.2)

- `snmpInBadCommunityNames` 549 → 569, czas pracy snmpd 22 d 20:45 → 23 d 17:06 (bez restartu).
- otwarty *SNMP requests with a wrong community on QNAP TVS-473e* (nadal otwarty, *Last 5 minutes: 0* – co najmniej jedno złe zapytanie co godzinę); powstał przed ustawieniem ważności, więc to zdarzenie ma *Not classified*.
- walk `hrSWRunName` – 1110 linii w 1,1 s; `hrSWRunParameters` – 1116 linii w 3,7 s (nieużywany).
- 6 × `qemu-system-x86`, 2 × `containerd-shim`; Virtualization Station 6 uruchomionych VM, Container Station 2 uruchomione kontenery.
- zatrzymana VM *limesurvey* – problem *Number of running VMs decreased on QNAP TVS-473e: 6 → 5*; VM uruchomiona ponownie, problem zamknięty ręcznie.
- strona dashboardu *UPS* na TVS-473e: `Back-UPS XS 1400U`, *Connected*, `ok`, bateria 100 %, obciążenie 13–14 %.

#### ℹ️ Uwagi projektowe

- UUID VM są w `hrSWRunParameters` (`-name guest=<UUID>`, sprawdzone z Virtualization Station); itemy dla każdej VM odłożone (osobny walk 3,7 s, ręczne mapowanie UUID → nazwa).
- Pominięte: tabela zasilaczy NAS-MIB (`…24681.1.4.1.1.1.1.3`, wiersz na każdą obudowę, wentylator/temperatura `-1`/`0`, status zawsze `0`), wiek baterii UPS.

### v5.1.0 – 12.12.2026

**Wersja Zabbix:** 8.0

Nic z 5.0.0 nie jest usuwane, żaden klucz itemu ani tag się nie zmienia; UUID istniejących elementów bez zmian; import na 5.0.0 zachowuje historię.

#### ✨ Dodane

- Prototyp itemu **{volume}: Thin volume** w *Logical Volume Discovery* (`1.3.6.1.4.1.55062.1.10.9.1.7.{#SNMPINDEX}`, co godzinę, *Discard unchanged with heartbeat* 24h, mapa wartości **QNAP Volume Thin**: 0 = No (thick or static), 1 = Yes (thin)).
- Itemy **UPS: Connection** (`1.3.6.1.4.1.55062.1.13.1.0`, float, co 2 minuty, mapa wartości **QNAP UPS Connection**: 1 = Connected, -1 = Not detected) i **UPS: Status** (`…1.12.20.0`, tekst, co 2 minuty, *Discard unchanged with heartbeat* 1h); trigger **UPS is not detected** (Average, `last(…)=-1 and {$QNAP.UPS.CONTROL}=1`, zależy od *No SNMP data collection*); makro **{$QNAP.UPS.CONTROL}** = 1.
- Itemy **UPS: Model**, **UPS: Manufacturer**, **UPS: Serial number**, **UPS: Manufacture date**, **UPS: Battery type** (`…1.13.2.0`, `13.3.0`, `13.4.0`, `13.5.0`, `13.9.0`, tekst, co godzinę; preprocessing: *Check for not supported value* → odrzuć, *Trim*, *Discard unchanged with heartbeat* 1d) oraz **UPS: Load**, **UPS: Battery charge** (`13.6.0`, `13.7.0`, %, co 2 minuty), **UPS: Battery charge warning level** (`13.8.0`, %, co godzinę) (preprocessing: *Check for not supported value* → odrzuć, wyrażenie regularne `^\s*([0-9]+)\s*$` → odrzuć przy błędzie).
- Triggery **UPS battery charge is below the warning level** (High, naładowanie < próg ostrzeżenia, gdy UPS jest wykryty) i **High UPS load (>{$QNAP.UPS.LOAD.MAX}% for 15m)** (Warning), oba zależne od *UPS is not detected*; makro **{$QNAP.UPS.LOAD.MAX}** = 80.
- Item **Service status: NFS v2/v3 enabled in QTS** (`…1.14.1.0`, co godzinę, *Discard unchanged with heartbeat* 1d, mapa wartości **QNAP Service Enabled**: 0 = No, 1 = Yes).

#### 🔧 Zmienione

- Trigger **NFS service is down**: wyrażenie `max(…net.tcp.service[tcp,,2049],3m)=0 and last(…qnap.nfs.enabled)=1 and {$QNAP.NFS.CONTROL}=1`, nowy opis.
- Opis szablonu kończy się linkiem do strony projektu.

#### 🧪 Testy (TVS-473e i TS-251, QTS 5.2)

- kolumna 7 tabeli wolumenów QTS-MIB – TVS-473e 17 × `0`, TS-251 2 × `1`; GUI QTS: TVS-473e *Wolumin pełny*, TS-251 *Wolumin uproszczony*. Plik MIB z QTS: `volumeThin` = no(0) / yes(1).
- TVS-473e (APC Back-UPS XS 1400U, USB): podłączony `"ok"` / `1`; odłączony kabel USB `"unknown"` / `-1`; podłączony `"ok"` / `1`. QTS zapisuje oba zdarzenia na poziomie *Informacje*.
- `nfsV2V3IsEnabled` – TVS-473e `1` (NFS używany), TS-251 `0` (NFS nieużywany).
- pełny `snmpwalk` obu NAS-ów – `13.2`–`13.9` zarejestrowane w snmpd, ale walk ich nie zwraca; na obu działa NUT (`usbhid-ups -a qnapups`, `upsd`).
- GET `13.2`–`13.9` – TS-251 `Back-UPS XS 700U`, obciążenie `3`, bateria `100`, próg `50`, `PbAc`; TVS-473e `Back-UPS XS 1400U`, obciążenie `14`, bateria `100`, próg `50`, `PbAc`.

#### ℹ️ Uwagi projektowe

- Pominięte: `sysPowerStatus` (zawsze 0, awarii nie da się sprawdzić przy jednym zasilaczu), flaga SSD cache wolumenów i statystyki cache SSD `10.10`–`10.17` (cache nieużywany; `-1` dla wolumenu USB), flagi NFS v4/SSH/Telnet/FTP `14.2`–`14.19` (QTS 5.2 ich nie zwraca).
- UPS na baterii, dane UPS-a przy odłączonym UPS-ie i *Network UPS slave* niesprawdzone; patrz *Znane problemy* w README.

### v5.0.0 – 12.12.2026

**Wersja Zabbix:** 8.0

Wydanie główne z powodu nowej nazwy szablonu. Nic z 4.5.0 nie jest usuwane, żaden klucz itemu, tag ani wyrażenie triggera się nie zmienia; UUID bez zmian; import na 4.5.0 zachowuje historię. Wersja 4.6.0 nie była wydana osobno; jej zmiany są częścią 5.0.0.

#### ✨ Dodane

- Itemy **Swap: Total** (`1.3.6.1.2.1.25.2.3.1.5.10`, ×1024, co godzinę, *Discard unchanged with heartbeat* 1d), **Swap: Used** (`…6.10`, ×1024, co 5 minut, *Discard unchanged with heartbeat* 1d), **Swap utilization** (obliczany, zaokrąglany JavaScriptem do 0,1 %) i trigger **High swap utilization (>{$SWAP.UTIL.MAX}% for 15m)** (Warning, zamknięcie 5 punktów niżej); makro **{$SWAP.UTIL.MAX}** = 50.
- Item **Service status: NFS (file sharing)** (`net.tcp.service[tcp,,2049]`, co minutę, mapa *Service State*) i trigger **NFS service is down** (High, `max(…,3m)=0 and {$QNAP.NFS.CONTROL}=1`, zależy od *Host is unavailable*); makro **{$QNAP.NFS.CONTROL}** = 1.
- Item **CPU model** (`1.3.6.1.2.1.25.3.2.1.3.196608`, tekst, raz na dobę, JavaScript usuwa przedrostek producenta, (R)/(TM), słowa *Embedded*/*CPU*/*Processor* i nazwę grafiki zintegrowanej, pole inwentarza *Hardware*); widget **CPU Model** na *System Overview*.
- Dashboard: *System Overview* – **Firmware upgrade** (wartość itemu), **Swap** (wskaźnik, 50/80 %), **QTS applications** (top items, `App *: Version`); *Storage: Logical* – **Pool status** (kafelki, progi -3 czerwony, -1 żółty, 0 zielony, 1 czerwony).

#### 🔧 Zmienione

- Zmiana nazwy szablonu **SNMP QNAP TVS-473e** → **QNAP QTS by SNMP** (nazwa techniczna i widoczna), dashboardu **QNAP TVS-473e Overview** → **QNAP QTS Overview**, pliku `SNMP QNAP TVS-473e.yaml` → `QNAP QTS by SNMP.yaml`; nowy opis szablonu (NAS QNAP z QTS, lista sprawdzonych modeli); wyrażenia triggerów i widgety odwołują się do nowej nazwy.
- Nowy układ górnego rzędu *System Overview*: Model name, CPU model, System uptime, Firmware version, ICMP ping, SNMP availability.
- Trigger **Firmware version has changed** i prototyp triggera **App {#APPNAME}: Version changed**: nazwa zdarzenia `…: {FUNCTION.VALUE2} → {FUNCTION.VALUE1}` (wersje z chwili zdarzenia), usunięte Operational data `Now: {ITEM.LASTVALUE1}`, nowe opisy. Wyrażenia bez zmian.

#### 🧪 Testy (TVS-473e i TS-251, QTS 5.2)

- `snmpwalk` tabeli `hrStorage` – *Swap space* indeks 10, jednostka 1024 na obu (TVS-473e ok. 29,3 GiB, 10,8 % zajęte; TS-251 ok. 22,9 GiB, 0,02 %).
- port TCP 2049 z OVH (Proxmox) – adres LAN nieosiągalny, adres publiczny otwarty. *NFS service is down* na TS-251 (NFS nieużywany), zamknięty po ustawieniu na hoście `{$QNAP.NFS.CONTROL}` = 0; TVS-473e *Up (1)*.
- `hrDeviceDescr` – indeks 196608 na obu; *CPU model*: `AMD R-Series RX-421BD` (TVS-473e), `Intel Celeron J1800 @ 2.41GHz` (TS-251 oczekiwane, JavaScript sprawdzony poza Zabbixem).
- zmiana nazwy w GUI – wszystkie 141 odwołań do nazwy szablonu zmienione przez Zabbix, zbiór UUID identyczny jak w ostatnim eksporcie przed zmianą.
- test nazwy zdarzenia z JavaScriptem `value + '-test'` w prototypie wersji aplikacji: `… 3.4.1640 → 3.4.1640-test` i `… 3.4.1640-test → 3.4.1640` dla wszystkich aplikacji obu NAS-ów; bez `*UNKNOWN*`.
- `{$SWAP.UTIL.MAX}` = 5 na TVS-473e – Warning (`Current: 12.2093 %`), zamknięty po usunięciu makra.
- *Top items* pokazuje wartości tekstowe (wersje aplikacji).

#### ℹ️ Uwagi projektowe

- Stały indeks `hrStorage` 10 dla swap (jak 11 dla *Memory: Available*); wpisy systemów plików nie są używane – ich indeksy przesuwają się z punktami montowania migawek (ponad 190 na TVS-473e).
- Nie dodane: partycje systemowe QTS (wysoka zajętość `/mnt/ext` jest normalna), `hrDeviceStatus`/`hrDeviceErrors` (dla dysków nie są podawane), stan dysków USB z QTS-MIB (*Abnormal* na działającym pendrivie), tabela QTS-MIB `10.30` (nieznane znaczenie).
- Sprawdzenie NFS obejmuje usługę na NAS-ie (od strony LAN), a nie drogę zdalnych klientów.
- Import 5.0.0 na Zabbix, w którym jest *SNMP QNAP TVS-473e*, nie był sprawdzany; README zaleca ręczną zmianę nazwy szablonu przed importem.

---

### v4.5.0 – 07.12.2026

**Wersja Zabbix:** 8.0

Wydanie pomocnicze. Nic z 4.4.0 nie jest usuwane, żaden klucz itemu, tag ani wyrażenie triggera się nie zmienia; import na 4.4.0 zachowuje historię. Zmienia się jeden trigger szablonu (*Firmware version has changed*).

#### ✨ Dodane

- *Storage Pool Discovery*: prototyp itemu **Pool {#POOLID}: Status** (SNMP `1.3.6.1.4.1.55062.1.10.7.1.5.{#SNMPINDEX}`, co 5 minut, *Discard unchanged with heartbeat* 10m, bez trendów), mapa wartości **QNAP Pool Status** (0 Ready, -1 Warning, -2 Not ready, -3 Error).
- Prototypy triggerów **Pool {#POOLID}: Status is Warning** (Warning, `=-1`), **Pool {#POOLID}: Status is critical (Not ready/Error)** (High, `<-1` albo `>0`), **Pool {#POOLID}: Status is not responding (No data)** (Average, 30 minut, zależy od *Host is unavailable* i *No SNMP data collection*); Operational data `Status: {ITEM.LASTVALUE1}` w dwóch pierwszych.
- Item **QTS applications: Raw data** (`walk[]` kolumn 2, 3, 5 tabeli applicationsTable, co godzinę, JavaScript → lista JSON posortowana po nazwie) i makra **{$QNAP.APP.NAME.MATCHES}** (`.*`) oraz **{$QNAP.APP.NAME.NOT_MATCHES}** (`CHANGE_IF_NEEDED`).
- Reguła **QTS Application Discovery** (zależna, `{#APPNAME}` → `$.name`, usuwanie utraconych po 30d): prototyp itemu **App {#APPNAME}: Version** (tekst, 90d, *Discard unchanged with heartbeat* 1d) i prototyp triggera **App {#APPNAME}: Version changed** (Information, OK event generation None, wiele problemów, zamykany ręcznie, Operational data `Now: {ITEM.LASTVALUE1}`).
- Item **Firmware: Upgrade available** (SNMP `1.3.6.1.4.1.55062.1.12.7.0`, co godzinę, *Discard unchanged with heartbeat* 1d, mapa wartości **QNAP Firmware Upgrade** 0 No, 1 Yes) i trigger **QTS firmware upgrade available** (Information, `=1`).

#### 🔧 Zmienione

- Trigger **Firmware version has changed**: Operational data `Previous version: {ITEM.VALUE2}, New version: {ITEM.VALUE1}` → `Now: {ITEM.LASTVALUE1}` (`{ITEM.VALUE2}` dawał bieżącą wartość, więc obie wersje były takie same); OK event generation *Expression* → *None* (zamykał się sam przy następnej zapisanej wartości, nawet po dobie); nowy opis. Wyrażenie bez zmian.

#### 🧪 Testy (TVS-473e i TS-251, QTS 5.2)

- `snmpwalk` tabeli pul (kolumna 5 = 0 na wszystkich pulach) i applicationsTable (21 i 19 aplikacji); JavaScript sprawdzony poza Zabbixem na obu wynikach.
- `firmwareUpgradeAvailable` = 1 na TS-251 (czekająca aktualizacja), 0 na TVS-473e; *QTS firmware upgrade available* na TS-251, zamknięty po aktualizacji do 5.2.11.3683.
- *App ClamAV: Version changed* na TVS-473e, `0.103.11.50` → `0.103.11.81` (prawdziwa aktualizacja).
- test statusu puli na TVS-473e (JavaScript podmieniający wartość): Warning, potem High; oba zamknięte po teście; High na TS-251.

#### ℹ️ Uwagi projektowe

- Klucze aplikacji używają nazwy (`qnap.app.version["{#APPNAME}"]`), a nie indeksu SNMP, który przesuwa się po odinstalowaniu aplikacji.
- Bez „dostępnej aktualizacji” aplikacji: kolumna 5 (*latest version*) nigdy nie pokazała nowszej wersji i różni się między NAS-ami dla tej samej zainstalowanej wersji (QsyncServer 5.0.0.11: 5.0.0.11 na TVS-473e, 5.0.0.9 na TS-251). Kolumna 6 to uprawnienie wyświetlania, nie stan działania.
- Numeru nowego firmware nie ma w SNMP (tylko `firmwareUpgradeAvailable` 0/1), więc trigger nie podaje wersji.

---

### v4.4.0 – 05.12.2026

**Wersja Zabbix:** 8.0

Wydanie pomocnicze. Nic z 4.3.0 nie jest usuwane i żaden klucz itemu nie zmienia nazwy; pięć triggerów temperatury traci wartość w nazwie (wyrażenia bez zmian), import na 4.3.0 zachowuje historię. Dwie reguły odkrywania USB zmieniają *Disable lost resources*; odkrywanie wentylatorów staje się regułą zależną z nazwami obudów (klucze itemów i historia zostają).

#### ✨ Dodano

- **SMART Power-On Hours Discovery** (`qnap.smart.poweron.discovery`, zależna od *SMART attributes: Raw data*, filtr `{#SMARTATTR}` pasuje do `^(Power-On_Hours|Power_On_Hours|Power On Hours)$`, lifetime 30d):
  - prototyp itemu **{#SMARTDEV}: Power-on time** (`qnap.smart.poweron["{#SMARTDEV}"]`, jednostka `s`, historia 90d): JSONPath, JavaScript `v % 4294967296` (dolne 32 bity = godziny; Seagate pakuje wartość, format smartctl `msec24hour32` – TS-251 `/dev/sda` surowo 234415020113585 = 65201 h), mnożnik 3600, discard unchanged z heartbeat 1d;
  - prototyp triggera **{#SMARTDEV}: Drive power-on time is long** (Information, `last()>={$SMART.POWERON.INFO}`, bez ręcznego zamykania, link *Open QTS*, tagi `component: disk`, `scope: health`).
- **SMART NVMe Health Discovery** (`qnap.smart.nvme.health.discovery`, zależna, filtr `^Available Spare$` – jeden wiersz na dysk NVMe, lifetime 30d):
  - **{#SMARTDEV}: Available spare** (`qnap.smart.nvme.spare["{#SMARTDEV}"]`, %, historia 90d, JSONPath na `Available Spare`, discard unchanged 1d); trigger **NVMe available spare is low** (Warning, `last()<{$SMART.NVME.SPARE.WARN}`, bez ręcznego zamykania);
  - **{#SMARTDEV}: Unsafe shutdowns** (`qnap.smart.nvme.unsafe["{#SMARTDEV}"]`, historia 90d, JSONPath na `Unsafe Shutdowns`, discard unchanged 1d); trigger **NVMe unsafe shutdown detected** (Warning, `last(#1)>last(#2)`, OK event generation *None*, *Multiple*, ręczne zamykanie).
- Makra `{$SMART.POWERON.INFO}` (220752000 s = 7 lat) i `{$SMART.NVME.SPARE.WARN}` (50).
- **Fans: Raw data** (`qnap.fan.walk`) – SNMP `walk[]` kolumny obudowy w tabeli wentylatorów starszego NAS-MIB `1.3.6.1.4.1.24681.1.4.1.1.1.1.2.2.1.3` oraz ID i modelu obudowy `1.3.6.1.4.1.24681.1.4.1.1.1.1.1.2.1.2/.3`, co 1h, historia 1d, tagi `component: fan`, `scope: health`; JavaScript łączy wentylatory z obudowami po ID obudowy i zwraca wiersze LLD `{#SNMPINDEX}`, `{#FANID}` (numer wiersza, jak wcześniej) i `{#FANENC}` (model obudowy; `enclosure N`, gdy nieznany). Sprawdzone: TVS-473e – `TVS-473`, `QM2-2P-244A`; TS-251 – `TS-251`.
- Sprawdzone: TVS-473e – 6 itemów *Power-on time* (`sda`, `sdc`, `sdd` ok. 7 lat, `sdb` 3 miesiące, `nvme0n1`/`nvme1n1` ok. 2 lata 5 miesięcy), 2 × *Available spare* (100 %) i *Unsafe shutdowns* (3); TS-251 – 2 itemy *Power-on time* (`sda` ok. 7 lat 5 miesięcy, `sdb` ok. 2 lata 1 miesiąc), brak NVMe.

#### 🔧 Zmieniono

- *Fan Discovery (System and Expansion)*: typ SNMP agent → **Dependent item** od *Fans: Raw data* (ten sam klucz `qnap.fan.discovery.all`); nazwy prototypów itemów, triggerów i wykresu `Fan {#FANID} ({#FANENC}): …`. Klucze itemów bez zmian – istniejące itemy zostały przejęte z ID i historią (TVS-473e *Fan 1: Speed* itemid 70018 przed i po). Na TVS-473e Fan 1 = wentylator systemowy, Fan 2 = wentylator karty QM2 (porównane z QTS).
- *Speed is too low or stopped*: `max(…qnap.fan.speed[{#FANID}],15m)<{$FAN.SPEED.MIN:"{#FANID}"}` (było `last<{$FAN.SPEED.MIN}`); `({ITEM.VALUE1})` usunięte z nazwy (prędkość jest w operational data). Sprawdzone makrem hosta `{$FAN.SPEED.MIN:"1"}` = 5000: problem tylko dla Fan 1, zamknięty sam po usunięciu makra.
- *Fan N: Status code*: discard unchanged z heartbeat 1h.
- *CPU Core N: Usage*: interwał 1m → 5m; opis wyjaśnia, że QTS liczy rdzenie inaczej niż *CPU usage* (TVS-473e, jedna godzina: rdzenie avg 56–75 %, CPU usage avg 49.5 %, ten sam kształt).
- Opisy itemów wentylatorów, triggera prędkości, reguły i `{$FAN.SPEED.MIN}` zaktualizowane (numer wiersza, obudowa, 15 minut, kontekst).
- *External Drive Discovery (USB/eSATA)* i *USB Drive Hardware Discovery*: *Disable lost resources* *Never* → *Immediately* (*Delete lost resources* bez zmian, 365d). Sprawdzone na TVS-473e: itemy wyjętego pendrive'a zostały wyłączone; po ponownym podłączeniu (tylny port 4) Zabbix włączył te same itemy (te same ID) i zmienił w nich nazwę portu.
- Triggery **CPU temperature is high** i **System temperature is high** (wyłączony): nazwa bez `({ITEM.VALUE1})`, operational data `Current: {ITEM.LASTVALUE1}`.
- *System Component Discovery*, prototyp triggera **{#COMPNAME}: Temperature is high**: nazwa bez `({ITEM.VALUE1})`, operational data `Current: {ITEM.LASTVALUE1}`.
- *Physical Drive Discovery*, prototypy triggerów **{#DRIVESLOT}: Temperature is critical** i **{#DRIVESLOT}: Temperature is high**: nazwy bez `({ITEM.VALUE1})`, operational data `Current: {ITEM.LASTVALUE1}`; zależność *high* → *critical* zachowana.
- *Disk Performance Discovery*, prototyp itemu **{volume}: IOPS**: jednostka `IOPS` (było puste).
- Sprawdzone na TVS-473e makrami hosta: `{$TEMP.CPU.CRIT}` = 30 – Warning *CPU temperature is high*, `Current: 60 °C`, zamknięty po usunięciu makra; `{$TEMP.SYSTEM.CRIT}` = 30 – jeden Warning *TVS-473: Temperature is high*, `Current: 43 °C`, zamknięty, brak problemu dla QM2-2P-244A; `{$TEMP.DISK.CRIT:"HDD1"}` = 30 – High *HDD1: Temperature is critical*, `Current: 36 °C`, zamknięty po usunięciu makra; `{$TEMP.DISK.WARN:"HDD1"}` = 30 – Warning *HDD1: Temperature is high*, `Current: 36 °C`, zamknięty po usunięciu makra. Przy obu makrach HDD1 ustawionych naraz oba problemy powstały jednocześnie – zależność *high* → *critical* nie wstrzymuje *high*, gdy oba zmieniają się przy tej samej wartości. *Docker_Data (Pool 2): IOPS* = `1 IOPS` w *Latest data*.

#### 📊 Dashboard

- *Hardware Health*: widget prototypu wykresu prędkości wentylatora wskazuje przemianowany prototyp `Fan {#FANID} ({#FANENC}): Speed`.
- *Storage: SMART*: trzeci widget *Top items* **Drive age and NVMe health** (x 0, y 12, szerokość 72, wysokość 10, nagłówek widgetu widoczny, bez nagłówka kolumn, sortowanie po nazwie itemu, limit 100): `/dev/*: Power-on time` (żółte `FBC02D` od 157680000 = 5 lat, pomarańczowe `FB8C00` od 220752000 = 7 lat), `/dev/*: Available spare`, `/dev/*: Unsafe shutdowns`.

#### ℹ️ Uwagi projektowe

- Wiek dysku to tylko Information, z jednym progiem (7 lat); dwustopniowy alarm wieku (Information 5 lat, Warning 7 lat) był w wersji testowej i został porzucony: sam wiek nie jest powodem do wymiany dysku.
- Wentylator procesora TVS-473 (widoczny w QTS) nie występuje w żadnej tabeli SNMP (NAS-MIB i QTS-MIB), więc nie ma itemu; pośrednio chroni go tylko *CPU temperature is high*.
- Triggery stanu (*Drive power-on time is long*, *NVMe available spare is low*) nie mają ręcznego zamykania: wartość jest czytana co godzinę, a ręcznie zamknięty problem wróciłby przy następnej wartości.
- *Ethernet Interface Discovery* zostaje z `^eth[0-3]$`: na TVS-473e `eth4` (ifIndex 6) ma stan down i ifHighSpeed 0, a QTS pokazuje cztery adaptery (Intel I211), wszystkie podłączone. `ifDescr` = nazwa interfejsu, `ifAlias` pusty, więc modelu karty nie da się pokazać.
- Bez zmian po przeglądzie: interwały, pozostałe atrybuty SMART (NVMe *Data Units Written* rozważone i odrzucone), przejście reguł SNMP na `walk[]`, klucze itemów po `{#SNMPINDEX}`.

---

### v4.3.0 – 30.11.2026

**Wersja Zabbix:** 8.0

Wydanie pomocnicze. Nic z 4.2.0 w itemach i triggerach nie zmienia nazwy ani nie jest usuwane; import na 4.2.0 tylko dodaje elementy i zachowuje historię. Zmienia się dashboard szablonu (patrz *Dashboard*).

#### ✨ Dodano

- **USB drives: Raw data** (`qnap.usb.walk`) – SNMP `walk[]` tabel dysków QTS (starsza kolumna jednostki `1.3.6.1.4.1.24681.1.4.1.1.1.1.5.2.1.3`, slot, model i numer seryjny z QTS-MIB `1.3.6.1.4.1.55062.1.10.2.1.2/.4/.5`), co 2m, historia 1d, tagi `component: external`, `scope: audit`; *SNMP walk to JSON* i JavaScript, który zostawia wiersze z jednostką pasującą do `{$QNAP.DRIVE.ENC.USB}`, usuwa interfejs w nawiasie z modelu i sortuje po porcie.
- **USB drives: Connected count** (`qnap.usb.count`) – zależny, `$.length()`, discard unchanged z heartbeat 1h.
- **USB drives: List** (`qnap.usb.list`) – zależny, tekst, historia 90d; JavaScript zwraca liczbę dysków, potem `port N: model (numer seryjny)` połączone `; `, np. `1 drive: port 4: Kingston DataTraveler 2.0 (C8600088614DEF606A15A200)`, albo `0 drives`; discard unchanged z heartbeat 1h.
- Trigger **USB drives changed on {HOST.NAME}** na *USB drives: List* (Warning, `last(#1)<>last(#2)`, nazwa zdarzenia `USB drives changed on {HOST.NAME}: now {ITEM.LASTVALUE1}`, operational data `Now connected: {ITEM.LASTVALUE1}`, OK event generation *None*, *Multiple*, ręczne zamykanie, link *Open QTS*, tagi `component: external`, `scope: audit`). Sprawdzone na TVS-473e: port 4, odłączenie, port 1, odłączenie – jedno zdarzenie na zmianę, każde z listą po zmianie.
- *SMART Error Counters Discovery* wykrywa też **Reported_Uncorrect_Error** (SMART 187) i **End-to-End_Error** (184); krótkie nazwy `Reported unc.` i `End-to-End` w JavaScripcie *SMART attributes: Raw data*. 7 nowych itemów na TVS-473e, 4 na TS-251, wszystkie 0; przed dodaniem sprawdzone, że wartości surowe to zwykłe liczniki.

#### 🔧 Zmieniono

- *External Drive Discovery (USB/eSATA)* i *USB Drive Hardware Discovery*: interwał 1h → 15m.
- Opis *SMART Error Counters Discovery* wymienia 187 i 184.

#### 📊 Dashboard

- Nowa strona **Storage: SMART** za *Storage: Physical*, dwa widgety *Top items* (układ pionowy, sortowanie po nazwie itemu, limit 100, bez nagłówka kolumn):
  - *SMART error counters* – siedem wzorców liczników błędów (`/dev/*: Current_Pending_Sector`, `Uncorrectable_Sector_Count`, `Offline_Uncorrectable`, `Media and Data Integrity Errors`, `Criti*al Warning`, `Reported_Uncorrect_Error`, `End-to-End_Error`), czerwone (`FF465C`) od 1;
  - *Reallocated sectors and NVMe wear* – `/dev/*: Reallocated sectors` (żółte od 1) i `/dev/*: Percentage used` (żółte od 70, czerwone od 80).
- *Storage: Physical*: usunięte kafelki *Reallocated sectors*, *SMART error counters* i *NVMe wear* (zastąpione przez *Storage: SMART*).

---

### v4.2.0 – 28.11.2026

**Wersja Zabbix:** 8.0

Wydanie pomocnicze. Nic z 4.1.0 nie zmienia nazwy ani nie jest usuwane; import na 4.1.0 tylko dodaje elementy i zachowuje historię.

#### ✨ Dodano

- **SMART attributes: Raw data** (`qnap.smart.walk`) – SNMP `walk[]` tabeli SMART QTS-MIB `1.3.6.1.4.1.55062.1.10.3.1` (kolumny 2 urządzenie, 3 nazwa atrybutu, 8 wartość surowa), co 1h, historia 1d; preprocessing *SNMP walk to JSON* i JavaScript zmieniający nazwy pól na `dev`, `attr`, `raw`. Sprawdzone: 124 atrybuty 4 dysków HDD, 2 NVMe i pendrive'a.
- Trzy zależne reguły odkrywania na tym itemie (makra LLD `{#SMARTDEV}` = `$.dev`, `{#SMARTATTR}` = `$.attr`, `{#SMARTSHORT}` = `$.short` – krótka nazwa atrybutu dodawana w kroku JavaScript (`Pending`, `Uncorrectable`, `Offline uncorr.`, `Media errors`, `Critical warn`; dla innych atrybutów pełna nazwa); zależne prototypy itemów wybierają wartość JSONPath `$[?(@.dev == '{#SMARTDEV}' && @.attr == '{#SMARTATTR}')].raw.first()`, discard unchanged 1d, historia 90d):
  - **SMART Reallocated Sectors Discovery** (`Retired_Block_Count`, `Reallocated_Sector_Ct`) – `{#SMARTDEV}: Reallocated sectors`; trigger *Reallocated sector count has increased* (Warning, `last(#1)>last(#2)`, bez odzyskania, zamykany ręcznie);
  - **SMART Error Counters Discovery** (`Current_Pending_Sector`, `Uncorrectable_Sector_Count`, `Offline_Uncorrectable`, `Media and Data Integrity Errors`, `Critial Warning`, `Critical Warning`) – `{#SMARTDEV} {#SMARTSHORT}: {#SMARTATTR}`, np. `/dev/sda Pending: Current_Pending_Sector`; trigger *{#SMARTATTR} is above zero* (High);
  - **SMART NVMe Wear Discovery** (`Percentage Used`) – `{#SMARTDEV}: Percentage used`; trigger *NVMe wear is high (>={$SMART.NVME.USED.WARN}%)* (Warning).
  - 18 itemów na testowym NAS-ie; `/dev/sda` (HDD3) ma 8 realokowanych sektorów, wszystkie liczniki błędów 0, zużycie NVMe 5 %.
- Makro `{$SMART.NVME.USED.WARN}` (80).
- Prototyp triggera **{wolumen}: Status is not responding (No data)** w *Logical Volume Discovery* (Average, `nodata(…qnap.volume.status…,2h)`, zależy od *Host is unavailable* i *No SNMP data collection*, zamykany ręcznie); 17 triggerów na testowym NAS-ie.
- Trigger **SMART attributes are not responding (No data)** na *SMART attributes: Raw data* (Average, `nodata(…qnap.smart.walk,2h)=1 or length(last(…qnap.smart.walk))<=2` – brak wartości przez 2 godziny albo pusta lista; zależy od *Host is unavailable* i *No SNMP data collection*, zamykany ręcznie).
- Itemy **ICMP loss** (`icmppingloss`, %) i **ICMP response time** (`icmppingsec`, s), co 1m; triggery *High ICMP ping loss* (`min(5m) > {$ICMP_LOSS_WARN}` i `< 100`) oraz *High ICMP ping response time* (`avg(5m) > {$ICMP_RESPONSE_TIME_WARN}`), Warning, oba zależą od *Host is unavailable*. Makra `{$ICMP_LOSS_WARN}` (20) i `{$ICMP_RESPONSE_TIME_WARN}` (0.15).
- Prototypy itemów obliczanych **Pool {#POOLID}: Time until full** (`qnap.pool.timeleft[{#SNMPINDEX}]`) i **{wolumen}: Time until full** (`qnap.volume.timeleft[{#SNMPINDEX}]`): `timeleft(…free…,7d,0)`, co 30 min, jednostka `s`; preprocessing *In range* 0–315360000 s z `-1` przy błędzie; mapa wartości **QNAP Time Until Full** (`-1` = *Not decreasing*).

#### 🔧 Zmieniono

- *Will be full in less than N days* (pula i wolumen) korzystają z itemów *Time until full* zamiast `timeleft()` w wyrażeniu; te same progi i zamykanie (problem poniżej N dni, zamknięcie powyżej 2×N dni albo przy *Not decreasing*). *Operational data* = `Time until full: {ITEM.LASTVALUE1}, Free: {ITEM.LASTVALUE3}`; włączone *Allow manual close*.
- Triggery temperatury dysków, ich wyrażenia odzyskania, opisy i opis itemu *Temperature* używają `{$TEMP.DISK.WARN:"{#DRIVESLOT}"}` i `{$TEMP.DISK.CRIT:"{#DRIVESLOT}"}`; opisy makr wspominają kontekst. Bez makr hosta z kontekstem nic się nie zmienia (50/60 °C).

#### 📊 Dashboard

- *Storage: Physical*: kafelki *Reallocated sectors* (`/dev/*: Reallocated sectors`, zielone 0, żółte od 1), *SMART error counters* (pięć wzorców itemów, etykiety np. `sda Pending` albo `nvme0n1 Critical warn`, rozmiar etykiety 18 i wartości 40, żeby pełne nazwy się mieściły, zielone 0, czerwone od 1) i *NVMe wear* (`/dev/nvme*: Percentage used`, żółte od 70, czerwone od 80), jeden rząd pod *HDD Temperatures*.
- *Network & Services*: wykres *ICMP response time* (min/avg/max w legendzie) i kafelek *ICMP loss* z małym wykresem (żółty od 1 %, czerwony od 20 %).
- *Storage: Logical*: kafelek *Time until full* (`*: Time until full`, na całą szerokość pod *IOPS*/*Latency*; czerwone poniżej 30 dni, żółte 30–60 dni, zielone powyżej 60 dni albo *Not decreasing*).

---

### v4.1.0 – 27.11.2026

**Wersja Zabbix:** 8.0

Wydanie pomocnicze. Nic z 4.0.0 nie zmienia nazwy ani nie jest usuwane; import na 4.0.0 tylko dodaje elementy i zachowuje historię.

#### ✨ Dodano

- **Prototyp triggera *{wolumen}: High I/O latency (>{$VOL.LATENCY.WARN:"{#VOLNAME}"} ms for 15m)*** w *Disk Performance Discovery* (Warning, `scope: performance`, link *Open QTS*, operational data *Current*):
  - wyrażenie `min(…qnap.disk.latency[{#SNMPINDEX}],15m) > {$VOL.LATENCY.WARN:"{#VOLNAME}"}`;
  - odzyskanie `max(…,15m) < {$VOL.LATENCY.WARN:"{#VOLNAME}"}*0.8`;
  - na testowym NAS-ie powstało 17 triggerów.
- Makro `{$VOL.LATENCY.WARN}` (50 ms) z kontekstem dla wolumenu; wartość dobrana na podstawie 7 dni danych (wolumeny HDD do 41 ms w sposób ciągły, pojedyncze skoki ok. 65 ms, NVMe poniżej 5 ms).
- **USB Drive Hardware Discovery** (`qnap.usb.drive.discovery`) – dyski USB z tabeli dysków QTS (makra LLD `{#USBENC}` ze starszej kolumny jednostki, `{#USBPORT}` z kolumny slotu QTS-MIB; filtr `{#USBENC}` pasuje do `{$QNAP.DRIVE.ENC.USB}`; itemy trzymane 365 dni, bez wyłączania):
  - `USB port N: Serial number` – `qnap.usb.drive.serial[{#SNMPINDEX}]`, QTS-MIB `1.3.6.1.4.1.55062.1.10.2.1.5`, co 1h, discard unchanged 1d;
  - `USB port N: Model` – `qnap.usb.drive.model[{#SNMPINDEX}]`, QTS-MIB `1.3.6.1.4.1.55062.1.10.2.1.4`, interfejs w nawiasie usuwany wyrażeniem regularnym;
  - sprawdzone z pendrive'em Kingston DataTraveler w porcie USB 4.
- Makro `{$QNAP.DRIVE.ENC.USB}` (`^33$`).

#### 🔧 Zmieniono

- Dodane operational data: *Interface is down* (`Current state`), *High bandwidth utilization* (`In`, `Out`), *Fan: Speed is too low or stopped* (`Current speed`), *USB drive: Low free space* (`Free` / `Total`).

---

### v4.0.0 – 27.11.2026

**Wersja Zabbix:** 8.0

Wydanie główne. Zawiera nieopublikowane wersje robocze 3.1.0–3.4.0 oraz poniższe zmiany. Klucze istniejących itemów bez zmian, więc historia zostaje, ale zmieniły się nazwy triggerów, nazwy itemów dysków zewnętrznych i część tagów `scope` – przed importem przeczytaj w README *Uwagi do aktualizacji (3.0.0 → 4.0.0)*.

#### ✨ Dodano

- **Storage Pool Discovery** (`qnap.pool.discovery`) – wykrywa pule pamięci z tabeli pul QTS-MIB `1.3.6.1.4.1.55062.1.10.7.1`:
  - `Pool N: Total capacity` – `qnap.pool.total[{#SNMPINDEX}]`, bajty;
  - `Pool N: Free space` – `qnap.pool.free[{#SNMPINDEX}]`, bajty (zgodne z wolnym miejscem puli w QTS, Pamięć masowa i migawki);
  - `Pool N: Space utilization` – `qnap.pool.util[{#SNMPINDEX}]`, wyliczany, %;
  - triggery *Pool N: Low free space* (Warning) i *Pool N: Critically low free space* (High); Warning zależy od High.
- Makra `{$POOL.FREE.MIN.WARN}` (20) i `{$POOL.FREE.MIN.CRIT}` (10), z kontekstem – numerem puli.
- **Prognoza zapełnienia** – prototypy triggerów *Pool N: Will be full in less than {$POOL.FULL.DAYS.WARN} days* i *{volume}: Will be full in less than {$VFS.FULL.DAYS.WARN} days* (Warning):
  - wyrażenie `timeleft(…free…,7d,0) < {$…FULL.DAYS.WARN:"…"}*86400`, zamknięcie, gdy prognoza przekroczy dwukrotność progu;
  - każdy zależy od *Critically low free space* tej samej puli lub wolumenu.
- Makra `{$POOL.FULL.DAYS.WARN}` (30), `{$VFS.FULL.DAYS.WARN}` (30), `{$NET.IF.ERRORS.WARN}` (2), `{$NET.IF.CONTROL}` (1), `{$QNAP.WEB.SCHEME}` (`http`); pierwsze cztery obsługują kontekst.
- Link **Open QTS** w menu problemu (`{$QNAP.WEB.SCHEME}://{HOST.CONN}:{$QNAP.WEB.PORT}/`) w 24 triggerach i prototypach (pamięć masowa, dyski, wentylatory, temperatury, pułapki, firmware, restart). Triggery sieciowe i *No data* nie mają linku.
- *System Component Discovery*: override *Watchdog exclusion for QM2 cards* nie tworzy też itemu temperatury dla kart QM2 (raportują `-100`).
- **Status wolumenu** – prototyp itemu *{volume}: Status* (`qnap.volume.status[{#SNMPINDEX}]`, QTS-MIB `1.3.6.1.4.1.55062.1.10.9.1.5`, tekst) i prototyp triggera *{volume}: Status is not Ready* (High, link *Open QTS*).
- **Memory: Available** (`vm.memory.available`) – HOST-RESOURCES-MIB `hrStorage` *Available memory* (indeks 11), KB × 1024.
- Trigger **High memory utilization (>{$MEMORY.UTIL.MAX}% for 5m)** (Average), zamknięcie poniżej progu − 5 %, zależy od *Memory metrics are not responding*; makro `{$MEMORY.UTIL.MAX}` (90).
- **Numer seryjny dysku** – prototyp itemu *{#DRIVESLOT}: Serial number* (`qnap.drive.serial[{#DRIVESLOT}]`, QTS-MIB `1.3.6.1.4.1.55062.1.10.2.1.5`, co 24h, `scope: inventory`); ten sam indeks co tabela dysków QTS (sprawdzone).
- Makro `{$QNAP.DRIVE.ENC.EXCLUDE}` (`^33$`) – ID jednostek QNAP pomijanych przez *Physical Drive Discovery* (33 = USB).

#### 🔧 Zmieniono

- **Physical Drive Discovery pomija dyski USB:** podłączony dysk USB pojawia się w tabeli dysków QTS (jednostka 33, SMART `Abnormal`, bez etykiety slotu), a reguła kończyła się błędem *item prototype with the same key already exists* (sprawdzone). Nowe makro LLD `{#DRIVEENC}` (`1.3.6.1.4.1.24681.1.4.1.1.1.1.5.2.1.3`) i filtr: `{#DRIVEENC}` nie pasuje do `{$QNAP.DRIVE.ENC.EXCLUDE}`, `{#DRIVESLOT}` istnieje.
- **Dyski zewnętrzne w dokładnych bajtach:** *Free space*, *Total size* i *Status* czytają tabelę wolumenów QTS-MIB `1.3.6.1.4.1.55062.1.10.9.1` (kolumny 4, 3 i 5; rozmiary KB × 1024) zamiast tekstu z `1.3.6.1.4.1.24681.1.2.17.1`; preprocessing JavaScript usunięty. Ten sam indeks w obu tabelach (sprawdzone z pendrive'em 8 GB; zgodne co do bajta z `hrStorage`).
- **Nazwy dysków zewnętrznych:** nowe makro LLD `{#EXTLABEL}` (etykieta wolumenu, kolumna 8 QTS-MIB); itemy `USB drive {#EXTLABEL} (port N): Free space / Total size / Status`, triggery `…: Connected`, `…: Status is not Ready` (status w operational data), `…: Low free space (<{$EXT.FREE.MIN}%)`. Port wyciągany z nazwy QTS przez `regsub`.
- *SNMP Agent is unreachable* → **No SNMP data collection** (nazwa z szablonów Zabbix); wszystkie zależności zaktualizowane.
- *Fan N: System reports failure (Error Code: …)* → **Fan N: System reports failure**; kod statusu w operational data, więc każdy problem ma tę samą nazwę.
- Opis *Physical Drive Discovery*: etykiety slotów sprawdzone (`HDD1`–`HDD4` = zatoki 3.5" 1–4, `HDD5`–`HDD6` = gniazda M.2 karty QM2).
- **Wolumeny w dokładnych bajtach:** *{volume}: Free space* i *{volume}: Total size* czytają tabelę wolumenów QTS-MIB `1.3.6.1.4.1.55062.1.10.9.1` (kolumny 4 i 3, KB × 1024) zamiast parsować tekst z `1.3.6.1.4.1.24681.1.2.17.1`; preprocessing JavaScript usunięty. Ten sam indeks w obu tabelach (sprawdzone na 17 wolumenach, maks. różnica 0,08 %). Nazwy wolumenów nadal ze starszej tabeli.
- **High error rate** (*Ethernet Interface Discovery*): zgłasza się, gdy błędy przychodzące lub wychodzące przekraczają `{$NET.IF.ERRORS.WARN}` błędów/s przez 5 minut (było: każdy błąd w 5 minutach); ważność High → **Warning**; zamknięcie poniżej 80 % progu; operational data `In: … , Out: …`.
- **Memory utilization** liczone z *Memory: Available* (szacunek jądra o dostępnej pamięci, jak w szablonach Zabbix dla Linuksa) zamiast z *Memory: Free* z MIB QNAP, które jest nieco wyższe niż pamięć, którą da się naprawdę zwolnić (testowy NAS: Free 13,6 GB, Available 12,7 GB; wykorzystanie 55,9 % → 58,8 %). *Memory metrics are not responding* pilnuje teraz *Memory: Available*.
- *SMB service is down* i *QTS web interface is down* zależą tylko od *Host is unavailable* (wcześniej także od *SNMP Agent is unreachable*, obecnie *No SNMP data collection*, co ukrywało alarmy testów TCP, gdy zawiesiła się tylko usługa SNMP w QTS).
- *Fan N: Speed is too low or stopped* zależy od *Fan N: System reports failure*.
- *High bandwidth utilization*: zamknięcie poniżej `{$NET.IF.UTIL.MAX}` − 10 (było na sztywno 70 %).
- *High CPU utilization*: operational data `Current: …`.
- Małe litery w środku nazw itemów i triggerów, np. *ICMP ping*, *Service status: SMB (file sharing)*, *SMART status code*, *Is global spare*, *Fan N: Status code*, *RAID N: Total capacity*, *SMB service is down*, *QTS web interface is down*, *CPU usage data is not responding*. Klucze bez zmian.
- Preprocessing JavaScript (tekst statusu SMART, status RAID): komentarze i komunikat błędu po angielsku.
- **Interface is down:** zgłasza się tylko, gdy `{$NET.IF.CONTROL:"{#IFNAME}"}` = 1.
- **Triggery temperatury dysków:** histereza 5 °C (wyrażenia przywrócenia).
- **Nazwy triggerów** – wszystkie kończą się na `on {HOST.NAME}`; zmienione: *Host is unavailable*, *System has been restarted*, *Interface speed changed*, *High bandwidth utilization*, *High error rate*, *Drive Health is NOT Good* → *SMART status is not Good*, *Temperature is critical/high* (miejsce nawiasu).
- Operational data: *Interface speed changed* `Current: …`, *SMART status is not Good* `Status: …`, *Low free space* wolumenu `Free: … / Total: …`.
- Tag `scope`: `health` → `availability` w triggerach *No data* komponentów systemu, statusu SMART, prędkości wentylatora i statusu RAID.
- Trigger *No data* temperatury dysku: `on {HOST.NAME}` i *Allow manual close* jak w pozostałych triggerach *No data*.
- Nazwy itemów i triggerów RAID ujednolicone do `RAID N: …`.
- *Is Global Spare*: interwał 1h z *Discard unchanged with heartbeat*.
- Prototyp itemu **RAID N: Free Space** tworzy się wyłączony; opis wyjaśnia dlaczego (QTS raportuje 0 – cała grupa RAID jest oddana puli).
- Zaktualizowane opisy szablonu i reguły *RAID Group Discovery* (grupy RAID nie są już nazywane pulami).

#### 📊 Dashboard

- *System Overview*: lista problemów **QTS events (SNMP traps)** – problemy z tagiem `qts_module`, wszystkie poziomy ważności łącznie z Information, `qts_module` na pierwszym miejscu.
- *Storage: Logical*: kafelki **Free Space** – wolne miejsce każdego wolumenu z krótkimi nazwami wolumenów.
- *Hardware Health*: wykres **Temperatures** – temperatura CPU i systemu w czasie z liniami progów triggerów.
- *Active Alerts* ukrywa problemy z tagiem `qts_module`, żeby zdarzenia z pułapek nie wyświetlały się dwa razy.
- *Network & Services*: osobne wykresy *Inbound* i *Outbound* połączone w jeden wykres **Network Traffic**; ruch wychodzący rysowany pod zerem dzięki opcji zbioru danych *Invert values* z Zabbix 8.0.
- *Storage: Logical*: wyrównane wysokości widgetów.
- Pokaz slajdów nie startuje już automatycznie.
- *Storage: Logical*: kafelki **Pool Free Space**.
- *Space Utilization (%)* pokazuje też pule (wzorzec `*: Space utilization`).
- *System Overview*: rząd stanu pamięci masowej – kafelki **Disk SMART Status**, **RAID Groups Status** i **Pools** (zajętość pul, żółty od 80 %, czerwony od 90 %, zgodnie z `{$POOL.FREE.MIN.WARN}`/`{$POOL.FREE.MIN.CRIT}`).
- *Network & Services*: lista **Interface Health** – wynegocjowana prędkość oraz błędy przychodzące i wychodzące każdego portu.
- *Disk SMART Status*: wartość `-1` (Error) jest czerwona zamiast szarej.
- *RAID Groups Status*: wartość `0` (Unknown/Error) jest czerwona zamiast szarej.
- Wskaźnik *CPU Temperature*: żółty od 75 °C, czerwony od 85 °C (było 60/80), zgodnie z `{$TEMP.CPU.CRIT}`.
- Wskaźnik *System Temp*: żółty od 60 °C, czerwony od 65 °C (było 65/85), zgodnie z `{$TEMP.SYSTEM.CRIT}`.
- *Hottest Drives*: żółty od 50 °C, czerwony od 60 °C (było 45/60/75), zgodnie z `{$TEMP.DISK.WARN}`/`{$TEMP.DISK.CRIT}`.
- Jedna paleta kolorów na wszystkich stronach; *Hardware Health* (wentylatory, rdzenie CPU) miała inne odcienie.
- Nowa kolejność strony *Storage: Logical*: stan RAID i zajętość, potem wolne miejsce pul i wolumenów, na końcu IOPS i opóźnienie.
- *Interface Health*: błędy zielone przy 0, żółte powyżej 0, czerwone od 2 błędów/s (zgodnie z `{$NET.IF.ERRORS.WARN}`).

#### 🗑 Usunięto

- Prototyp wykresu kołowego z temperaturą jednego dysku (*Physical Drive Discovery*).
- *Hardware Health*: wskaźniki *CPU Temperature* i *System Temp* (dublowały wskaźniki ze strony *System Overview*).

---

### v3.0.0 – 24.11.2026

**Wersja Zabbix:** 8.0

Wydanie główne: obsługa pułapek SNMP ze zdarzeniami QTS, spójne nazwy, tagi i dwujęzyczna dokumentacja, mniej fałszywych i zdublowanych alarmów, a wszystkie progi wpisane na sztywno przeniesione do makr. Format eksportu to teraz Zabbix 8.0, więc szablonu nie da się już zaimportować do 7.4. Klucze itemów się nie zmieniły, więc przy aktualizacji istniejącego hosta historia zostaje – zobacz *Uwagi do aktualizacji* w README.

#### ⚠️ Zmiany łamiące zgodność

- **Wymagany Zabbix 8.0+** (format eksportu `8.0`; nie da się go zaimportować do Zabbix 7.4).
- **Pułapki SNMP wymagają odbiornika** na serwerze lub proxy Zabbix: `snmptrapd` z `zabbix_trap_handler.sh`, `SNMPTrapperFile` i `StartSNMPTrapper=1` – zobacz README. Bez niego itemy pułapek po prostu pozostają puste.

#### ✨ Dodano

- **Pułapki SNMP (QTS-MIB, enterprise 55062)** z podziałem na poziomy zdarzeń QTS:
  - `System: Last SNMP trap (Error)` – `snmptrap["55062\.1\.12\.2\.0\.4\b"]`, trigger *QNAP error* (High);
  - `System: Last SNMP trap (Warning)` – `snmptrap["55062\.1\.12\.2\.0\.2\b"]`, trigger *QNAP warning* (Warning);
  - `System: Last SNMP trap (other)` – `snmptrap.fallback`, trigger *QNAP SNMP trap (other)* (Information).
  - Treść komunikatu QTS trafia do nazwy problemu, a moduł QTS (np. `Security Center`, `Storage & Snapshots`) do tagu `qts_module`.
  - Triggery pułapek mają generowanie problemów *Multiple* i brak automatycznego zamknięcia – każde zdarzenie QTS to osobny problem zamykany ręcznie.
- **Makra:** `{$NET.IF.UTIL.MAX}` (80), `{$FAN.SPEED.MIN}` (200), `{$EXT.FREE.MIN}` (10) – zastępują progi wpisane na sztywno.
- **Dokumentacja:** opis szablonu; opisy EN/PL we wszystkich itemach, triggerach, regułach odkrywania i makrach (10 itemów nie miało opisu).

#### 🐞 Poprawiono

- **Status RAID:** mapowanie JavaScript przyjmuje też `Initializing` (wcześniej tylko `Initialing`); nieznana pisownia dawała `0` i fałszywy problem *Critical*.
- Mapa wartości `QNAP RAID Status`: etykieta `7 → Initialing` poprawiona na `Initializing`.
- **Prędkość interfejsu** czytana z `ifHighSpeed` (×1 000 000) zamiast 32-bitowego `ifSpeed`, który kończy się na 4,29 Gb/s.
- **Przeliczanie rozmiaru wolumenów** (*Free space*, *Total size*): wynik zaokrąglany do pełnych bajtów, a wartość nieliczbowa zgłasza błąd zamiast zapisywać `NaN`.
- **Pojemność dysków USB** nie miała jednostki – teraz `B`.
- Nazwy triggerów: brakujący nawias w *Temperature is high* i *CPU temperature is high*, zbędna spacja w *Fan … Speed is too low*.

#### 🔧 Zmieniono

- **Interface is down:** reaguje na zmianę stanu na inny niż up (zamiast tylko po `Up` w poprzedniej wartości) i zamyka się, gdy port znów jest `Up` (wyrażenie przywracające).
- **Nazwy wolumenów** skrócone w nazwach itemów, triggerów i wykresów: `[Volume QTS, Pool 1]` → `QTS (Pool 1)`. Makra z kontekstem nadal używają pełnej nazwy (`{$VFS.FREE.MIN.WARN:"[Volume QTS, Pool 1]"}`).
- **Interwały odpytywania:** temperatury (dyski, komponenty) 5m → 10m; pojemność wolumenów 15m → 30m; IOPS i opóźnienie wolumenów ustawione jawnie na 5m.
- `{$NET.IF.IFNAME.MATCHES}`: `^eth[0-3]+$` → `^eth[0-3]$` (cztery wbudowane porty; na TVS-473e ten sam wynik, czytelniejszy zamiar).
- **Tagi:** każdy item, trigger i prototyp ma `component` + `scope`; tam, gdzie ma to sens, dodano tag `cause`.
- *RAID maintenance or synchronization in progress* nie zależy już od krytycznego triggera RAID.
- Dashboard: pokaz slajdów startuje automatycznie.

#### 🗑 Usunięto / wyłączono

- *System temperature is high* – domyślnie wyłączony; ten sam alert daje System Component Discovery dla jednostki głównej.
- *External Drive Connected* – prototyp triggera domyślnie nieodkrywany (był stale otwartym problemem informacyjnym).
- Nieużywana mapa wartości `QNAP PSU Status` (TVS-473e nie raportuje zasilacza przez SNMP).

---

### v2.0.1 – 16.05.2026

#### 🐛 Poprawki błędów

- **Value mapa `QNAP RAID Status`:** Dodano brakujący wpis `11 → Failed`. Wcześniej, gdy macierz RAID wchodziła w stan krytyczny "Failed", Zabbix wyświetlał surową wartość liczbową zamiast czytelnego opisu.
- **Trigger `SMB Service is Down on {HOST.NAME}`:** Dodano brakujące pola `opdata` oraz `description` z instrukcją diagnostyczną. Trigger był jedynym w szablonie bez tych pól.

#### 📝 Poprawiono opisy itemów

- **`{#DRIVESLOT}: SMART Status Code`** — Zastąpiono placeholder `ok` właściwym opisem dwujęzycznym wyjaśniającym logikę kodów numerycznych oraz relację z itemem SMART Status Text.
- **`{#VOLUMENAME}: Free space`** — Zastąpiono placeholder `un` opisem dwujęzycznym dokumentującym preprocessing JavaScript i przeznaczenie itemu.
- **`{#VOLUMENAME}: Total size`** — Zastąpiono placeholder `un` opisem dwujęzycznym dokumentującym preprocessing JavaScript i przeznaczenie itemu.

---

### v2.0.0

**Wersja Zabbix:** 7.4

Wersja 2.0.0 to gruntowna przebudowa logiki alarmowania oraz optymalizacja zapytań SNMP. Głównym celem było wyeliminowanie fałszywych alarmów i dostosowanie szablonu do realiów pracy agenta SNMP w systemach QTS.

#### 🛠️ Poprawki i Optymalizacja

- **Odciążenie bazy danych Zabbix:** Dodano reguły `Discard unchanged with heartbeat` (od 1h do 24h) dla wszystkich statycznych parametrów inwentaryzacyjnych, co znacząco redukuje zapisy do bazy danych.
- **Dostosowanie interwałów (Polling Rate):** Zmieniono czasy odpytywania, aby zapobiec "dławieniu się" demona `snmpd` w QTS pod dużym obciążeniem. Parametry krytyczne (Sieć, CPU) odpytywane są co 1m, sprzęt (Dyski, Wentylatory, RAID) co 5m, a dane pojemnościowe co 15m.
- **Obsługa ujemnych kodów błędów:** Zmieniono typy danych w LLD dla Wentylatorów i SMART z `Unsigned` na `Numeric (float)`. QNAP używa wartości `-1` do raportowania awarii, co wcześniej skutkowało błędem "Not Supported" w Zabbixie.

#### 🧠 Zaawansowana Logika (JavaScript Preprocessing)

- **Wielostanowy Parser RAID:** Statusy RAID są teraz przetwarzane przez autorski skrypt JS, który mapuje 11 natywnych stanów tekstowych z MIB na konkretne wartości liczbowe. Dzięki temu system bezbłędnie odróżnia awarię (np. Degraded) od prac konserwacyjnych (np. Rebuilding).
- **Parser Dysków USB:** QNAP raportuje zajętość dysków USB jako tekst (np. "1.50 TB"). Skrypt JS w locie przelicza te jednostki na bajty, umożliwiając prawidłowe działanie triggerów matematycznych.

#### 🛡️ Redukcja fałszywych alarmów

- **Drzewo Zależności Usług:** Awarie sieci lub agenta SNMP natychmiast ukrywają podrzędne alerty. Brak odpowiedzi na Ping lub błąd SNMP wycisza powiadomienia o niedostępności SMB, WWW czy braku danych z czujników (`nodata`).
- **Histereza Sieciowa:** Trigger `Interface is down` reaguje wyłącznie na porty, które wcześniej były podłączone (`last(#2)=1`). Puste gniazda na switchu nie generują już fałszywych alarmów o utracie połączenia.
- **Filtrowanie skoków wydajności:** Utylizacja pasma sieciowego (`>80%`) oraz procesora (`>90%`) wykorzystuje okna czasowe `min(10m)` i `avg(10m)`. System ignoruje krótkie zatory, alarmując tylko o trwałym przeciążeniu.
