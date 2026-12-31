# Zabbix Template: QNAP QTS by SNMP

An optimized, native SNMP template for QNAP NAS devices running QTS (tested on TVS-473e and TS-251 with QTS 5.2, up to 5.2.12; QuTS hero not tested). Until version 4.5.0 it was named *SNMP QNAP TVS-473e*. Designed for production environments: SNMP polling of system health, storage and network, SNMP traps for QTS events, advanced JavaScript preprocessing, context macros and dependency trees to prevent alert fatigue.

**Template version:** 5.5.0 (Release)  
**Requires:** Zabbix 8.0+  
**Author:** Grzegorz Cześnik (grzegorz@net59.pl)

---

## ✅ What's New in Version 5.5.0 (vs 5.4.0)

Nothing from 5.4.0 is removed and no item key or tag of 5.4.0 changes; import over 5.4.0 adds one item, one item prototype, one trigger prototype and a dashboard widget, and changes the name, expression and description of the volume status trigger. Checked on TVS-473e (QTS 5.2.12) and TS-251 (QTS 5.2.11).
* **Memory of key applications:** item *Processes: Memory raw data* (one SNMP walk of `hrSWRunName` and `hrSWRunPerfMem`, every 15 minutes, not stored, timeout 10 s) and in *Process Discovery* the prototype *{process}: Memory used* – the total resident memory of all running processes of that name, in bytes. Checked against `snmpget` per PID: mysqld and smbd equal to the byte, Plex within 0.1 %; a difference for RTRR was one short-lived extra process. Dashboard *Services*: table *Memory of applications* (*Top items*).
* **Volume Warning state apart from critical states:** *{volume}: Status is not Ready* (High) is now *{volume}: Status is critical* (High) and fires for every status other than `Ready` and `Warning`; the new *{volume}: Status is Warning* (Average) covers `Warning`. Reason: QTS sets a volume to *Warning* when its used space passes the QTS space alert threshold (80 % by default), which also raises *Low free space* – a full volume no longer raises a High problem. Seen on TVS-473e: volume *Warning* together with the QTS trap *Volume … has reached the space alert threshold*. Expression test: `Warning` → only *Warning*; `Error` → only *critical*; `Ready` → none.
* **Checked on QTS 5.2.12:** after the update of TVS-473e from 5.2.11.3683 to 5.2.12.3715 no item is *Not supported*; *Firmware version has changed* showed `5.2.11.3683 → 5.2.12.3715`; UPS values, service flags (GET) and all fan tables are as before.
* **Checked and left out:** the CPU fan of the TVS-473 and the QTS *Smart Fan* settings (mode, thresholds) – in no SNMP table (NAS-MIB and QTS-MIB, all four fan tables walked again).

## ✅ What's New in Version 5.4.0 (vs 5.3.0)

Nothing from 5.3.0 is removed and no item key or tag of 5.3.0 changes; import over 5.3.0 adds one item and two macros, changes the formulas of the two *Time until full* item prototypes and the expression of *NFS service is down*. Checked on TVS-473e and TS-251 (QTS 5.2).
* **Trend period of the fill-up forecast as a macro:** `{$POOL.FULL.TREND}` and `{$VFS.FULL.TREND}` (default `7d`, as before) set the period of the free space trend used by *Pool {#POOLID}: Time until full* and *{volume}: Time until full*; context per pool or volume, e.g. `{$VFS.FULL.TREND:"[Volume VM_Data, Pool 1]"}`. Up to `31d` (the history of *Free space*). Checked: with the default all forecasts stay the same; a host macro `14d` for one volume on TVS-473e changed only that volume (19d 15h → 13d 3h), removing it brought the 7-day value back.
* **NFS v4:** item *Service status: NFS v4 enabled in QTS* (QTS-MIB `14.2`, `nfsV4IsEnabled`, every hour). *NFS service is down* now fires when TCP port 2049 does not answer while QTS reports NFS v2/v3 **or** NFS v4 as enabled, so a NAS that serves NFS v4 only is covered. Checked with `snmpget` and in Zabbix: TVS-473e – both flags 1, TS-251 – both 0. Expression test: port down with only NFS v4 enabled → problem; port down with both flags 0 → no problem; port up → no problem.
* **Dashboard:** *System Overview* – top row widths rebalanced, so the CPU model and the ping / SNMP dates are no longer cut; *Network & Services* – NFS port tile next to SMB and QTS web, smaller value, time and description fonts in these three tiles, smaller unit in *ICMP loss*; *Services* – new tiles *SSH* (yellow when on), *NFS v2/v3* and *NFS v4*, all six service tiles in one row at the bottom, the three counters wider at the top; *Storage: Logical* – fixed label size in *Time until full* (long volume names and *Not decreasing* are no longer cut, pools and volumes in one size), no decimals in *Pool status*.
* **Graph *VMs and containers*:** *Virtualization: Running VMs* and *Containers: Running containers* keep every reading (*Discard unchanged with heartbeat* `5m`, was `1h`), so the graph has data for periods shorter than an hour. The triggers on these items are closed manually, so they behave as before.
* **Checked and left out:** dependencies of the value triggers (temperatures, drives, space) on *No SNMP data collection*. Without new SNMP data `last()` keeps the last state and time-based functions become *Unknown*, so no new problems appear; the host and `nodata` triggers already depend on *Host is unavailable* → *No SNMP data collection*.

## ✅ What's New in Version 5.3.0 (vs 5.2.0)

Nothing from 5.2.0 is removed and no item key or tag of 5.2.0 changes; import over 5.2.0 adds elements and a dashboard page and changes the expression of *SNMP requests with a wrong community*. Checked on TVS-473e and TS-251 (QTS 5.2).
* **Wrong community requests per hour:** new calculated item *SNMP: Requests with wrong community per hour* (sum of the last hour, every 5 minutes). *SNMP requests with a wrong community* now uses it and shows *Last hour: N* in *Operational data* (was *Last 5 minutes*), so the problem shows the number that is compared with `{$QNAP.SNMP.BADCOMM.MAX}`. On TVS-473e the requests came from a Zabbix network discovery rule with SNMP checks and another community; the trigger description now names this case. Tested with the threshold set to -1 on the host: problem raised with *Last hour: 0*, resolved after the macro was removed.
* **Key QTS processes:** discovery rule *Process Discovery* (dependent on *Processes: Raw data*, no extra SNMP request) with *{process}: Running instances* for every running process whose name matches `{$QNAP.PROC.NAME.MATCHES}` (default `RTRR`, `dataBackupd`, `qsyncsrvd`, `mysqld`, `smbd`, `upsd`, `Plex Media Serv`) and the trigger *Process {process} is not running* (Average, manual close). Only running processes are discovered, so an application that is not installed raises no problem. A process that stops is not disabled: its item gets 0 and the trigger fires; the item is deleted 7 days after the process stopped. Checked: 7 processes on TVS-473e, 4 on TS-251 (`mysqld`, `qsyncsrvd`, `smbd`, `upsd`), counts equal to the process walk. Test: Plex Media Server stopped in App Center → *Process Plex Media Serv is not running* (*Running instances: 0*); started again → resolved. `RTRR` over 7 days: never below 2 processes, up to 4 during replication jobs.
* **Telnet, FTP and SSH in QTS:** items *Service status: Telnet enabled in QTS*, *FTP enabled in QTS*, *FTP without encryption allowed*, *FTP anonymous access enabled* and *SSH enabled in QTS* (QTS-MIB `14.8`, `14.10`, `14.11`, `14.15`, `14.5`, every hour) and triggers *Telnet is enabled* (High), *FTP without encryption is enabled* (Warning, only while FTP is enabled), *Anonymous FTP access is enabled* (High, only while FTP is enabled) and *SSH is enabled* (Warning). Switched off per host with `{$QNAP.TELNET.CONTROL}`, `{$QNAP.FTP.CONTROL}` and `{$QNAP.SSH.CONTROL}` = 0. Checked against QTS on both NAS: Telnet, FTP and SSH off → 0; standard FTP allowed → 1. Test: SSH enabled in QTS on TVS-473e → *SSH is enabled* raised; disabled → resolved.
* **Correction to 5.1.0:** QTS 5.2 does return the SSH, Telnet and FTP flags of QTS-MIB – they answer a direct GET (used by Zabbix SNMP items), but are not shown by `snmpwalk`. 5.1.0 listed them as not returned.
* **Dashboard page *Services*:** tiles for running VMs and containers, wrong community requests in the last hour (red from 1), Telnet (red when on), FTP and FTP without TLS (yellow when on); *Processes* honeycomb (red at 0, green from 1); graphs *VMs and containers* and *SNMP wrong community*; *Service problems* (tag `scope: security` or `component: application`).
* **Dashboard:** smaller description and time fonts in the item value tiles of *System Overview*, *Network & Services* and *UPS*.
* **Checked and left out:** "update available" for QTS applications. The *latest version* column of applicationsTable does not follow App Center (QKVM / Virtualization Station: installed and *latest version* 4.2.1.127, while App Center offered 4.2.1.148, also after refreshing App Center); the other application columns and scalars of QTS-MIB return *No Such Object*. No other SNMP source was found.

## ✅ What's New in Version 5.2.0 (vs 5.1.0)

Nothing from 5.1.0 is removed and no item key, tag or trigger expression of 5.1.0 changes; import over 5.1.0 adds elements and a dashboard page. Checked on TVS-473e (QTS 5.2).
* **SNMP requests with a wrong community:** item *SNMP: Requests with wrong community* (SNMPv2-MIB `snmpInBadCommunityNames`, every 5 minutes, *Simple change* = requests since the previous check) and trigger *SNMP requests with a wrong community* (Warning, sum over 1 hour above `{$QNAP.SNMP.BADCOMM.MAX}`, default 0). Shows that a device or program asks the NAS with an old or wrong community, or that SNMP is reachable from an untrusted network. On TVS-473e the counter grew from 549 to 569 with the same snmpd uptime.
* **Running VMs and containers:** master item *Processes: Raw data* (HOST-RESOURCES-MIB `hrSWRunName`, walk every 5 minutes, about 1100 entries in 1.1 s on TVS-473e) and dependent items *Virtualization: Running VMs* (processes `qemu-system-x86`) and *Containers: Running containers* (processes `containerd-shim`); triggers *Number of running VMs decreased* and *Number of running containers decreased* (Warning, previous → current number in the event name, manual close). Checked: 6 processes = 6 running VMs in Virtualization Station, 2 processes = 2 running containers in Container Station. VM test: VM stopped, problem *… 6 → 5* raised.
* **Dashboard page *UPS*:** model, connection, status, manufacture date, battery type, warning level, gauges for battery charge (red below 50 %, yellow below 90 %) and load (yellow from 60 %, red from 80 %), graph of battery charge and load with problems, UPS problems (tag `component: power`).
* **Checked and left out:** names of VMs and containers (SNMP gives only the VM UUID and the Docker ID in `hrSWRunParameters`; per-VM monitoring with a UUID → name macro is planned), the power supply table of NAS-MIB (one row per enclosure – NAS, QM2 card, BOOT, USB – fan and temperature `-1`/`0`, status always `0`), UPS battery age (the manufacture date is that of the UPS, not of the battery).

## ✅ What's New in Version 5.1.0 (vs 5.0.0)

Nothing from 5.0.0 is removed and no item key or tag changes; import over 5.0.0 adds elements and changes the expression of *NFS service is down*. SNMP readings checked on TVS-473e and TS-251 (QTS 5.2).
* **Thin volumes:** item prototype *{volume}: Thin volume* in *Logical Volume Discovery* (QTS-MIB volume table, column 7 `volumeThin`, every hour): *Yes (thin)* / *No (thick or static)*. A thin volume takes space from the pool only when data is written, so the pool free space matters, not only the volume free space. Checked: the 17 thick volumes of TVS-473e return 0, the 2 thin volumes of TS-251 return 1 – the same as QTS *Storage & Snapshots* shows.
* **UPS detection:** items *UPS: Connection* (QTS-MIB `upsStatus`: 1 = Connected, -1 = Not detected) and *UPS: Status* (`sysUPSStatus`, text `ok` / `unknown`), every 2 minutes; trigger *UPS is not detected* (Average), switched off per host with `{$QNAP.UPS.CONTROL}` = 0. QTS logs connecting and disconnecting the UPS as *Information* events, which are not sent as traps, so polling is the only source. Checked on TVS-473e (APC Back-UPS XS 1400U on USB): USB cable unplugged → `unknown` / `-1`; plugged in → `ok` / `1`.
* **UPS data:** *UPS: Model*, *Manufacturer*, *Serial number*, *Manufacture date* and *Battery type* (every hour), *UPS: Load* and *UPS: Battery charge* (%, every 2 minutes), *UPS: Battery charge warning level* (%, the level set in the UPS); triggers *UPS battery charge is below the warning level* (High) and *High UPS load (>{$QNAP.UPS.LOAD.MAX}% for 15m)* (Warning, default 80 %). These OIDs (QTS-MIB `13.2`–`13.9`) are not shown by `snmpwalk`, but answer a direct GET, which Zabbix uses for SNMP items. Checked on both NAS with an APC Back-UPS XS 1400U and XS 700U. Errors and empty values are discarded in preprocessing.
* **NFS trigger follows QTS:** item *Service status: NFS v2/v3 enabled in QTS* (`nfsV2V3IsEnabled`, every hour); *NFS service is down* fires only when QTS reports NFS v2/v3 as enabled, so a NAS without NFS needs no macro. Checked: TVS-473e `1` (NFS used), TS-251 `0` (NFS not used).
* **Template description** ends with the project page link.
* **Checked and left out:** `sysPowerStatus` (always 0; a failure cannot be tested on a NAS with one power supply), the SSD cache flag of volumes and SSD cache statistics (cache not used on either NAS; a USB volume returned `-1`, not in the MIB), NFS v4, SSH, Telnet and FTP flags (QTS 5.2 does not return them).

## ✅ What's New in Version 5.0.0 (vs 4.5.0)

No item key, tag or trigger expression of 4.5.0 changed; the template and its dashboard are renamed, import over 4.5.0 adds elements, changes the event name of two triggers and adds widgets. Tested on TVS-473e and TS-251 (QTS 5.2). Version 4.6.0 was not released separately.
* **New name:** the template is now **QNAP QTS by SNMP** (was *SNMP QNAP TVS-473e*), the dashboard **QNAP QTS Overview** (was *QNAP TVS-473e Overview*), the file `QNAP QTS by SNMP.yaml`. The template works with any QNAP NAS running QTS that answers QTS-MIB, not only the TVS-473e. UUIDs are unchanged.
* **Previous and new version in the event name:** *Firmware version has changed* and *App {#APPNAME}: Version changed* get the event name `…: {FUNCTION.VALUE2} → {FUNCTION.VALUE1}` – the versions at the time of the change, e.g. *App QVPN: Version changed on QNAP TVS-473e: 3.4.1640 → 3.4.1640-test*. *Operational data* is removed (it showed the current value, not the one at the event). Tested on Zabbix 8.0 on both NAS (40 test events each way). A deliberate exception to "no changing values in names": one-off events closed manually.
* **Swap:** items *Swap: Total*, *Swap: Used* (HOST-RESOURCES-MIB `hrStorage` "Swap space", index 10 on both NAS) and *Swap utilization* (rounded to 0.1 %), trigger *High swap utilization (>{$SWAP.UTIL.MAX}% for 15m)* (Warning, default 50 %). Tested with the threshold lowered to 5 % on TVS-473e: problem raised, resolved after the macro was removed.
* **NFS service:** item *Service status: NFS (file sharing)* (TCP port 2049, every minute) and trigger *NFS service is down* (High, 3 minutes), switched off per host with `{$QNAP.NFS.CONTROL}` = 0. Tested on TS-251 without NFS: problem raised, resolved after setting the macro to 0.
* **CPU model:** item *CPU model* (HOST-RESOURCES-MIB `hrDeviceDescr`, index 196608, once a day), shortened by JavaScript (vendor prefix, (R)/(TM), *Embedded*/*CPU*/*Processor* and the integrated graphics name removed) and linked to the inventory field *Hardware*: `AMD R-Series RX-421BD` (TVS-473e), `Intel Celeron J1800 @ 2.41GHz` (TS-251).
* **Dashboard:** *System Overview* gets *CPU model* in the top row (model, CPU, uptime, firmware, ping, SNMP), *Firmware upgrade*, a *Swap* gauge (yellow from 50 %, red from 80 %) and *QTS applications* (installed versions); *Storage: Logical* gets the *Pool status* honeycomb (green Ready, yellow Warning, red Not ready/Error).
* **Checked and left out:** QTS system partitions (`/mnt/ext` at ~92 % is normal for QTS and QTS warns by itself); drive status and error counters from `hrDeviceTable` (not reported for drives); USB drive status from QTS-MIB (a working USB stick shows *Abnormal*).

## ✅ What's New in Version 4.5.0 (vs 4.4.0)

No item key, tag or trigger expression of 4.4.0 changed; import over 4.4.0 adds elements and changes one trigger (*Firmware version has changed*). Tested on TVS-473e and TS-251 (QTS 5.2).
* **Storage pool status:** new item prototype *Pool {#POOLID}: Status* (QTS-MIB poolStatus `1.3.6.1.4.1.55062.1.10.7.1.5`, value map *QNAP Pool Status*: 0 Ready, -1 Warning, -2 Not ready, -3 Error) with three triggers: *Status is Warning* (Warning), *Status is critical (Not ready/Error)* (High, also for unknown codes above 0) and *Status is not responding (No data)* (Average). Tested by replacing the value in preprocessing: Warning → High → Ready on both pools of TVS-473e, High on TS-251.
* **QTS applications:** new item *QTS applications: Raw data* (one SNMP walk of the QTS-MIB applicationsTable every hour) and discovery rule *QTS Application Discovery*: *App {#APPNAME}: Version* for every installed application (21 on TVS-473e, 19 on TS-251) and Information *App {#APPNAME}: Version changed* (one problem per change, manual close). Filter by name with `{$QNAP.APP.NAME.MATCHES}` and `{$QNAP.APP.NAME.NOT_MATCHES}`. Tested on a real update: ClamAV `0.103.11.50` → `0.103.11.81` on TVS-473e.
* **New QTS firmware:** item *Firmware: Upgrade available* (QTS-MIB firmwareUpgradeAvailable `1.3.6.1.4.1.55062.1.12.7.0`, every hour, 0 = No, 1 = Yes) and Information trigger *QTS firmware upgrade available*. Tested on TS-251: problem raised, resolved at the first reading after the firmware update to 5.2.11.3683.
* **Fix – *Firmware version has changed*:** it showed the same version twice (`Previous version: 5.2.11.3683, New version: 5.2.11.3683` on TS-251) and closed by itself at the next stored value. Now *Operational data* `Now: {ITEM.LASTVALUE1}` and *OK event generation* = *None*: one problem per change, closed manually; the previous version is in the history of *Firmware version*.
* **Checked and left out:** "update available" for applications – the *latest version* column of applicationsTable never showed a version newer than the installed one (for QVRProServer and QsyncServer it even shows an older one); the number of the new firmware – QTS-MIB has only the 0/1 flag.

## ✅ What's New in Version 4.4.0 (vs 4.3.0)

No item key or tag of 4.3.0 changed; import over 4.3.0 adds elements, changes two discovery rule settings and the fan discovery (fan item keys stay, history is kept) and renames five temperature triggers (expressions unchanged). Verified on TVS-473e and TS-251 (QTS 5.2); the temperature triggers and the IOPS unit on TVS-473e; review of all 16 discovery rules.
* **Drive age (power-on time):** new rule *SMART Power-On Hours Discovery* with *{dev}: Power-on time* for every drive (HDD *Power-On_Hours*, NVMe *Power On Hours*), shown as `7y 0m 21d`. Seagate packs this value (smartctl format `msec24hour32`); only the lower 32 bits, the hours, are used (TS-251 `/dev/sda`: raw 234415020113585 = 65201 h).
  * one trigger, *Drive power-on time is long* (**Information**) from `{$SMART.POWERON.INFO}` = 7 years. Age alone is not a reason to replace a drive – a failing drive shows up in the SMART error counters, which have their own problems. The problem stays open until the drive is replaced; acknowledge it after review (no manual close – it would come back with the next hourly value).
* **NVMe health:** new rule *SMART NVMe Health Discovery* (one *Available Spare* row per NVMe drive) with two items per drive:
  * *Available spare* (%) – *NVMe available spare is low* (Warning) below `{$SMART.NVME.SPARE.WARN}` = 50 %, long before the manufacturer threshold that raises the SMART critical warning (10 % on the test drives); a state – no manual close;
  * *Unsafe shutdowns* – *NVMe unsafe shutdown detected* (Warning) on every increase of the counter (power loss or switch-off without shutdown); one problem per increase, closed manually.
* **USB items of a removed drive are disabled:** *External Drive Discovery (USB/eSATA)* and *USB Drive Hardware Discovery* now have *Disable lost resources* = *Immediately* (was *Never*), so items of a removed drive no longer sit on the *Not supported* list. Verified: after re-connecting the same stick Zabbix enabled the same items again (same item IDs, history kept). *Delete lost resources* stays 365 days.
* **Fans named by enclosure:** *Fan 1 (TVS-473)*, *Fan 2 (QM2-2P-244A)*, *Fan 1 (TS-251)* instead of *Fan 1*, *Fan 2*. New item *Fans: Raw data* reads the fan and enclosure tables (legacy NAS-MIB) in one `walk[]` every hour; JavaScript joins them by enclosure ID and *Fan Discovery (System and Expansion)* is now a dependent rule on it. Item keys did not change: the same item IDs kept their history (verified on both NAS). On TVS-473e Fan 1 is the system fan and Fan 2 the QM2 card fan (checked against QTS); *N* is the row number of the SNMP fan table, not a physical fan number.
  * *Speed is too low or stopped* fires when all readings of 15 minutes are below the threshold (was: one reading) and closes at the first reading above it; the threshold can be set per fan, e.g. `{$FAN.SPEED.MIN:"2"}`. Tested with a host macro: the problem came only for the fan with that context and closed by itself after the macro was removed.
  * *Status code* stores a value only when it changes, at least once an hour.
  * The CPU fan of the TVS-473 is not available over SNMP (see *Known issues*).
* **CPU cores:** *CPU Core N: Usage* every 5 minutes (was 1 minute) – fewer SNMP requests; the description explains that the cores are calculated differently from *CPU usage*.
* **Dashboard:** *Storage: SMART* gets a third table, *Drive age and NVMe health* (full width, below the other two): *Power-on time* (yellow from 5 years, orange from 7 years), *Available spare* and *Unsafe shutdowns*.
* **No changing values in trigger names – now for the whole template:** the five temperature triggers that still had the value in the name (*CPU temperature is high*, *System temperature is high*, *{#COMPNAME}: Temperature is high*, *{#DRIVESLOT}: Temperature is critical*, *{#DRIVESLOT}: Temperature is high*) lose `({ITEM.VALUE1})`; the current temperature is in *Operational data* (`Current: {ITEM.LASTVALUE1}`), as for the fan triggers. Expressions, severities and tags unchanged. Tested with host macros: *CPU temperature is high* (`Current: 60 °C`, resolved), *TVS-473: Temperature is high* (`Current: 43 °C`, no problem for the QM2 card, resolved), *HDD1: Temperature is critical* (`Current: 36 °C`), resolved after the macro was removed; *HDD1: Temperature is high* (`Current: 36 °C`), resolved after the macro was removed.
* **IOPS unit:** *{volume}: IOPS* has the unit `IOPS`, so *Latest data*, graphs and the legend show `27 IOPS` instead of `27` (checked: `Docker_Data (Pool 2): IOPS` = `1 IOPS`).
* **Checked and left unchanged:** *Ethernet Interface Discovery* keeps `^eth[0-3]$` – `eth4` is in SNMP but down with speed 0 and has no port in QTS (QTS shows four adapters, all connected); the NIC vendor and model are not available over SNMP (`ifDescr` = name, `ifAlias` empty); `walk[]` conversion of the SNMP rules was not done (the whole template is about 42 SNMP requests per minute on TVS-473e).

## ✅ What's New in Version 4.3.0 (vs 4.2.0)

No item key, trigger name or tag of 4.2.0 changed; import over 4.2.0 only adds elements. Verified on TVS-473e and TS-251 (QTS 5.2).
* **USB drive alarm:** *USB drives changed* (Warning) – one problem for every change of the connected USB drives: connected, removed, moved to another port or swapped. The event name shows the drives after the change, e.g. `USB drives changed on QNAP TVS-473e: now 1 drive: port 1: Kingston DataTraveler 2.0 (C8600088614DEF606A15A200)` or `… now 0 drives`. Each change is a separate problem, closed manually (like the QTS traps).
  * new items *USB drives: Raw data* (`walk[]` of the QTS drive tables every 2 minutes, only USB drives kept), *USB drives: Connected count* and *USB drives: List*;
  * the alarm comes within about 2–3 minutes; QTS Information traps are not used for this on purpose (QuLog has thousands of Information entries);
  * only mass storage devices are seen (stick, USB disk) – not a keyboard, USB network card or UPS.
* **Faster USB discovery:** *External Drive Discovery (USB/eSATA)* and *USB Drive Hardware Discovery* every 15 minutes (was 1 hour).
* **Two more SMART error counters (HDD):** *Reported_Uncorrect_Error* (SMART 187, short name `Reported unc.`) and *End-to-End_Error* (184, `End-to-End`) in *SMART Error Counters Discovery*, High when above zero. Checked before adding: all raw values on both NAS are small counters (0), not packed Seagate values.
* **Dashboard:** new page *Storage: SMART* right after *Storage: Physical*, with two tables (*Top items*, one row per item, sorted by name): *SMART error counters* (all error counters of all drives, red from 1) and *Reallocated sectors and NVMe wear* (yellow from 1 reallocated sector; NVMe yellow from 70 %, red from 80 %). They replace the three honeycombs *Reallocated sectors*, *SMART error counters* and *NVMe wear* on *Storage: Physical*, which were hard to read with 19 drive/counter pairs.

## ✅ What's New in Version 4.2.0 (vs 4.1.0)

No item key, trigger name or tag of 4.1.0 changed; import over 4.1.0 only adds elements. Verified on TVS-473e (QTS 5.2).
* **SMART attributes of every drive** from the QTS-MIB SMART table (`1.3.6.1.4.1.55062.1.10.3.1`). QTS shows the overall SMART status as *Good* until a drive is in a bad state; the raw attributes show trouble earlier. On the test NAS one 7-year-old HDD had 8 reallocated sectors while QTS showed *Good* and "bad sectors: 0".
  * one master item *SMART attributes: Raw data* (`walk[]`, every hour) and three dependent discovery rules; values are selected by device and attribute name, not by row index, because the index changes when a drive is added or removed;
  * *Reallocated sectors* (HDD) – Warning when the count grows (closed manually);
  * *Current_Pending_Sector*, *Uncorrectable_Sector_Count* (HDD), *Media and Data Integrity Errors*, *Critical Warning* (NVMe) – High when above zero;
  * *Percentage used* (NVMe wear) – Warning at `{$SMART.NVME.USED.WARN}` (80 %).
* **No data from the QTS-MIB volume table:** *{volume}: Status is not responding (No data)* (Average, 2 hours). Without it the free space and status triggers of a volume would go silent if only this part of the SNMP agent stopped answering.
* **No data from the SMART table:** *SMART attributes are not responding (No data)* (Average) – no value for 2 hours or an empty list (`[]`, e.g. after a QTS update removed the table). Without it all SMART attribute items and their triggers would go silent.
* **Drive temperature thresholds per slot:** the temperature triggers use `{$TEMP.DISK.WARN:"{#DRIVESLOT}"}` and `{$TEMP.DISK.CRIT:"{#DRIVESLOT}"}`, so NVMe drives (which run hotter) can get their own thresholds on the host, e.g. `{$TEMP.DISK.WARN:"HDD5"}` = 65.
* **Ping quality:** items *ICMP loss* and *ICMP response time*, triggers *High ICMP ping loss* and *High ICMP ping response time* (Warning, names and macros as in the Zabbix *ICMP Ping* template).
* **Time until full:** new calculated items *Pool {#POOLID}: Time until full* and *{volume}: Time until full* (`timeleft()` of free space over the last 7 days, shown as e.g. `18d 6h`; *Not decreasing* when free space is not going down). The *Will be full in less than N days* triggers now use them, show `Time until full: …, Free: …` in *Operational data* and can be closed manually; the alert logic and thresholds are unchanged.
* **Dashboard:** *Storage: Physical* gets three honeycombs – *Reallocated sectors* (yellow from 1), *SMART error counters* (red from 1) and *NVMe wear* (yellow from 70 %, red from 80 %); *Network & Services* gets the *ICMP response time* graph and the *ICMP loss* tile; *Storage: Logical* gets the *Time until full* honeycomb for all pools and volumes (red under 30 days, yellow 30–60 days, green above 60 days or *Not decreasing*).

## ✅ What's New in Version 4.1.0 (vs 4.0.0)

No item key, trigger name or tag of 4.0.0 changed; import over 4.0.0 only adds elements.
* **Volume I/O latency trigger:** *{volume}: High I/O latency (>{$VOL.LATENCY.WARN} ms for 15m)* (Warning) for every volume, when latency stays above the threshold for 15 minutes; closes when it stays below 80 % of the threshold for 15 minutes. New macro `{$VOL.LATENCY.WARN}` (50 ms) with context per volume. The default was chosen from 7 days of data on the test NAS: HDD volumes up to 41 ms sustained, single peaks up to about 65 ms during nightly backups, NVMe volumes below 5 ms – no alert in that week.
* **USB drive identification:** new rule *USB Drive Hardware Discovery* with *USB port N: Serial number* and *USB port N: Model* for USB drives (QTS-MIB drive table, enclosure ID in the new macro `{$QNAP.DRIVE.ENC.USB}`, `^33$`). No SMART alerting for USB drives: QTS reports a USB stick without SMART as `Abnormal`.
* **Operational data** (current value in *Problems*) added to *Interface is down*, *High bandwidth utilization*, *Fan: Speed is too low or stopped* and *USB drive: Low free space*.
* **Checked on TS-251:** with the full template linked, no item is *Not supported*. Elements the TS-251 does not have (QM2 card, USB drive) are not discovered there, so they were not checked on that model.

## ✅ What's New in Version 4.0.0 (vs 3.0.0)

Versions 3.1.0–3.4.0 were internal work versions and were not published; 4.0.0 contains all their changes. Item keys of existing items are unchanged, so history is kept, but trigger names and some tags changed – read *Upgrade notes* before importing.
* **Storage pools** (new rule *Storage Pool Discovery*, QTS-MIB pool table): total capacity, free space and utilization per pool with *Low* (Warning) and *Critically low* (High) free space triggers. Snapshots and thin volumes use pool free space, so a full pool stops snapshots and writes to thin volumes even when the volumes still show free space.
* **Fill-up forecast:** *Will be full in less than N days* for every storage pool and volume (`timeleft()` over the last 7 days), thresholds `{$POOL.FULL.DAYS.WARN}` / `{$VFS.FULL.DAYS.WARN}` (30 days) with context. Closes when the forecast is longer than twice the threshold; suppressed while *Critically low free space* is open.
* **Exact sizes:** volumes and external USB/eSATA drives in bytes from the QTS-MIB volume table (`1.3.6.1.4.1.55062.1.10.9.1`) instead of parsing rounded text such as `665.64 GB`.
* **Volume status:** new item *{volume}: Status* and trigger *Status is not Ready* (High) – e.g. a volume that went read-only.
* **Memory without cache:** new item *Memory: Available* (HOST-RESOURCES-MIB `hrStorage`); *Memory utilization* is based on the kernel estimate of available memory (as in the Zabbix Linux templates), new trigger *High memory utilization* above `{$MEMORY.UTIL.MAX}` (90 %) for 5 minutes.
* **Network interfaces under macro control:** *High error rate* only above `{$NET.IF.ERRORS.WARN}` errors/s for 5 minutes (was: any error; High → Warning, with hysteresis); *Interface is down* can be switched off per port with `{$NET.IF.CONTROL:"eth3"}` = 0.
* **USB drives no longer break drive discovery:** a connected USB drive appears in the QTS drive table and made *Physical Drive Discovery* fail; it is now filtered out (`{$QNAP.DRIVE.ENC.EXCLUDE}`). New item *Serial number* for every drive, to identify the drive before a replacement.
* **"Open QTS" link** in 24 triggers (menu of the problem) – `{$QNAP.WEB.SCHEME}://{HOST.CONN}:{$QNAP.WEB.PORT}/`.
* **Consistent names, tags and dependencies:** every trigger name ends with `on {HOST.NAME}`, sentence case, *No SNMP data collection* (as in the Zabbix templates), no changing values in trigger names (they are in operational data), *No data* triggers tagged `scope: availability`; SMB and QTS web checks depend only on *Host is unavailable*, fan speed depends on fan failure, hysteresis on drive temperatures and bandwidth.
* **Dashboard:** storage health row (SMART, RAID, pools) on *System Overview*, *QTS events (SNMP traps)* list, mirrored *Network Traffic* graph, *Temperatures* graph, *Free Space* and *Pool Free Space* honeycombs, *Interface Health* list; colours match the trigger thresholds, one palette on all pages.
* Smaller fixes: *RAID N: Free space* disabled by default (QTS reports 0), *Is global spare* polled hourly, QM2 cards get no temperature item, the single-item drive temperature pie graph is removed, English comments in all JavaScript.

## ✅ What's New in Version 3.0.0 (vs 2.0.1)

* **SNMP traps for QTS events**, split into Error (High), Warning and other (Information). The QTS message is shown in the problem name, and the QTS module (e.g. `Security Center`) goes into the `qts_module` tag.
* **No hard-coded thresholds:** new macros `{$NET.IF.UTIL.MAX}`, `{$FAN.SPEED.MIN}`, `{$EXT.FREE.MIN}`.
* **Fewer false and duplicate alerts:** RAID `Initializing` no longer raises a false Critical, *Interface is down* closes automatically, duplicate system temperature trigger disabled, permanently open *External Drive Connected* problem removed.
* **Consistent naming and documentation:** shortened volume names (`QTS (Pool 1)`), `component` + `scope` tags everywhere, EN/PL descriptions on every object.
* **Zabbix 8.0 export format.**

Full list: [CHANGELOG.md](CHANGELOG.md).

---

## ⬆️ Upgrade notes (5.4.0 → 5.5.0)

* **Import over 5.4.0** with *Create new* and *Update existing*; mark *Template dashboards* for the new widget. Nothing is removed, history is kept.
* **Volume status:** an open *Status is not Ready* problem of a volume in *Warning* closes at the next status reading and *Status is Warning* (Average) opens instead. The trigger keeps its UUID, so actions that match it by name must use the new name *Status is critical*.
* ***Memory used* items** appear at the next *Process Discovery* and get values at the next *Processes: Memory raw data* (up to 15 minutes; *Execute now* on that item).

## ⬆️ Upgrade notes (5.3.0 → 5.4.0)

* **Import over 5.3.0** with *Create new* and *Update existing*; mark *Template dashboards* to get the dashboard changes. Nothing is removed, history is kept.
* **Fill-up forecast:** nothing changes with the default `7d`. Host macros `{$VFS.FULL.DAYS.WARN:"…"}` / `{$POOL.FULL.DAYS.WARN:"…"}` stay as they are. An open *Will be full* problem keeps the name it got when it was raised.
* **NAS that serves NFS v4 only:** *NFS service is down* can now fire there (up to an hour after the import, when the new item has its first value). Set `{$QNAP.NFS.CONTROL}` = 0 on the host if that NAS should not be watched.
* **History:** the two items *Running VMs* and *Running containers* now store every 5-minute reading (288 values a day each).

## ⬆️ Upgrade notes (5.2.0 → 5.3.0)

* **Import over 5.2.0** with *Create new* and *Update existing*; mark *Template dashboards* to get the *Services* page. Nothing is removed, history is kept.
* **Process Discovery** creates its items at the next *Processes: Raw data* (up to 5 minutes; *Execute now* on that item). Set `{$QNAP.PROC.NAME.MATCHES}` on the host for the services you use; names are as in `hrSWRunName`, cut to 15 characters (check with `snmpwalk -v2c -c '<COMMUNITY>' <NAS-IP> 1.3.6.1.2.1.25.4.2.1.2`). A planned stop of an application raises *Process … is not running*; close it manually.
* **Telnet, FTP and SSH:** if a service is enabled in QTS, its problem appears within an hour after the import. Disable the service in QTS, or set `{$QNAP.TELNET.CONTROL}`, `{$QNAP.FTP.CONTROL}` or `{$QNAP.SSH.CONTROL}` = 0 on the host if you use it on purpose.

## ⬆️ Upgrade notes (5.1.0 → 5.2.0)

* **Import over 5.1.0** with *Create new* and *Update existing*; mark *Template dashboards* to get the *UPS* page. Nothing is removed, history is kept.
* ***SNMP requests with a wrong community*** may appear soon after the import if something already asks the NAS with a wrong community. Find the source; to accept a known number of requests per hour raise `{$QNAP.SNMP.BADCOMM.MAX}` on the host.
* **Planned VM or container stops** raise *Number of running … decreased*; close the problem manually.
* **The new walk** of the process table adds one SNMP walk every 5 minutes (about 1 s on TVS-473e).

## ⬆️ Upgrade notes (5.0.0 → 5.1.0)

* **Import over 5.0.0** with *Create new* and *Update existing*; nothing is removed, history is kept.
* **NAS without a UPS:** *UPS is not detected* (Average) appears about 2 minutes after the import. Set `{$QNAP.UPS.CONTROL}` = `0` on that host. The UPS data items then stay without values.
* **`{$QNAP.NFS.CONTROL}` = 0 set on a host for 5.0.0** can stay. If NFS v2/v3 is disabled in QTS on that NAS, the macro is no longer needed.
* **NAS that serves NFS v4 only:** *NFS service is down* does not fire there (see *Known issues*).
* ***Thin volume*** items appear at the next run of *Logical Volume Discovery* (up to 1 hour).

## ⬆️ Upgrade notes (4.5.0 → 5.0.0)

* **New template name – import over 4.5.0:** the UUIDs did not change, so Zabbix should match the existing *SNMP QNAP TVS-473e* by UUID and rename it, keeping hosts, items and history. Not tested. To be safe, rename the template by hand before the import: *Data collection → Templates → SNMP QNAP TVS-473e* → *Template name* and *Visible name* = `QNAP QTS by SNMP` → *Update*; then import with *Create new* and *Update existing*. Check afterwards that there is only one template *QNAP QTS by SNMP* and that the hosts are linked to it.
* **Your own references to the old name** (e.g. actions or maps filtering by template name, or the template name in documentation) must be changed by hand. Trigger expressions inside the template are updated by Zabbix.
* **Import over 4.5.0** with *Create new* and *Update existing*; nothing is removed, history is kept. Mark *Template dashboards* to get the new widgets.
* **NAS without NFS:** *NFS service is down* (High) appears 3 minutes after the import. Set `{$QNAP.NFS.CONTROL}` = `0` on that host; the item keeps showing *Down (0)*, only the alert is off.
* **Swap trigger:** `min(…,15m)` uses history, so after lowering `{$SWAP.UTIL.MAX}` the problem can appear at once.
* **Event names:** *Version changed* and *Firmware version has changed* problems opened before the import keep their old names; new ones show the previous and the new version. Application event names change at the next run of *QTS Application Discovery* (up to 1 hour).
* ***CPU model*** fills the host inventory field *Hardware* only if host inventory is set to *Automatic*.

## ⬆️ Upgrade notes (4.4.0 → 4.5.0)

* **Import over 4.4.0** with *Create new* and *Update existing*; nothing is removed, history is kept.
* **Applications appear at the first reading** of *QTS applications: Raw data* (up to 1 hour; *Execute now* applies it at once). The first value raises no *Version changed*.
* **After a QTS firmware update** expect one *Firmware version has changed* and *App …: Version changed* only for applications whose version changed; close them after checking. On TS-251 (update to 5.2.11.3683) QTS reinstalled 10 built-in applications; nine kept their version (no event), NotificationCenter went back to the version bundled with QTS (`1.10.0.3410` → `1.10.0.3331`, *Version changed*) and App Center updated it again later (→ `1.10.0.3410`, second *Version changed*). To skip applications, set `{$QNAP.APP.NAME.NOT_MATCHES}` on the host.
* ***Firmware version has changed*** problems opened before the import still close by themselves; new ones stay open until closed manually. If an action relies on its recovery, update the action.
* **NAS with a pending firmware update:** *QTS firmware upgrade available* (Information) appears at the first reading after the import.

## ⬆️ Upgrade notes (4.3.0 → 4.4.0)

* **Import over 4.3.0** with *Create new* and *Update existing*; nothing is removed, history is kept. Mark *Template dashboards* in *Update existing* to get the third table on *Storage: SMART*.
* **Information problems right after the import:** every drive with at least 7 years of power-on time raises *Drive power-on time is long* at the first value (on the test NAS: TVS-473e `sda`, `sdc`, `sdd` and TS-251 `sda`). They stay open until the drive is replaced – acknowledge them. To move the threshold, change `{$SMART.POWERON.INFO}` (seconds; 157680000 = 5 years, 220752000 = 7 years, 315360000 = 10 years) and the thresholds of the *Drive age and NVMe health* table.
* **Unsafe shutdowns** compares the two last values, so the counter that is already there (3 on the test NVMe drives) raises nothing; only a later increase does.
* **Fan names change at the next fan discovery** (up to 1 hour; *Execute now* on *Fans: Raw data* applies it at once). Fan items keep their IDs and history. Old events keep their old names. If you reference fan items by name (e.g. in your own widgets or actions), update the names.
* **USB items:** after the next run of the two USB rules (up to 15 minutes) the items of drives that are not connected are disabled. This is expected; they are enabled again when the drive comes back.
* **Template triggers** (*CPU temperature is high*, *System temperature is high*) get the new name at once; **discovered triggers** (component and drive temperature) at the next run of *System Component Discovery* and *Physical Drive Discovery* (up to 1 hour; *Execute now* on the host applies it at once). The IOPS unit follows the same way through *Disk Performance Discovery*.
* **Old events keep their old names** with the temperature in the name. If you match trigger names in actions or filters, update them.
* **Fan graphs:** after the fan graph prototype is renamed, the *Hardware Health* fan graph widget may show the old graphs next to the new ones (e.g. two *Fan 1* graphs) until the lost old graphs are deleted (default 7 days) – or delete them on the host (*Graphs*, filter `Fan`).

## ⬆️ Upgrade notes (4.2.0 → 4.3.0)

* **Import over 4.2.0** with *Create new* and *Update existing*; nothing is renamed or removed from items and triggers, history is kept. On the template dashboard, mark *Template dashboards* in *Update existing* to get the new *Storage: SMART* page; the three SMART honeycombs disappear from *Storage: Physical*.
* **No USB problem right after the import:** *USB drives changed* compares the two last values of *USB drives: List*, so it fires only at the first real change. If a USB drive is connected during the import, nothing happens until it is removed.
* **USB drives changed is Warning for every change** – connected and removed have the same severity. If your action sends all Warning problems, decide whether you want e-mails about USB sticks; filter on the trigger name or on the tag `scope: audit`.
* **New SMART 187/184 items** may raise *… is above zero* (High) right after the first poll if a drive already has such errors. Check *Storage: SMART* after the import.

## ⬆️ Upgrade notes (4.1.0 → 4.2.0)

* **Import over 4.1.0** with *Create new* and *Update existing*; nothing is renamed or removed, history is kept.
* **First SMART values may raise nothing or something at once:** *… is above zero* fires right after the first poll if a drive already has pending or uncorrectable sectors. *Reallocated sector count has increased* needs two values, so an existing count (e.g. 8) does not fire – only a later increase does.
* **Find the slot of a /dev/sdX device** before you need it: compare *Power-On_Hours* or *Temperature* in *Latest data* with QTS *Storage & Snapshots → Disks → SMART information*, and write the mapping down (see *Known issues*).
* **NVMe temperature thresholds:** set `{$TEMP.DISK.WARN:"HDDn"}` and `{$TEMP.DISK.CRIT:"HDDn"}` on the host for slots with NVMe drives (e.g. 65/75 °C for WD Red SN700, rated up to 85 °C); without them the general 50/60 °C applies.
* **Ping triggers depend on *Host is unavailable*;** 100 % loss is reported only by *Host is unavailable*.
* **Fill-up forecast triggers:** after the import the open *Will be full…* problems are re-evaluated from the new *Time until full* items; *Operational data* shows the forecast and free space, and the problem can be closed manually after a clean-up (it reopens if free space keeps going down).

## ⬆️ Upgrade notes (4.0.0 → 4.1.0)

* **Import over 4.0.0** with *Create new* and *Update existing*; nothing is renamed or removed, history is kept.
* **New Warning trigger** *High I/O latency* – if your action sends all Warning problems, check the threshold on a busy NAS first (e.g. set `{$VOL.LATENCY.WARN:"[Volume X, Pool N]"}` higher for a volume used by backups).
* **New rule** *USB Drive Hardware Discovery* creates items only while a USB drive is connected; items of a removed drive stay for 365 days.

## ⬆️ Upgrade notes (3.0.0 → 4.0.0)

* **Import over 3.0.0** keeps history: no key of an existing item has changed. New items: pools, *Memory: Available*, volume *Status*, drive *Serial number*.
* **Renamed triggers** – check actions and filters that use trigger names. Problems that are already open keep their old names.

  | 3.0.0 | 4.0.0 |
  |---|---|
  | *Drive Health is NOT Good* | *SMART status is not Good* |
  | *High Error Rate (Cable/Switch failure?)* | *High error rate (>… errors/s for 5m)* |
  | *SNMP Agent is unreachable* | *No SNMP data collection* |
  | *Fan N: System reports failure (Error Code: …)* | *Fan N: System reports failure* (code in operational data) |
  | *USB Drive Error: …* | *USB drive {label} (port N): Status is not Ready* |
  | *USB Drive Low Space: …* | *USB drive {label} (port N): Low free space (<…%)* |
  | *SMB Service is Down*, other names | sentence case, e.g. *SMB service is down*; all names end with `on {HOST.NAME}` |

* **Renamed external drive items:** `USB drive {label} (port N): Free space / Total size / Status` (keys unchanged).
* **`scope` tag:** *No data* triggers of components, SMART, fans and RAID changed from `health` to `availability` – check action conditions on `scope = health`.
* ***High error rate*** is Warning (was High) and fires only above `{$NET.IF.ERRORS.WARN}` errors/s.
* **Values jump slightly** after the first poll from the QTS-MIB table: volumes and external drives in exact bytes instead of a rounded `xx.xx GB` (up to 0.08 % on the test NAS).
* **Memory utilization rises slightly:** calculated from *Memory: Available* instead of *Memory: Free*; on the test NAS about +3 percentage points (55.9 % → 58.8 %).
* **Fill-up forecasts need history:** *Will be full…* uses the last 7 days; right after the upgrade it may be based on fewer values.
* **Drive slot labels:** `HDD1`, `HDD2`… come from the legacy NAS-MIB slot table. On the test NAS `HDD1`–`HDD4` = 3.5" bays 1–4 and `HDD5`–`HDD6` = M.2 slots of the QM2 card (verified). After the upgrade compare *Serial number* with QTS (*Storage & Snapshots → Disks/VJBOD*).
* **New elements verified on TVS-473e** (QTS 5.2) **and checked on TS-251** (`snmpget` of the first volume and pool): QTS-MIB volume status and sizes, `hrStorage` *Available memory* (index 11). USB drives on QTS-MIB were verified on TVS-473e only. On other models check them with `snmpget` before relying on them.
* **HTTPS to QTS:** set `{$QNAP.WEB.SCHEME}` = `https` and `{$QNAP.WEB.PORT}` (e.g. `443`) on the host, otherwise *Open QTS* opens `http://…:8080/`.

## ⬆️ Upgrade notes (2.x → 3.0.0)

* **Zabbix 8.0 is required.** The file cannot be imported into Zabbix 7.4. If you are still on 7.4, stay on 2.0.1.
* **History is kept.** Item keys are unchanged, so importing 3.0.0 over 2.0.1 updates the existing items. Discovered items get new (shortened) names after the next discovery run.
* **Context macros for volumes** still use the full QTS volume name, e.g. `{$VFS.FREE.MIN.WARN:"[Volume QTS, Pool 1]"}` – host overrides from 2.x keep working.
* **Traps are optional.** Without the trap receiver (see below) the three trap items simply stay empty; everything else works as before.
* **Thresholds you changed in the template** (`80` %, `200` RPM, `10` %) are now macros – set them on the host instead of editing triggers.

---

## 📡 SNMP traps (QTS events)

QTS sends an SNMP trap (QTS-MIB, enterprise `1.3.6.1.4.1.55062`) for each event it logs. The template splits them by trap type:

| Item | Key | Trigger | Severity |
|---|---|---|---|
| `System: Last SNMP trap (Error)` | `snmptrap["55062\.1\.12\.2\.0\.4\b"]` | QNAP error | High |
| `System: Last SNMP trap (Warning)` | `snmptrap["55062\.1\.12\.2\.0\.2\b"]` | QNAP warning | Warning |
| `System: Last SNMP trap (other)` | `snmptrap.fallback` | QNAP SNMP trap (other) | Information |

Each trap opens its own problem (*Multiple* mode) and the problem is **closed manually** – there is no recovery event for a QTS log entry.

### Requirements on the Zabbix server or proxy that monitors the NAS (tested on Debian 12 and 13)

1. **snmptrapd** (Debian: `snmptrapd` package) with the Zabbix handler:
   ```
   snmpTrapdAddr udp:0.0.0.0:162
   authCommunity log,execute,net <your_community>
   traphandle default /bin/bash /usr/local/sbin/zabbix_trap_handler.sh
   ```
   The file holds the community, but `snmptrapd` reads it already as `Debian-snmp`: set `root:Debian-snmp` and `0640`. With `0600 root:root` it accepts no traps at all (see *Known issues*).
2. **Handler** `zabbix_trap_handler.sh` from the official [zabbix-docker](https://github.com/zabbix/zabbix-docker) repository (branch `8.0`, `templates/scripts/snmptraps/zabbix_trap_handler.sh`), with two local changes:
   * `ZABBIX_TRAPS_FILE` pointing to a file **outside `/var/log/zabbix`** (e.g. `/var/log/zabbix-snmptraps/snmptraps.log`) – see *Known issues*;
   * the agent-address match extended to the numeric form printed without MIBs:
     ```
     if [[ "$oid" =~ (^|::)snmpTrapAddress\.0$ ]] || [[ "$oid" =~ ^\.?1\.3\.6\.1\.6\.3\.18\.1\.3\.0$ ]] || [[ "$oid" =~ ^iso\.3\.6\.1\.6\.3\.18\.1\.3\.0$ ]]; then
     ```
3. **Trap file permissions:** on Debian `snmptrapd` runs as `Debian-snmp`. Directory `Debian-snmp:zabbix 0750`, file `Debian-snmp:zabbix 0640`; in logrotate use `su Debian-snmp zabbix` and `create 0640 Debian-snmp zabbix`.
4. **Zabbix server/proxy configuration:**
   ```
   SNMPTrapperFile=/var/log/zabbix-snmptraps/snmptraps.log
   StartSNMPTrapper=1
   ```
5. **Start at boot:** on Debian `snmptrapd.service` is `static` and is started by `snmptrapd.socket` only when the first trap arrives. To have the process running right after boot: `sudo systemctl add-wants multi-user.target snmptrapd.service`.
6. **Firewall:** allow UDP 162 from the NAS address only.
7. **QTS:** *Control Panel → Network & File Services → SNMP* – *Trap Address 1* = the server/proxy address, trap levels *Warning* and *Error*. QTS sends traps with the same community that it uses for polling. Traps were tested on TVS-473e (QTS 5.2) and TS-251; both use the same QTS-MIB format.

**Test without the NAS** (on the server/proxy):
```
snmptrap -v1 -c '<your_community>' 127.0.0.1 1.3.6.1.4.1.55062.1.12.2 <NAS_IP> 6 2 '' 1.3.6.1.4.1.55062.1.12.1.102.0 s "[Test] Warning trap"
```
A *QNAP warning: [Test] Warning trap* problem with tag `qts_module: Test` should appear on the host.

---

## ⚙️ Macros

Volume, pool and interface macros support context, so you can set thresholds for a single volume, pool or port on the host (e.g. `{$VFS.FREE.MIN.WARN:"[Volume QTS, Pool 1]"}`, `{$POOL.FREE.MIN.WARN:"2"}` – the pool context is the pool number from QTS).

| Macro | Default | Description |
|---|---|---|
| `{$CPU.UTIL.CRIT}` | `90` | Critical CPU utilization (%), checked as the 10-minute average. |
| `{$EXT.FREE.MIN}` | `10` | Low free space threshold for external USB/eSATA drives (%). |
| `{$FAN.SPEED.MIN}` | `200` | Minimum fan speed (RPM); below it for 15 minutes the fan is treated as stopped. Context per fan, e.g. `{$FAN.SPEED.MIN:"2"}` for Fan 2. |
| `{$ICMP_LOSS_WARN}` | `20` | ICMP packet loss warning threshold (%), as a 5-minute minimum. |
| `{$ICMP_RESPONSE_TIME_WARN}` | `0.15` | ICMP response time warning threshold (s), as a 5-minute average. |
| `{$MEMORY.UTIL.MAX}` | `90` | Memory utilization threshold (%) without cache and buffers, as a 5-minute minimum. |
| `{$NET.IF.CONTROL}` | `1` | Alert when an interface goes down: 1 = yes, 0 = no. Context per interface, e.g. `{$NET.IF.CONTROL:"eth3"}` = 0 for a port that is intentionally not connected. |
| `{$NET.IF.ERRORS.WARN}` | `2` | Packet error rate per interface (errors/s), inbound or outbound, as a 5-minute minimum. Context per interface. |
| `{$NET.IF.IFNAME.MATCHES}` | `^eth[0-3]$` | Regular expression for physical network interfaces to discover. |
| `{$NET.IF.IFNAME.NOT_MATCHES}` | `(veth\|vnet\|docker\|lo\|lxc\|qvs\|dummy\|tun)` | Regular expression excluding virtual interfaces from discovery. |
| `{$NET.IF.UTIL.MAX}` | `80` | Interface utilization threshold (%), inbound or outbound, as a 10-minute minimum. |
| `{$POOL.FREE.MIN.CRIT}` | `10` | Critically low free space in a storage pool (%). |
| `{$POOL.FREE.MIN.WARN}` | `20` | Low free space in a storage pool (%). |
| `{$POOL.FULL.DAYS.WARN}` | `30` | Warn when a pool is forecast to be full within this many days (trend of the period `{$POOL.FULL.TREND}`). Context per pool. |
| `{$POOL.FULL.TREND}` | `7d` | Period of the free space trend used to forecast when a pool is full (`timeleft`), max. `31d` (history of *Free space*). Context per pool. |
| `{$QNAP.APP.NAME.MATCHES}` | `.*` | Regular expression: QTS applications to discover by name (*QTS Application Discovery*). |
| `{$QNAP.APP.NAME.NOT_MATCHES}` | `CHANGE_IF_NEEDED` | Regular expression: QTS applications to skip by name, e.g. `^(ClamAV\|MalwareRemover)$`. |
| `{$QNAP.DRIVE.ENC.EXCLUDE}` | `^33$` | Regular expression of QNAP enclosure IDs skipped by *Physical Drive Discovery* (33 = USB on QTS 5.2). |
| `{$QNAP.DRIVE.ENC.USB}` | `^33$` | Regular expression of QNAP enclosure IDs treated as USB by *USB Drive Hardware Discovery* (33 = USB on QTS 5.2). |
| `{$QNAP.FTP.CONTROL}` | `1` | Alert when FTP without encryption or anonymous FTP is enabled in QTS (only while FTP is enabled): 1 = yes, 0 = no. Set 0 on the host if it is used on purpose. |
| `{$QNAP.NFS.CONTROL}` | `1` | Alert when the NFS service (TCP port 2049) is down while QTS reports NFS v2/v3 or NFS v4 as enabled: 1 = yes, 0 = no. A NAS with both disabled needs no change. |
| `{$QNAP.PROC.NAME.MATCHES}` | `^(RTRR\|dataBackupd\|qsyncsrvd\|mysqld\|smbd\|upsd\|Plex Media Serv)$` | Regular expression: names of QTS processes to monitor (*Process Discovery*), as in `hrSWRunName`, max. 15 characters. |
| `{$QNAP.PROC.NAME.NOT_MATCHES}` | `CHANGE_IF_NEEDED` | Regular expression: names of QTS processes to skip. |
| `{$QNAP.SNMP.BADCOMM.MAX}` | `0` | Number of SNMP requests with a wrong community within 1 hour (*SNMP: Requests with wrong community per hour*) above which *SNMP requests with a wrong community* is raised. |
| `{$QNAP.SSH.CONTROL}` | `1` | Alert when SSH is enabled in QTS: 1 = yes, 0 = no. Set 0 on the host if SSH is used on purpose. |
| `{$QNAP.TELNET.CONTROL}` | `1` | Alert when Telnet is enabled in QTS: 1 = yes, 0 = no. |
| `{$QNAP.UPS.CONTROL}` | `1` | Alert when the NAS does not detect its UPS: 1 = yes, 0 = no. Set 0 on hosts without a UPS. |
| `{$QNAP.UPS.LOAD.MAX}` | `80` | UPS load (%) that must be exceeded for 15 minutes to raise *High UPS load*; a high load shortens the runtime on battery. |
| `{$QNAP.WEB.PORT}` | `8080` | TCP port of the QTS web interface, used by the service check and the *Open QTS* link. |
| `{$QNAP.WEB.SCHEME}` | `http` | Scheme of the QTS web interface (`http` or `https`), used by the *Open QTS* link. |
| `{$SMART.NVME.SPARE.WARN}` | `50` | NVMe available spare (%) below which *NVMe available spare is low* (Warning) is raised. |
| `{$SMART.NVME.USED.WARN}` | `80` | NVMe wear warning threshold (%, SMART *Percentage Used*). |
| `{$SMART.POWERON.INFO}` | `220752000` | Drive power-on time (seconds) from which *Drive power-on time is long* (Information) is raised; 220752000 s = 7 years. |
| `{$SWAP.UTIL.MAX}` | `50` | Swap utilization threshold (%), as a 15-minute minimum. |
| `{$TEMP.CPU.CRIT}` | `85` | Critical CPU temperature (°C). |
| `{$TEMP.DISK.CRIT}` | `60` | Critical drive temperature (°C). Context per slot, e.g. `{$TEMP.DISK.CRIT:"HDD5"}`. |
| `{$TEMP.DISK.WARN}` | `50` | Warning drive temperature (°C). Context per slot, e.g. `{$TEMP.DISK.WARN:"HDD5"}`. |
| `{$TEMP.SYSTEM.CRIT}` | `65` | Critical system (motherboard) temperature (°C). |
| `{$VFS.FREE.MIN.CRIT}` | `10` | Critically low free space on a volume (%). |
| `{$VFS.FREE.MIN.WARN}` | `20` | Low free space on a volume (%). |
| `{$VFS.FULL.DAYS.WARN}` | `30` | Warn when a volume is forecast to be full within this many days (trend of the period `{$VFS.FULL.TREND}`). Context per volume. |
| `{$VFS.FULL.TREND}` | `7d` | Period of the free space trend used to forecast when a volume is full (`timeleft`), max. `31d` (history of *Free space*). Context per volume. |
| `{$VOL.LATENCY.WARN}` | `50` | Volume I/O latency threshold (ms) that must be exceeded for 15 minutes. Context per volume, e.g. `{$VOL.LATENCY.WARN:"[Volume Docker_Data, Pool 2]"}`. |

**SNMP community:** keep it out of the template. Set the host SNMP interface community to `{$SNMP_COMMUNITY}` and define that macro on the host as *Secret text*. Do not use `public`.

---

## 🔍 Low-Level Discovery (LLD) Rules

* **Ethernet Interface Discovery**: In/Out traffic, speed (`ifHighSpeed`), errors, discards and operational state (virtual interfaces filtered out); error threshold and *Interface is down* controlled per port by macros.
* **System Component Discovery**: Temperatures of the main unit and expansion units. *An LLD override creates no temperature item or triggers for QM2 PCIe cards (they report `-100`).*
* **CPU Core Discovery**: Utilization per CPU core, every 5 minutes. QTS calculates it differently from *CPU usage* (see *Known issues*); use it to spot one constantly busy core.
* **Disk Performance Discovery**: IOPS (unit `IOPS`) and latency per logical volume; *High I/O latency* trigger (`{$VOL.LATENCY.WARN}`, 15 minutes).
* **Physical Drive Discovery**: Temperatures, capacity, SMART codes and status, serial number for internal drives (HDD/SSD, NVMe on QM2 cards); USB drives are skipped (`{$QNAP.DRIVE.ENC.EXCLUDE}`), so they have no serial number item; temperature triggers with 5 °C hysteresis.
* **External Drive Discovery (USB/eSATA)**: Status, total size and free space in exact bytes (QTS-MIB volume table, same index as the legacy table – verified with a USB drive); names show the volume label and the USB port, e.g. `USB drive BACKUP (port 4): Free space`. Every 15 minutes; items of a removed drive are disabled at once and enabled again when it comes back.
* **USB Drive Hardware Discovery**: serial number and model of USB drives (QTS-MIB drive table), named by USB port, e.g. `USB port 4: Serial number`; no triggers (the USB alarm is *USB drives changed*). Every 15 minutes; items of a removed drive are disabled at once and enabled again when it comes back.
* **SMART Reallocated Sectors / Error Counters / NVMe Wear Discovery** (dependent on *SMART attributes: Raw data*): reallocated sectors, pending and uncorrectable sectors, reported uncorrectable (187) and end-to-end (184) errors, NVMe media errors, critical warning and wear per drive, named by Linux device (`/dev/sda: Reallocated sectors`). Error counters carry a short attribute name: `/dev/sda Pending: Current_Pending_Sector`, `/dev/nvme0n1 Critical warn: Critial Warning`.
* **SMART Power-On Hours Discovery** (dependent): power-on time per drive in seconds (`/dev/sda: Power-on time`, shown as `7y 0m 21d`); Seagate packed values are unpacked.
* **SMART NVMe Health Discovery** (dependent): *Available spare* (%) and *Unsafe shutdowns* per NVMe drive.
* **Fan Discovery** (dependent on *Fans: Raw data*): RPM and fan controller status of the NAS, QM2 cards and expansion units, named by enclosure model, e.g. `Fan 2 (QM2-2P-244A): Speed`.
* **Storage Pool Discovery**: Total capacity, free space, utilization and status (*Ready*, *Warning*, *Not ready*, *Error*) per storage pool (QTS-MIB), status and low free space triggers, fill-up forecast and *Time until full*.
* **RAID Group Discovery**: Array status (QTS states mapped to numeric codes), capacity and rebuild progress. *Free space* is disabled by default (QTS reports 0).
* **Logical Volume Discovery**: Free space, total size (exact bytes from the QTS-MIB volume table `1.3.6.1.4.1.55062.1.10.9.1`; names from the legacy table, same index – verified on 17 volumes) and utilization, volume status (*Status is critical*, High; *Status is Warning*, Average), low free space triggers and fill-up forecast; *Thin volume* (QTS-MIB column 7: *Yes (thin)* / *No (thick or static)*, since 5.1.0).
* **QTS Application Discovery** (dependent on *QTS applications: Raw data*, every hour): installed version per QTS application, e.g. `App QVPN: Version`, and *Version changed* (Information, manual close). Filter by name with `{$QNAP.APP.NAME.MATCHES}` / `{$QNAP.APP.NAME.NOT_MATCHES}`. Items of an uninstalled application are disabled at once and deleted after 30 days.
* **Process Discovery** (dependent on *Processes: Raw data*, every 5 minutes): number of running processes per QTS process whose name matches `{$QNAP.PROC.NAME.MATCHES}`, e.g. `smbd: Running instances`, and *Process … is not running* (Average, manual close); since 5.5.0 also *{process}: Memory used* (total memory of its processes, from *Processes: Memory raw data*, every 15 minutes). Only running processes are discovered; a stopped process is not disabled, so its item gets 0; items are deleted 7 days after the process stopped.

---

## 🚨 Triggers

All trigger names end with `on {HOST.NAME}` (omitted below). `{volume}` stands for the shortened volume name, e.g. `QTS (Pool 1)`. *Open QTS* = link to the QTS web interface in the problem menu. *No data* triggers depend on *Host is unavailable* and *No SNMP data collection*; *Low free space* and *Will be full* depend on *Critically low free space* of the same pool or volume; drive *Temperature is high* depends on *Temperature is critical*. No trigger name contains a changing value; values are in *Operational data*.

| Source | Trigger | Severity | `scope` | Open QTS | Note |
|---|---|---|---|---|---|
| Template | `Host is unavailable` | Disaster | availability |  |  |
| Template | `High ICMP ping loss` | Warning | performance |  |  |
| Template | `High ICMP ping response time` | Warning | performance |  |  |
| Template | `SMB service is down` | High | availability |  |  |
| Template | `NFS service is down` | High | availability |  | only when QTS reports NFS v2/v3 or NFS v4 enabled; off with `{$QNAP.NFS.CONTROL}` = 0 |
| Template | `UPS is not detected` | Average | availability |  | off with `{$QNAP.UPS.CONTROL}` = 0; depends on *No SNMP data collection* |
| Template | `UPS battery charge is below the warning level` | High | capacity |  | depends on *UPS is not detected*; not tested on battery |
| Template | `High UPS load (>{$QNAP.UPS.LOAD.MAX}% for 15m)` | Warning | performance |  | depends on *UPS is not detected* |
| Template | `SNMP requests with a wrong community` | Warning | security |  | *Requests with wrong community per hour* > `{$QNAP.SNMP.BADCOMM.MAX}` |
| Template | `Telnet is enabled` | High | security |  | off with `{$QNAP.TELNET.CONTROL}` = 0 |
| Template | `FTP without encryption is enabled` | Warning | security |  | only while FTP is enabled; off with `{$QNAP.FTP.CONTROL}` = 0 |
| Template | `Anonymous FTP access is enabled` | High | security |  | only while FTP is enabled; off with `{$QNAP.FTP.CONTROL}` = 0 |
| Template | `SSH is enabled` | Warning | security |  | off with `{$QNAP.SSH.CONTROL}` = 0 |
| Template | `Number of running VMs decreased` | Warning | availability |  | one problem per change, manual close; previous → current number in the event name |
| Template | `Number of running containers decreased` | Warning | availability |  | one problem per change, manual close; previous → current number in the event name |
| Template | `QTS web interface is down` | Average | availability |  |  |
| Template | `CPU usage data is not responding (No data)` | Average | availability |  |  |
| Template | `High CPU utilization for 10 minutes` | Warning | performance |  |  |
| Template | `QNAP SNMP trap (other)` | Information | health | ✓ |  |
| Template | `QNAP warning` | Warning | health | ✓ |  |
| Template | `QNAP error` | High | health | ✓ |  |
| Template | `CPU temperature is high` | Warning | health | ✓ |  |
| Template | `CPU temperature sensor is not responding (No data)` | Average | availability |  |  |
| Template | `Firmware version has changed` | Information | audit | ✓ | one problem per change, manual close; previous → new version in the event name |
| Template | `QTS firmware upgrade available` | Information | audit | ✓ | closes after the update |
| Template | `System temperature is high` | Warning | health |  | disabled |
| Template | `System temperature sensor is not responding (No data)` | Average | availability |  |  |
| Template | `System has been restarted` | Warning | availability | ✓ |  |
| Template | `Memory metrics are not responding (No data)` | Average | availability |  |  |
| Template | `High memory utilization (>{$MEMORY.UTIL.MAX}% for 5m)` | Average | performance | ✓ |  |
| Template | `High swap utilization (>{$SWAP.UTIL.MAX}% for 15m)` | Warning | performance | ✓ |  |
| Template | `No SNMP data collection` | Average | availability |  |  |
| Template | `SMART attributes are not responding (No data)` | Average | availability |  |  |
| Template | `USB drives changed` | Warning | audit | ✓ | one problem per change, manual close |
| Ethernet Interface | `{#IFNAME}: Interface speed changed` | Information | performance |  |  |
| Ethernet Interface | `{#IFNAME}: Interface is down` | High | availability |  |  |
| Ethernet Interface | `{#IFNAME}: High bandwidth utilization (>{$NET.IF.UTIL.MAX}%)` | Warning | performance |  |  |
| Ethernet Interface | `{#IFNAME}: High error rate (>{$NET.IF.ERRORS.WARN:"{#IFNAME}"} errors/s for 5m)` | Warning | health |  |  |
| System Component | `{#COMPNAME}: Temperature is high` | Warning | health | ✓ |  |
| System Component | `{#COMPNAME}: Temperature sensor is not responding (No data)` | Average | availability |  |  |
| Physical Drive | `{#DRIVESLOT}: SMART status is not Good` | High | health | ✓ |  |
| Physical Drive | `{#DRIVESLOT}: SMART status is not responding (No data)` | Average | availability |  |  |
| Physical Drive | `{#DRIVESLOT}: Temperature is critical` | High | health | ✓ |  |
| Physical Drive | `{#DRIVESLOT}: Temperature is high` | Warning | health | ✓ |  |
| Physical Drive | `{#DRIVESLOT}: Temperature sensor is not responding (No data)` | Average | availability |  |  |
| SMART | `{#SMARTDEV}: Reallocated sector count has increased` | Warning | health | ✓ | manual close |
| SMART | `{#SMARTDEV}: {#SMARTATTR} is above zero` | High | health | ✓ |  |
| SMART | `{#SMARTDEV}: NVMe wear is high (>={$SMART.NVME.USED.WARN}%)` | Warning | health | ✓ |  |
| SMART | `{#SMARTDEV}: Drive power-on time is long` | Information | health | ✓ | stays open until the drive is replaced; acknowledge |
| SMART | `{#SMARTDEV}: NVMe available spare is low` | Warning | health | ✓ |  |
| SMART | `{#SMARTDEV}: NVMe unsafe shutdown detected` | Warning | health | ✓ | one problem per increase, manual close |
| External Drive | `USB drive {#EXTLABEL} (port N): Connected` | Information | availability |  | not discovered |
| External Drive | `USB drive {#EXTLABEL} (port N): Status is not Ready` | High | health | ✓ |  |
| External Drive | `USB drive {#EXTLABEL} (port N): Low free space (<{$EXT.FREE.MIN}%)` | Average | capacity | ✓ |  |
| Fan | `Fan {#FANID} ({#FANENC}): Speed is too low or stopped` | High | health | ✓ | below the threshold for 15 minutes |
| Fan | `Fan {#FANID} ({#FANENC}): Speed sensor is not responding (No data)` | Average | availability |  |  |
| Fan | `Fan {#FANID} ({#FANENC}): System reports failure` | High | health | ✓ |  |
| Storage Pool | `Pool {#POOLID}: Will be full in less than {$POOL.FULL.DAYS.WARN:"{#POOLID}"} days` | Warning | capacity | ✓ | manual close |
| Storage Pool | `Pool {#POOLID}: Critically low free space` | High | capacity | ✓ |  |
| Storage Pool | `Pool {#POOLID}: Low free space` | Warning | capacity | ✓ |  |
| Storage Pool | `Pool {#POOLID}: Status is Warning` | Warning | health | ✓ |  |
| Storage Pool | `Pool {#POOLID}: Status is critical (Not ready/Error)` | High | health | ✓ | also unknown codes above 0 |
| Storage Pool | `Pool {#POOLID}: Status is not responding (No data)` | Average | availability |  |  |
| RAID Group | `RAID {#RAIDID}: Maintenance or synchronization in progress` | Warning | health | ✓ |  |
| RAID Group | `RAID {#RAIDID}: Status is critical (Degraded/Failed)` | High | health | ✓ |  |
| RAID Group | `RAID {#RAIDID}: Status is not responding (No data)` | Average | availability |  |  |
| Logical Volume | `{volume}: Will be full in less than {$VFS.FULL.DAYS.WARN:"{#VOLUMENAME}"} days` | Warning | capacity | ✓ | manual close |
| Logical Volume | `{volume}: Status is critical` | High | health | ✓ |  |
| Logical Volume | `{volume}: Status is Warning` | Average | health | ✓ |  |
| Logical Volume | `{volume}: Status is not responding (No data)` | Average | availability |  |  |
| Logical Volume | `{volume}: Critically low free space` | High | capacity | ✓ |  |
| Logical Volume | `{volume}: Low free space` | Warning | capacity | ✓ |  |
| QTS Application | `App {#APPNAME}: Version changed` | Information | audit | ✓ | one problem per change, manual close; previous → new version in the event name |
| Process | `Process {#PROCNAME} is not running` | Average | availability |  | manual close; depends on *No SNMP data collection* |
| Disk Performance | `{volume}: High I/O latency (>{$VOL.LATENCY.WARN:"{#VOLNAME}"} ms for 15m)` | Warning | performance | ✓ |  |

---

## 📊 Dashboard

Built-in multi-page dashboard (slideshow can be started manually):
* **System Overview:** model, uptime, firmware, Ping/SNMP availability; gauges for CPU, CPU and system temperature, memory; storage health row (drive SMART, RAID groups, pool utilization); *Active Alerts* and *QTS events (SNMP traps)* with the `qts_module` tag; *CPU model* in the top row; *Firmware upgrade*, *Swap* gauge and *QTS applications* (installed versions).
* **Storage: Physical:** SMART status honeycomb (all drives, including M.2 on QM2 cards), drive temperature graph with trigger lines, hottest drives.
* **Storage: SMART:** three tables, one row per `/dev` device and attribute: *SMART error counters* (red from 1), *Reallocated sectors and NVMe wear* (yellow from 1 reallocated sector; NVMe yellow from 70 %, red from 80 %) and *Drive age and NVMe health* (power-on time yellow from 5 years, orange from 7 years; available spare; unsafe shutdowns).
* **Storage: Logical:** RAID group status and space utilization of volumes and pools, free space per pool and per volume, IOPS and latency graphs, time until full per pool and per volume; *Pool status* honeycomb.
* **Network & Services:** interface status, mirrored traffic graph (in above, out below zero), *Interface Health* (speed and errors per port; yellow on any error, red from 2 errors/s), SMB, QTS web and NFS availability, ping response time graph and packet loss.
* **Hardware Health:** CPU and system temperature over time, per-core utilization, fan status and speed.
* **UPS:** model, connection, status, manufacture date, battery type and warning level; gauges for battery charge and load; graph of battery charge and load with UPS problems marked; UPS problems (tag `component: power`).
* **Services:** running VMs and containers, wrong community requests in the last hour; Telnet, SSH, FTP, FTP without TLS, NFS v2/v3 and NFS v4 tiles; *Processes* honeycomb (red at 0); graphs of VMs and containers and of wrong community requests; *Service problems* (tag `scope: security` or `component: application`); *Memory of applications* (memory of the discovered processes).

---

## ⚙️ Installation & Best Practices

1. Download `QNAP QTS by SNMP.yaml`.
2. In Zabbix 8.0 go to **Data collection → Templates → Import**.
3. Link the template to the QNAP host; enable SNMPv2c in QTS and use your own community (host macro `{$SNMP_COMMUNITY}`, *Secret text*).
4. **CRITICAL:** in the host SNMP interface **uncheck `Use bulk requests`**. The QTS SNMP daemon drops bulk requests under heavy I/O, which causes false `[no data]` problems.
5. Set `Timeout` on the Zabbix server/proxy to at least `10s`.
6. Optional: configure the trap receiver (section *SNMP traps*).

---

## ⚠️ Known issues

| Symptom | Cause | Workaround |
|---|---|---|
| QTS reports an NVMe drive on a QM2 card as SAS | This is how QTS reports it over SNMP | Handled: *Drive type* replaces SAS with NVMe (verified on WD Red SN700 in QM2-2P-244A). Side effect: a real SAS drive would also be shown as NVMe |
| Traps never reach the file; `journalctl -u snmptrapd` shows *Permission denied* | On Debian `snmptrapd` runs as `Debian-snmp`, not as root | Owner `Debian-snmp:zabbix` on the trap file and its directory (see *Requirements*, point 3) |
| `snmptrapd` is `active`, but the journal says *no access control information configured … will NOT accept any incoming notifications* | `snmptrapd` cannot read `snmptrapd.conf` (e.g. `0600 root:root`), so it does not see `authCommunity` | `root:Debian-snmp`, `0640` on `snmptrapd.conf`, restart `snmptrapd` and check the journal |
| After a reboot of the server/proxy the `snmptrapd` process is not running | `snmptrapd.service` is `static`; `snmptrapd.socket` starts it only when the first trap arrives | `sudo systemctl add-wants multi-user.target snmptrapd.service` |
| Traps stop arriving after a Zabbix package upgrade | The Zabbix package post-install script runs `chown -R zabbix:zabbix /var/log/zabbix` on every install and upgrade, so `snmptrapd` (`Debian-snmp`) can no longer write the trap file there | Keep the trap file outside `/var/log/zabbix` (e.g. `/var/log/zabbix-snmptraps/`) |
| Trap shows up only as `ZBXTRAP 127.0.0.1` / unmatched | Handler does not recognise `iso.3.6.1.6.3.18.1.3.0` when no MIBs are loaded | Use the extended regular expression from the *SNMP traps* section |
| `\"` in problem names | QTS messages containing quotes are escaped by `snmptrapd` | Cosmetic |
| `snmpwalk`/`snmpget` returns *Timeout* | Wrong community or SNMP disabled in QTS | Compare the community in QTS with `{$SNMP_COMMUNITY}` on the host |
| *RAID N: Free space* shows 0 B | QTS reports free space of the RAID group, which is fully allocated to a pool | Disabled by default since 4.0.0; use *Pool N: Free space* |
| *Storage Pool Discovery* finds nothing or its items are *Not supported* | Not seen so far: the QTS-MIB pool table answers on TVS-473e (QTS 5.2) and TS-251. An older QTS version may not have it | Check with `snmpwalk -v2c -c '<COMMUNITY>' <NAS-IP> 1.3.6.1.4.1.55062.1.10.7.1.2` – it must list the pools. If not, disable the rule on that host |
| Pool free space differs from volume free space | A pool holds volumes, snapshots and reserved space – two different measurements | Expected |
| Dashboard colours do not follow a threshold changed on the host (e.g. `{$TEMP.CPU.CRIT}`) | Thresholds in dashboard widgets are fixed numbers, not macros | Edit the widget thresholds in the template dashboard as well |
| *Will be full in less than N days* does not fire right after linking, or fires after a one-off large copy | `timeleft()` extrapolates the free space trend of the period `{$VFS.FULL.TREND}` / `{$POOL.FULL.TREND}` (default 7 days) | Expected; it closes by itself when the forecast is longer than twice the threshold, which after a one-off copy or clean-up can take as long as the trend period (the old values must leave the window); after a clean-up you can close it manually. *Time until full* shows the current forecast |
| *Open QTS* opens the wrong address | The link uses `{HOST.CONN}` (address of the host SNMP interface), `{$QNAP.WEB.SCHEME}` and `{$QNAP.WEB.PORT}` | Set the two macros on the host; the SNMP interface must use the address under which QTS is reachable from your browser |
| *Status is critical* fires for a short operation (e.g. a volume check) | Observed so far: `Ready` and `Warning` (handled by *Status is Warning*); other QTS status texts are not known, so every other text raises the problem | Close it manually if expected; report the status text so it can be handled |
| *Memory: Available* is *Not supported* or shows a wrong value | Not seen so far: index 11 of `hrStorage` is *Available memory* on TVS-473e (QTS 5.2) and TS-251. Another QTS version or model may have no such entry or have it at another index | Check with `snmpget -v2c -c '<COMMUNITY>' <NAS-IP> 1.3.6.1.2.1.25.2.3.1.3.11` – the answer must be `"Available memory"`. If not, disable *Memory: Available*, *Memory utilization* and *High memory utilization* on that host |
| *Physical Drive Discovery* shows *item prototype with the same key already exists* while a USB drive is connected | 3.x: a USB drive appears in the QTS drive table without a slot label | Fixed in 4.0.0 by the filter `{$QNAP.DRIVE.ENC.EXCLUDE}` (`^33$`, USB enclosure on QTS 5.2). If your USB enclosure has another ID (QTS-MIB `1.3.6.1.4.1.55062.1.10.34`), change the macro on the host |
| Drives on a QM2 card are named `HDD5`, `HDD6`; an SSD added to an internal M.2 slot may shift the labels | Slot labels come from the legacy NAS-MIB slot table, joined to the drive table by index | Compare *Serial number* with QTS (*Storage & Snapshots → Disks/VJBOD*) after every drive change |
| After a USB drive is ejected its items show *Not supported* (*No Such Instance currently exists at this OID*) | The volume is gone from the SNMP tables; observed | Expected. Since 4.4.0 the next run of *External Drive Discovery* and *USB Drive Hardware Discovery* (up to 15 minutes) disables the items (*Disable lost resources* = *Immediately*) and keeps them for 365 days, so history stays; until then they are on the *Not supported* list. After re-connecting, Zabbix enables the same items again; they may show *Not supported* from the last check before they were disabled until their next poll (*Execute now* clears it) – verified. When the same drive was plugged in again – into the same port and into another port (front port 1 and back to rear port 4) – QTS gave it the same SNMP index: the same items (same item IDs) resumed with continuous history and Zabbix only renamed them to the new port. With several USB drives connected at once the index may differ; not tested |
| USB drive name shows `()` or an empty label | The volume has no label (QTS-MIB column 8) or the QTS name has no `Drive: '…'` part | Cosmetic; item keys use the SNMP index |
| *USB port N* label is not the physical port | The port number is the slot column of the QTS-MIB drive table; verified on TVS-473e: slot 1 = front USB port, slots 3 and 4 = rear USB ports; the same stick showed the same serial number in both ports | Other ports not checked – compare with QTS *External Devices*; the serial number identifies the drive in any case |
| *High I/O latency* fires on a busy volume | The default 50 ms comes from one week on one NAS; RAID scrubbing or a long backup may keep HDD latency higher | Raise `{$VOL.LATENCY.WARN:"[Volume X, Pool N]"}` for that volume on the host |
| SMART items are named `/dev/sda`, `/dev/sdb`… instead of slots | The QTS-MIB SMART table has the Linux device name only; the order does not follow the slots (test NAS: `sdc` = HDD1, `sdd` = HDD2, `sda` = HDD3, `sdb` = HDD4) and may change after a drive replacement | Map the devices once with *Power-On_Hours* or *Temperature* against QTS *Storage & Snapshots → Disks → SMART information*, and again after every drive change |
| Many Seagate SMART raw values are huge (e.g. *Command_Timeout* 4295032834, *Seek_Error_Rate* in billions) | Seagate packs several counters into one raw value | Not used by the template – only reallocated, pending and uncorrectable sectors, reported uncorrectable (187), end-to-end (184) and NVMe error counters are discovered; 187 and 184 were checked to be plain counters on both test NAS |
| A SMART attribute is missing on another drive or QTS version | Attribute names differ between vendors and QTS versions (QTS 5.2 uses *Retired_Block_Count* and the typo *Critial Warning*) | The filters also accept *Reallocated_Sector_Ct*, *Offline_Uncorrectable* and *Critical Warning*; check *SMART attributes: Raw data* (Test) for the names on your NAS |
| *Status is not responding (No data)* of a volume needs 2 hours | The volume status item discards unchanged values with a 1-hour heartbeat; a shorter window would raise false problems | Expected |
| The *Reallocated sectors and NVMe wear* table does not follow a changed `{$SMART.NVME.USED.WARN}` | The widget thresholds are typed in as fixed numbers (70/80), not linked to the macro | After changing the macro, also change the widget thresholds on *Storage: SMART* |
| *USB drives changed* comes 2–3 minutes after the change | *USB drives: Raw data* is polled every 2 minutes; QTS Information traps are not used | Expected. Do not go below 2 minutes – the QTS SNMP daemon is sensitive to load |
| No *USB drives changed* for a keyboard, USB network card or UPS | The QTS drive table lists only mass storage devices | Limitation of the method |
| Connected and removed have the same severity | One trigger on the list item; 4.3.0 test versions with separate *connected*/*removed* triggers on two items raised two events per change, one with an outdated list | Read the direction from the event name: the number of drives at the start of the list against the previous event |
| Moving the same stick to another port raises *USB drives changed* | The list contains the port number | Expected – also a physical action |
| Several USB drives at once not tested | Only one stick was available | The alarm works on the list text, so it does not depend on SNMP indexes; the per-drive items of *External Drive Discovery* were not checked with two drives |
| The *Time until full* honeycomb does not follow changed `{$POOL.FULL.DAYS.WARN}` / `{$VFS.FULL.DAYS.WARN}` | The widget thresholds are typed in as fixed numbers in seconds (2592000 = 30 days, 5184000 = 60 days) | After changing the macros, also change the widget thresholds on *Storage: Logical* |
| *Time until full* shows `Not decreasing (-1s)` | Zabbix always adds the raw value with its unit to a mapped value; the unit `s` is needed for the `1M 4d 11h` format | Cosmetic, expected (verified in *Latest data*, *Problems* and the honeycomb) |
| *Drive power-on time is long* (Information) right after the import for several drives | Every drive with at least `{$SMART.POWERON.INFO}` (7 years) of power-on time; on the test NAS TVS-473e `sda`, `sdc`, `sdd` and TS-251 `sda` | Expected – information only. Watch the SMART error counters and acknowledge the problems. They cannot be closed manually: power-on time grows every hour, so a closed problem would come back with the next value |
| *Power-on time* cells are not yellow or orange but in a severity colour | The *Drive age and NVMe health* table has *Show problems* on: an open problem colours the cell with its severity instead of the thresholds | Expected; the thresholds show when no problem is open |
| The *Drive age and NVMe health* table does not follow a changed `{$SMART.POWERON.INFO}` | The widget thresholds are typed in as fixed numbers in seconds (157680000 = 5 years, 220752000 = 7 years) | After changing the macro, also change the widget thresholds on *Storage: SMART* |
| *Power-on time* of a drive of another vendor shows hundreds of years | The vendor packs the value differently from Seagate `msec24hour32` (only the lower 32 bits are used) | Send the raw value from *SMART attributes: Raw data* |
| One power loss raises two *NVMe unsafe shutdown detected* problems | The counter grows on every NVMe drive at once | Expected; close both |
| *NVMe unsafe shutdown detected* comes up to an hour after the event | *SMART attributes: Raw data* is read every hour | Expected; take the time of the event from the QTS system log |
| A host macro `{$SMART.NVME.SPARE.WARN}` (or another SMART threshold) does not raise or close a problem at once | Triggers are evaluated only on a new stored value; SMART items discard unchanged values with a 1-day heartbeat | Expected; the change takes effect at the next changed value or heartbeat (up to a day) |
| *USB port N: Model* and *Serial number* empty in *Latest data* after the same stick is plugged in again | Discard unchanged with a 1-day heartbeat: the same value is not stored again, and *Latest data* shows only values younger than *Max history display period* (24 h) | Cosmetic; the value is in *History* and is stored again at the heartbeat |
| The average of *CPU Core N: Usage* is higher than *CPU usage* | QTS calculates them differently; on TVS-473e the cores were about 12 points higher over one hour, with the same curve (cores 56–75 %, CPU usage 49.5 %). How QTS calculates them is not documented in the MIB | Do not compare them; alerting uses *CPU usage*, the cores show which core is busy |
| The CPU fan of the TVS-473 has no item | It is in no SNMP table (NAS-MIB and QTS-MIB checked, QTS 5.2); QTS shows it as *CPU fan* (about 1100 RPM) | Only indirect protection: *CPU temperature is high* (`{$TEMP.CPU.CRIT}`). Check the fan in QTS: Control Panel → Hardware → Smart Fan |
| *Fan 2* is the only fan of the QM2 card, not its second fan | *N* in *Fan N* is the row number of the SNMP fan table (`{#FANID}`), kept because it is part of the item keys | Read the enclosure in brackets; the per-fan threshold context is the same number, e.g. `{$FAN.SPEED.MIN:"2"}` |
| A fan name shows `enclosure N` instead of a model | The enclosure ID of the fan is not in the enclosure table | Send the *Test* result of *Fans: Raw data* |
| *Speed is too low or stopped* comes about 15 minutes after the fan stopped | All readings of 15 minutes (3 readings every 5 minutes) must be below the threshold | Expected – no false alarm from a single bad reading |
| A changed fan threshold host macro acts at once, but renamed fans appear only up to an hour later | Prototype changes reach the host at the next fan discovery (*Fans: Raw data* every hour) | *Execute now* on *Fans: Raw data* |
| A drive raises *Temperature is high* and *Temperature is critical* at the same time | When a temperature jumps over both thresholds in one reading, both triggers change on the same value and the dependency does not hold back *high* (seen in a test with both thresholds lowered) | Expected; in normal operation the temperature passes *high* first |
| Old temperature problems show the temperature in their name | Event names are stored when the problem starts; before 4.4.0 the temperature was part of the trigger name | Expected; new problems have it in *Operational data* |
| Network interface names have no NIC vendor or model | QTS does not report it over SNMP: `ifDescr` is the name (`eth0`), `ifAlias` is empty, the QNAP tables have the name only (TVS-473e) | See the model in QTS: Network & Virtual Switch → Interfaces |
| `ethN` order does not follow *Adapter N* in QTS or the SNMP index (e.g. `eth3` = index 2, `eth0` = index 4) | The order is set by the system | Compare the *MAC address* item with the MAC address of the adapter in QTS |
| `eth4` is in SNMP but not monitored | An interface without a port in QTS, always down with speed 0 (TVS-473e) | After adding a NIC, set `{$NET.IF.IFNAME.MATCHES}` = `^eth[0-4]$` on the host |
| Closed pool or firmware problems show the current value in *Operational data* (e.g. `Status: Ready (0)` next to a resolved *Status is Warning*) | `{ITEM.LASTVALUE1}` is resolved when the list is shown, not when the event happened | Expected; the value at the time of the event is in the item history |
| *QTS firmware upgrade available* appears or closes up to 1 hour after QTS finds or installs the update | *Firmware: Upgrade available* is polled every hour (on TS-251 the problem closed at the first reading after the firmware update) | *Execute now* on *Firmware: Upgrade available* |
| No "update available" for QTS applications | The *latest version* column of applicationsTable is not reliable: it never showed a version newer than the installed one (QKVM: 4.2.1.127 while App Center offered 4.2.1.148), for QVRProServer and for QsyncServer on TS-251 it shows an older one; other application columns and scalars of QTS-MIB return *No Such Object* | Check updates in App Center |
| Uninstalled applications stay as disabled items for 30 days | *QTS Application Discovery*: *Disable lost resources* = *Immediately*, *Delete lost resources* = 30 days | Expected; the version history is kept for 30 days |
| Proxmox (or another remote client) cannot use NFS, but *NFS service is down* shows no problem | The check runs from the Zabbix server to TCP port 2049 on the NAS address in the LAN; a remote client may use another path (e.g. the public address and port forwarding), which the template does not see | Check the NFS storage on the client side (e.g. `pvesm status` on Proxmox) |
| *NFS service is down* shows the port only | `net.tcp.service` checks that TCP port 2049 answers, not the exports or permissions | Expected |
| *Swap: Total* / *Swap: Used* wrong or *Not supported* on another model | Fixed `hrStorage` index 10, checked on TVS-473e and TS-251 (QTS 5.2) | Check `snmpwalk … 1.3.6.1.2.1.25.2.3.1.3` on that NAS |
| *QTS applications* widget rows are not in alphabetical order | *Top items* orders rows by its own setting; no ordering by item name was found | Cosmetic |
| UPS values when the NAS runs on battery are not known | Not tested: the status text of *UPS: Status*, the course of *UPS: Battery charge* and whether *UPS: Connection* stays 1 | *UPS battery charge is below the warning level* is untested; report the values after a power failure |
| UPS data items have no new values on a NAS without a UPS or with the UPS unplugged | Not tested what QTS-MIB `13.2`–`13.9` return then; preprocessing discards errors and empty values, so the items stay supported without new data | Expected; set `{$QNAP.UPS.CONTROL}` = 0 on a NAS without a UPS |
| UPS connected over the network (*Network UPS slave*) not tested | Only UPS units on USB were checked | Report the values of `13.1` and `12.20` |
| `snmpwalk` shows no UPS model, load or battery | QTS-MIB `13.2`–`13.9` answer only a direct GET (checked on both NAS) | Use `snmpget … 1.3.6.1.4.1.55062.1.13.2.0`; Zabbix items use GET |
| `snmpwalk` shows no NFS v2/v3 or NFS v4 flag | QTS-MIB `14.1` and `14.2` answer only a direct GET (checked on both NAS) | Use `snmpget … 1.3.6.1.4.1.55062.1.14.2.0`; Zabbix items use GET |
| A trend period longer than `31d` gives the same forecast as `31d` | `timeleft()` reads the history of *Free space*, which is kept for 31 days | Do not set more than `31d`, or raise the history of the free space prototypes |
| *Thin volume* of a static volume not verified | No static volume on the test NAS; by the MIB (`volumeThin`: no/yes) a static volume is 0 | Report if a static volume shows *Yes (thin)* |
| *SNMP requests with a wrong community* does not say who asks | `snmpInBadCommunityNames` is only a counter; the source address is not in SNMP | Check Zabbix network discovery rules with SNMP checks (the source on TVS-473e), other monitoring systems, scripts and the SNMP access rules of QTS; the NAS firewall log may show the source |
| *Number of running VMs decreased* after a restart from inside the VM or a planned stop | The count is taken every 5 minutes from the process list; a restart that takes longer than one check is seen as a stop | Expected; close the problem manually |
| Containers of another type are not counted | Only `containerd-shim` processes (Docker containers of Container Station) are counted; checked with 2 containers on TVS-473e | Report the process name used by your container type |
| Process names are cut, e.g. `Plex Media Serv` | `hrSWRunName` holds at most 15 characters (the Linux process name) | Use the cut name in `{$QNAP.PROC.NAME.MATCHES}` |
| A service that was not running at discovery time is not monitored | *Process Discovery* creates items only for running processes, so an application that is not installed raises no problem | Expected; the item appears within 5 minutes after the process starts |
| *Process … is not running* stays after an application was removed on purpose | The item of a stopped process is not disabled, so it keeps 0 | Close the problem manually; the item and trigger are deleted after 7 days |
| The number of running instances changes (e.g. `RTRR` 2–4, `smbd` per client) | Some services start extra processes for jobs or connections | Expected; only 0 raises a problem |
| *{process}: Memory used* is higher than in QTS Resource Monitor | `hrSWRunPerfMem` is the resident memory of each process; shared libraries and shared memory count for every process of the application (e.g. `smbd`, `mysqld`) | Expected; read it as a trend, not as exact RAM |
| *Memory used* jumps for a short time (e.g. RTRR +14 MB) | A job started an extra process at the time of the reading | Expected; compare with *Running instances* |
| Storage items (free space, size, pools, RAID, storage discovery) are delayed by tens of minutes, *Administration → Queue* lists them | While QTS deletes snapshots or runs other heavy Storage & Snapshots tasks it answers the storage tables slowly; Zabbix postpones them and, for a while, also other items of the host | Expected; the queue clears by itself about 15 minutes after the task ends |
| During a QTS firmware update many *… is not responding (No data)* problems appear for a few minutes | QTS stops its hardware services long before the restart while the NAS still answers ping and part of SNMP, so *Host is unavailable* / *No SNMP data collection* do not fire and cannot hide them | Put the host into a Zabbix maintenance period (*Data collection → Maintenance*, *With data collection*) for the update |
| *Firmware: Upgrade available* stays *No* while QTS already offers a new version | QTS sets the flag only after its own scheduled update check, not when the new version is shown in the web interface (TS-251 raised it 6 days after the release date) | Expected; the trigger fires after the next QTS check |
| `snmpwalk` shows no Telnet, FTP or SSH flags | The QTS-MIB service flags (`14.5`, `14.8`, `14.10`, `14.11`, `14.15`) answer only a direct GET (checked on both NAS) | Use `snmpget … 1.3.6.1.4.1.55062.1.14.5.0`; Zabbix items use GET |
| *FTP without TLS* tile is yellow while FTP is off | QTS keeps the "standard FTP allowed" flag at 1 when FTP is disabled (both NAS) | Expected; the trigger fires only while FTP is enabled |
| Telnet, FTP or SSH changes in QTS show up up to 1 hour later | The service items are polled every hour | *Execute now* on the item |
| VM and container names are not shown | SNMP gives only the process name; parameters contain the VM UUID and the Docker ID (`hrSWRunParameters`) | Per-VM monitoring with a UUID → name macro is planned for a later version |
| The *UPS* dashboard page does not follow changed thresholds | Gauge thresholds are fixed numbers (battery 50/90 %, load 60/80 %) | After changing `{$QNAP.UPS.LOAD.MAX}`, also change the gauge on *UPS* |
| *System Component Discovery* items may swap enclosures after an expansion unit is connected | Item keys use the index of the enclosure table (`{#SNMPINDEX}`); not tested – no expansion unit available | After connecting one, compare the enclosure *Serial number* with QTS |

---

## 📝 Changelog

See [CHANGELOG.md](CHANGELOG.md).

<br>
<br>

***
<br>
<br>

# Szablon Zabbix: QNAP QTS by SNMP

Zoptymalizowany, natywny szablon SNMP dla serwerów NAS firmy QNAP (testowany na modelach TVS-473e oraz TS-251). Zaprojektowany dla środowisk produkcyjnych: odpytywanie SNMP stanu systemu, pamięci masowej i sieci, pułapki SNMP ze zdarzeniami QTS, preprocessing JavaScript, makra z kontekstem oraz drzewa zależności, aby zapobiegać fałszywym alarmom.

**Wersja szablonu:** 5.5.0 (Release)  
**Wymagania:** Zabbix 8.0+  
**Autor:** Grzegorz Cześnik (grzegorz@net59.pl)

---

## ✅ Co nowego w wersji 5.5.0 (względem 5.4.0)

Nic z 5.4.0 nie jest usuwane, żaden klucz itemu ani tag z 5.4.0 się nie zmienia; import na 5.4.0 dodaje jeden item, jeden prototyp itemu, jeden prototyp triggera i widget dashboardu oraz zmienia nazwę, wyrażenie i opis triggera statusu wolumenu. Sprawdzone na TVS-473e (QTS 5.2.12) i TS-251 (QTS 5.2.11).
* **Pamięć kluczowych aplikacji:** item *Processes: Memory raw data* (jeden walk SNMP `hrSWRunName` i `hrSWRunPerfMem`, co 15 minut, bez zapisu, timeout 10 s) i w *Process Discovery* prototyp *{proces}: Memory used* – łączna pamięć rezydentna wszystkich uruchomionych procesów o tej nazwie, w bajtach. Porównane z `snmpget` dla każdego PID: mysqld i smbd co do bajta, Plex z różnicą 0,1 %; różnica przy RTRR to jeden krótko działający dodatkowy proces. Dashboard *Services*: tabela *Memory of applications* (*Top items*).
* **Stan Warning wolumenu osobno od stanów krytycznych:** *{wolumen}: Status is not Ready* (High) to teraz *{wolumen}: Status is critical* (High) i zgłasza się przy każdym stanie innym niż `Ready` i `Warning`; nowy *{wolumen}: Status is Warning* (Average) obejmuje `Warning`. Powód: QTS ustawia wolumen na *Warning*, gdy zajęte miejsce przekroczy próg alarmu pojemności w QTS (domyślnie 80 %), a wtedy zgłasza się też *Low free space* – pełny wolumen nie daje już problemu High. Zaobserwowane na TVS-473e: *Warning* wolumenu razem z pułapką QTS *Volume … has reached the space alert threshold*. Test wyrażeń: `Warning` → tylko *Warning*; `Error` → tylko *critical*; `Ready` → żaden.
* **Sprawdzone na QTS 5.2.12:** po aktualizacji TVS-473e z 5.2.11.3683 do 5.2.12.3715 żaden item nie jest *Not supported*; *Firmware version has changed* pokazał `5.2.11.3683 → 5.2.12.3715`; wartości UPS, flagi usług (GET) i wszystkie tabele wentylatorów bez zmian.
* **Sprawdzone i pominięte:** wentylator procesora TVS-473 i ustawienia *Inteligentnego chłodzenia* QTS (tryb, progi) – nie ma ich w żadnej tabeli SNMP (NAS-MIB i QTS-MIB, ponownie odczytane wszystkie cztery tabele wentylatorów).

## ✅ Co nowego w wersji 5.4.0 (względem 5.3.0)

Nic z 5.3.0 nie jest usuwane, żaden klucz itemu ani tag z 5.3.0 się nie zmienia; import na 5.3.0 dodaje jeden item i dwa makra, zmienia formuły dwóch prototypów *Time until full* i wyrażenie triggera *NFS service is down*. Sprawdzone na TVS-473e i TS-251 (QTS 5.2).
* **Okres trendu prognozy zapełnienia jako makro:** `{$POOL.FULL.TREND}` i `{$VFS.FULL.TREND}` (domyślnie `7d`, jak dotąd) ustawiają okres trendu wolnego miejsca dla *Pool {#POOLID}: Time until full* i *{wolumen}: Time until full*; kontekst dla puli albo wolumenu, np. `{$VFS.FULL.TREND:"[Volume VM_Data, Pool 1]"}`. Maksymalnie `31d` (historia *Free space*). Sprawdzone: przy wartości domyślnej prognozy się nie zmieniły; makro hosta `14d` dla jednego wolumenu na TVS-473e zmieniło tylko ten wolumen (19d 15h → 13d 3h), po usunięciu wróciła wartość z 7 dni.
* **NFS v4:** item *Service status: NFS v4 enabled in QTS* (QTS-MIB `14.2`, `nfsV4IsEnabled`, co godzinę). *NFS service is down* zgłasza się teraz, gdy port TCP 2049 nie odpowiada, a QTS podaje, że włączony jest NFS v2/v3 **albo** NFS v4, więc NAS udostępniający tylko NFS v4 też jest objęty. Sprawdzone przez `snmpget` i w Zabbixie: TVS-473e – obie flagi 1, TS-251 – obie 0. Test wyrażenia: port nie odpowiada i włączony tylko NFS v4 → problem; port nie odpowiada i obie flagi 0 → brak problemu; port odpowiada → brak problemu.
* **Dashboard:** *System Overview* – nowy podział szerokości górnego rzędu, więc model CPU i daty ping / SNMP nie są już obcinane; *Network & Services* – kafelek portu NFS obok SMB i WWW QTS, mniejsza czcionka wartości, czasu i opisu w tych trzech kafelkach, mniejsza jednostka w *ICMP loss*; *Services* – nowe kafelki *SSH* (żółty, gdy włączony), *NFS v2/v3* i *NFS v4*, sześć kafelków usług w jednym rzędzie na dole, trzy liczniki szersze na górze; *Storage: Logical* – stały rozmiar etykiet w *Time until full* (długie nazwy wolumenów i *Not decreasing* nie są już obcinane, pule i wolumeny jednym rozmiarem), bez miejsc po przecinku w *Pool status*.
* **Wykres *VMs and containers*:** *Virtualization: Running VMs* i *Containers: Running containers* zapisują każdy odczyt (*Discard unchanged with heartbeat* `5m`, było `1h`), więc wykres ma dane także dla okresów krótszych niż godzina. Triggery na tych itemach są zamykane ręcznie, więc działają jak dotąd.
* **Sprawdzone i pominięte:** zależności triggerów wartości (temperatury, dyski, miejsce) od *No SNMP data collection*. Bez nowych danych SNMP `last()` zostaje w ostatnim stanie, a funkcje z oknem czasowym przechodzą w *Unknown*, więc nowe problemy nie powstają; triggery hosta i `nodata` już zależą od *Host is unavailable* → *No SNMP data collection*.

## ✅ Co nowego w wersji 5.3.0 (względem 5.2.0)

Nic z 5.2.0 nie jest usuwane, żaden klucz itemu ani tag z 5.2.0 się nie zmienia; import na 5.2.0 dodaje elementy i stronę dashboardu oraz zmienia wyrażenie *SNMP requests with a wrong community*. Sprawdzone na TVS-473e i TS-251 (QTS 5.2).
* **Złe community w ciągu godziny:** nowy item obliczany *SNMP: Requests with wrong community per hour* (suma z ostatniej godziny, co 5 minut). *SNMP requests with a wrong community* korzysta teraz z niego i pokazuje w *Operational data* *Last hour: N* (było *Last 5 minutes*), więc problem pokazuje liczbę porównywaną z `{$QNAP.SNMP.BADCOMM.MAX}`. Na TVS-473e zapytania wysyłała reguła network discovery Zabbixa z testami SNMP i innym community; opis triggera wymienia teraz ten przypadek. Test z progiem -1 na hoście: problem z *Last hour: 0*, zamknięty po usunięciu makra.
* **Kluczowe procesy QTS:** reguła *Process Discovery* (zależna od *Processes: Raw data*, bez dodatkowego zapytania SNMP) z *{proces}: Running instances* dla każdego uruchomionego procesu, którego nazwa pasuje do `{$QNAP.PROC.NAME.MATCHES}` (domyślnie `RTRR`, `dataBackupd`, `qsyncsrvd`, `mysqld`, `smbd`, `upsd`, `Plex Media Serv`), i triggerem *Process {proces} is not running* (Average, zamykany ręcznie). Odkrywane są tylko działające procesy, więc niezainstalowana aplikacja nie daje problemu. Proces, który się zatrzyma, nie jest wyłączany: jego item dostaje 0 i włącza się trigger; item jest usuwany 7 dni po zatrzymaniu procesu. Sprawdzone: 7 procesów na TVS-473e, 4 na TS-251 (`mysqld`, `qsyncsrvd`, `smbd`, `upsd`), liczby zgodne z walkiem procesów. Test: Plex Media Server zatrzymany w App Center → *Process Plex Media Serv is not running* (*Running instances: 0*); uruchomiony ponownie → zamknięty. `RTRR` przez 7 dni: nigdy mniej niż 2 procesy, do 4 podczas zadań replikacji.
* **Telnet, FTP i SSH w QTS:** itemy *Service status: Telnet enabled in QTS*, *FTP enabled in QTS*, *FTP without encryption allowed*, *FTP anonymous access enabled* i *SSH enabled in QTS* (QTS-MIB `14.8`, `14.10`, `14.11`, `14.15`, `14.5`, co godzinę) oraz triggery *Telnet is enabled* (High), *FTP without encryption is enabled* (Warning, tylko przy włączonym FTP), *Anonymous FTP access is enabled* (High, tylko przy włączonym FTP) i *SSH is enabled* (Warning). Wyłączane na hoście makrami `{$QNAP.TELNET.CONTROL}`, `{$QNAP.FTP.CONTROL}` i `{$QNAP.SSH.CONTROL}` = 0. Sprawdzone z QTS na obu NAS-ach: Telnet, FTP i SSH wyłączone → 0; dozwolony zwykły FTP → 1. Test: włączony SSH w QTS na TVS-473e → *SSH is enabled*; wyłączony → zamknięty.
* **Poprawka do 5.1.0:** QTS 5.2 zwraca flagi SSH, Telnet i FTP z QTS-MIB – odpowiadają na bezpośredni GET (którego używają itemy SNMP Zabbixa), ale `snmpwalk` ich nie pokazuje. W 5.1.0 były opisane jako niezwracane.
* **Strona dashboardu *Services*:** kafelki uruchomionych VM i kontenerów, zapytań ze złym community w ostatniej godzinie (czerwony od 1), Telnetu (czerwony, gdy włączony), FTP i FTP bez TLS (żółte, gdy włączone); honeycomb *Processes* (czerwony przy 0, zielony od 1); wykresy *VMs and containers* i *SNMP wrong community*; *Service problems* (tag `scope: security` albo `component: application`).
* **Dashboard:** mniejsza czcionka opisu i czasu w kafelkach item value na stronach *System Overview*, *Network & Services* i *UPS*.
* **Sprawdzone i pominięte:** „dostępna aktualizacja” aplikacji QTS. Kolumna *latest version* tabeli applicationsTable nie nadąża za App Center (QKVM / Virtualization Station: zainstalowana i *latest version* 4.2.1.127, a App Center proponował 4.2.1.148, także po odświeżeniu App Center); pozostałe kolumny i skalary aplikacji w QTS-MIB zwracają *No Such Object*. Innego źródła w SNMP nie znaleziono.

## ✅ Co nowego w wersji 5.2.0 (względem 5.1.0)

Nic z 5.1.0 nie jest usuwane, żaden klucz itemu, tag ani wyrażenie triggera z 5.1.0 się nie zmienia; import na 5.1.0 dodaje elementy i stronę dashboardu. Sprawdzone na TVS-473e (QTS 5.2).
* **Zapytania SNMP ze złym community:** item *SNMP: Requests with wrong community* (SNMPv2-MIB `snmpInBadCommunityNames`, co 5 minut, *Simple change* = zapytania od poprzedniego odczytu) i trigger *SNMP requests with a wrong community* (Warning, suma z godziny powyżej `{$QNAP.SNMP.BADCOMM.MAX}`, domyślnie 0). Pokazuje, że jakieś urządzenie albo program odpytuje NAS starym lub złym community albo że SNMP jest osiągalne z niezaufanej sieci. Na TVS-473e licznik wzrósł z 549 do 569 przy tym samym czasie pracy snmpd.
* **Uruchomione VM i kontenery:** item główny *Processes: Raw data* (HOST-RESOURCES-MIB `hrSWRunName`, walk co 5 minut, ok. 1100 wpisów w 1,1 s na TVS-473e) i itemy zależne *Virtualization: Running VMs* (procesy `qemu-system-x86`) oraz *Containers: Running containers* (procesy `containerd-shim`); triggery *Number of running VMs decreased* i *Number of running containers decreased* (Warning, poprzednia → obecna liczba w nazwie zdarzenia, zamykane ręcznie). Sprawdzone: 6 procesów = 6 uruchomionych VM w Virtualization Station, 2 procesy = 2 uruchomione kontenery w Container Station. Test VM: VM zatrzymana, problem *… 6 → 5* otwarty.
* **Strona dashboardu *UPS*:** model, połączenie, status, data produkcji, typ baterii, próg ostrzeżenia, wskaźniki naładowania baterii (czerwony poniżej 50 %, żółty poniżej 90 %) i obciążenia (żółty od 60 %, czerwony od 80 %), wykres naładowania i obciążenia z problemami, problemy UPS (tag `component: power`).
* **Sprawdzone i pominięte:** nazwy VM i kontenerów (SNMP podaje w `hrSWRunParameters` tylko UUID VM i ID Dockera; monitoring każdej VM z makrem UUID → nazwa jest planowany), tabela zasilaczy NAS-MIB (wiersz na każdą obudowę – NAS, karta QM2, BOOT, USB – wentylator i temperatura `-1`/`0`, status zawsze `0`), wiek baterii UPS (data produkcji dotyczy UPS-a, nie baterii).

## ✅ Co nowego w wersji 5.1.0 (względem 5.0.0)

Nic z 5.0.0 nie jest usuwane, żaden klucz itemu ani tag się nie zmienia; import na 5.0.0 dodaje elementy i zmienia wyrażenie triggera *NFS service is down*. Odczyty SNMP sprawdzone na TVS-473e i TS-251 (QTS 5.2).
* **Wolumeny uproszczone (thin):** prototyp itemu *{volume}: Thin volume* w *Logical Volume Discovery* (tabela wolumenów QTS-MIB, kolumna 7 `volumeThin`, co godzinę): *Yes (thin)* / *No (thick or static)*. Wolumen uproszczony zajmuje miejsce w puli dopiero przy zapisie danych, więc liczy się wolne miejsce w puli, nie tylko w wolumenie. Sprawdzone: 17 pełnych wolumenów TVS-473e zwraca 0, 2 uproszczone wolumeny TS-251 zwracają 1 – tak samo jak w QTS *Pamięć masowa i migawki*.
* **Wykrywanie UPS-a:** itemy *UPS: Connection* (QTS-MIB `upsStatus`: 1 = Connected, -1 = Not detected) i *UPS: Status* (`sysUPSStatus`, tekst `ok` / `unknown`), co 2 minuty; trigger *UPS is not detected* (Average), wyłączany na hoście makrem `{$QNAP.UPS.CONTROL}` = 0. QTS zapisuje podłączenie i odłączenie UPS-a jako zdarzenia *Informacje*, które nie są wysyłane jako pułapki, więc jedynym źródłem jest odpytywanie. Sprawdzone na TVS-473e (APC Back-UPS XS 1400U na USB): odłączenie kabla USB → `unknown` / `-1`; podłączenie → `ok` / `1`.
* **Dane UPS-a:** *UPS: Model*, *Manufacturer*, *Serial number*, *Manufacture date* i *Battery type* (co godzinę), *UPS: Load* i *UPS: Battery charge* (%, co 2 minuty), *UPS: Battery charge warning level* (%, próg ustawiony w UPS-ie); triggery *UPS battery charge is below the warning level* (High) i *High UPS load (>{$QNAP.UPS.LOAD.MAX}% for 15m)* (Warning, domyślnie 80 %). Tych OID-ów (QTS-MIB `13.2`–`13.9`) nie pokazuje `snmpwalk`, ale odpowiadają na bezpośredni GET, którego Zabbix używa dla itemów SNMP. Sprawdzone na obu NAS-ach z APC Back-UPS XS 1400U i XS 700U. Błędy i puste wartości są odrzucane w preprocessingu.
* **Trigger NFS idzie za QTS:** item *Service status: NFS v2/v3 enabled in QTS* (`nfsV2V3IsEnabled`, co godzinę); *NFS service is down* odpala się tylko wtedy, gdy QTS podaje, że NFS v2/v3 jest włączony, więc NAS bez NFS nie potrzebuje makra. Sprawdzone: TVS-473e `1` (NFS używany), TS-251 `0` (NFS nieużywany).
* **Opis szablonu** kończy się linkiem do strony projektu.
* **Sprawdzone i pominięte:** `sysPowerStatus` (zawsze 0; awarii nie da się sprawdzić na NAS-ie z jednym zasilaczem), flaga SSD cache wolumenów i statystyki cache SSD (cache nieużywany na obu NAS-ach; wolumen USB zwrócił `-1`, czego nie ma w MIB), flagi NFS v4, SSH, Telnet i FTP (QTS 5.2 ich nie zwraca).

## ✅ Co nowego w wersji 5.0.0 (względem 4.5.0)

Żaden klucz itemu, tag ani wyrażenie triggera z 4.5.0 się nie zmienia; szablon i dashboard mają nowe nazwy, import na 4.5.0 dodaje elementy, zmienia nazwę zdarzenia w dwóch triggerach i dodaje widgety. Sprawdzone na TVS-473e i TS-251 (QTS 5.2). Wersja 4.6.0 nie była wydana osobno.
* **Nowa nazwa:** szablon nazywa się teraz **QNAP QTS by SNMP** (wcześniej *SNMP QNAP TVS-473e*), dashboard **QNAP QTS Overview** (wcześniej *QNAP TVS-473e Overview*), plik `QNAP QTS by SNMP.yaml`. Szablon działa z każdym NAS-em QNAP z QTS, który odpowiada na QTS-MIB, nie tylko z TVS-473e. UUID bez zmian.
* **Poprzednia i nowa wersja w nazwie zdarzenia:** *Firmware version has changed* i *App {#APPNAME}: Version changed* dostają nazwę zdarzenia `…: {FUNCTION.VALUE2} → {FUNCTION.VALUE1}` – wersje z chwili zmiany, np. *App QVPN: Version changed on QNAP TVS-473e: 3.4.1640 → 3.4.1640-test*. *Operational data* usunięte (pokazywało bieżącą wartość, a nie tę z chwili zdarzenia). Sprawdzone na Zabbix 8.0 na obu NAS-ach (po 40 zdarzeń testowych w każdą stronę). Świadomy wyjątek od zasady „bez zmiennych wartości w nazwach”: zdarzenia jednorazowe, zamykane ręcznie.
* **Swap:** itemy *Swap: Total*, *Swap: Used* (HOST-RESOURCES-MIB `hrStorage` „Swap space”, indeks 10 na obu NAS-ach) i *Swap utilization* (zaokrąglone do 0,1 %), trigger *High swap utilization (>{$SWAP.UTIL.MAX}% for 15m)* (Warning, domyślnie 50 %). Sprawdzone z progiem obniżonym do 5 % na TVS-473e: problem otwarty, zamknięty po usunięciu makra.
* **Usługa NFS:** item *Service status: NFS (file sharing)* (port TCP 2049, co minutę) i trigger *NFS service is down* (High, 3 minuty), wyłączany na hoście makrem `{$QNAP.NFS.CONTROL}` = 0. Sprawdzone na TS-251 bez NFS: problem otwarty, zamknięty po ustawieniu makra na 0.
* **Model procesora:** item *CPU model* (HOST-RESOURCES-MIB `hrDeviceDescr`, indeks 196608, raz na dobę), skracany JavaScriptem (bez przedrostka producenta, (R)/(TM), słów *Embedded*/*CPU*/*Processor* i nazwy grafiki zintegrowanej), połączony z polem inwentarza *Hardware*: `AMD R-Series RX-421BD` (TVS-473e), `Intel Celeron J1800 @ 2.41GHz` (TS-251).
* **Dashboard:** *System Overview* dostaje *CPU model* w górnym rzędzie (model, procesor, czas pracy, firmware, ping, SNMP), *Firmware upgrade*, wskaźnik *Swap* (żółty od 50 %, czerwony od 80 %) i *QTS applications* (zainstalowane wersje); *Storage: Logical* dostaje kafelki *Pool status* (zielony Ready, żółty Warning, czerwony Not ready/Error).
* **Sprawdzone i pominięte:** partycje systemowe QTS (`/mnt/ext` ok. 92 % to normalny stan QTS, a QTS sam ostrzega o braku miejsca); stan i liczniki błędów dysków z `hrDeviceTable` (dla dysków nie są podawane); stan dysków USB z QTS-MIB (działający pendrive ma *Abnormal*).

## ✅ Co nowego w wersji 4.5.0 (względem 4.4.0)

Żaden klucz itemu, tag ani wyrażenie triggera z 4.4.0 się nie zmienia; import na 4.4.0 dodaje elementy i zmienia jeden trigger (*Firmware version has changed*). Sprawdzone na TVS-473e i TS-251 (QTS 5.2).
* **Status puli:** nowy prototyp itemu *Pool {#POOLID}: Status* (QTS-MIB poolStatus `1.3.6.1.4.1.55062.1.10.7.1.5`, mapa wartości *QNAP Pool Status*: 0 Ready, -1 Warning, -2 Not ready, -3 Error) z trzema triggerami: *Status is Warning* (Warning), *Status is critical (Not ready/Error)* (High, także dla nieznanych kodów powyżej 0) i *Status is not responding (No data)* (Average). Sprawdzone podmianą wartości w preprocessingu: Warning → High → Ready na obu pulach TVS-473e, High na TS-251.
* **Aplikacje QTS:** nowy item *QTS applications: Raw data* (jeden SNMP walk tabeli applicationsTable z QTS-MIB co godzinę) i reguła *QTS Application Discovery*: *App {#APPNAME}: Version* dla każdej zainstalowanej aplikacji (21 na TVS-473e, 19 na TS-251) i Information *App {#APPNAME}: Version changed* (jeden problem na zmianę, zamykany ręcznie). Filtr po nazwie: `{$QNAP.APP.NAME.MATCHES}` i `{$QNAP.APP.NAME.NOT_MATCHES}`. Sprawdzone na prawdziwej aktualizacji: ClamAV `0.103.11.50` → `0.103.11.81` na TVS-473e.
* **Nowe firmware QTS:** item *Firmware: Upgrade available* (QTS-MIB firmwareUpgradeAvailable `1.3.6.1.4.1.55062.1.12.7.0`, co godzinę, 0 = No, 1 = Yes) i trigger Information *QTS firmware upgrade available*. Sprawdzone na TS-251: problem otwarty, zamknięty przy pierwszym odczycie po aktualizacji firmware do 5.2.11.3683.
* **Poprawka – *Firmware version has changed*:** pokazywał dwa razy tę samą wersję (`Previous version: 5.2.11.3683, New version: 5.2.11.3683` na TS-251) i zamykał się sam przy następnej zapisanej wartości. Teraz *Operational data* `Now: {ITEM.LASTVALUE1}` i *OK event generation* = *None*: jeden problem na zmianę, zamykany ręcznie; poprzednia wersja jest w historii itemu *Firmware version*.
* **Sprawdzone i pominięte:** „dostępna aktualizacja” aplikacji – kolumna *latest version* tabeli applicationsTable nigdy nie pokazała wersji nowszej od zainstalowanej (dla QVRProServer i QsyncServer pokazuje nawet starszą); numer nowego firmware – QTS-MIB ma tylko flagę 0/1.

## ✅ Co nowego w wersji 4.4.0 (względem 4.3.0)

Żaden klucz itemu ani tag z 4.3.0 się nie zmienia; import na 4.3.0 dodaje elementy, zmienia dwa ustawienia reguł odkrywania i odkrywanie wentylatorów (klucze itemów wentylatorów zostają, historia zostaje) oraz nazwy pięciu triggerów temperatury (wyrażenia bez zmian). Sprawdzone na TVS-473e i TS-251 (QTS 5.2); triggery temperatury i jednostka IOPS na TVS-473e; przegląd wszystkich 16 reguł odkrywania.
* **Wiek dysku (czas pracy):** nowa reguła *SMART Power-On Hours Discovery* z itemem *{dev}: Power-on time* dla każdego dysku (HDD *Power-On_Hours*, NVMe *Power On Hours*), pokazywanym jako `7y 0m 21d`. Seagate pakuje tę wartość (format smartctl `msec24hour32`); używane są tylko dolne 32 bity, czyli godziny (TS-251 `/dev/sda`: surowo 234415020113585 = 65201 h).
  * jeden trigger, *Drive power-on time is long* (**Information**), od `{$SMART.POWERON.INFO}` = 7 lat. Sam wiek nie jest powodem do wymiany dysku – psujący się dysk widać w licznikach błędów SMART, które mają własne problemy. Problem zostaje otwarty do wymiany dysku; po sprawdzeniu oznacz go Acknowledge (bez ręcznego zamykania – wróciłby przy następnej wartości, co godzinę).
* **Zdrowie NVMe:** nowa reguła *SMART NVMe Health Discovery* (jeden wiersz *Available Spare* na dysk NVMe) z dwoma itemami na dysk:
  * *Available spare* (%) – *NVMe available spare is low* (Warning) poniżej `{$SMART.NVME.SPARE.WARN}` = 50 %, dużo wcześniej niż próg producenta, przy którym dysk zgłasza krytyczne ostrzeżenie SMART (10 % na testowych dyskach); to stan – bez ręcznego zamykania;
  * *Unsafe shutdowns* – *NVMe unsafe shutdown detected* (Warning) przy każdym wzroście licznika (zanik zasilania albo wyłączenie bez zamknięcia systemu); jeden problem na wzrost, zamykany ręcznie.
* **Itemy odłączonego dysku USB są wyłączane:** *External Drive Discovery (USB/eSATA)* i *USB Drive Hardware Discovery* mają teraz *Disable lost resources* = *Immediately* (było *Never*), więc itemy wyjętego dysku nie wiszą już na liście *Not supported*. Sprawdzone: po ponownym podłączeniu tego samego pendrive'a Zabbix włączył z powrotem te same itemy (te same ID, historia zachowana). *Delete lost resources* bez zmian – 365 dni.
* **Wentylatory z nazwą obudowy:** *Fan 1 (TVS-473)*, *Fan 2 (QM2-2P-244A)*, *Fan 1 (TS-251)* zamiast *Fan 1*, *Fan 2*. Nowy item *Fans: Raw data* czyta co godzinę jednym `walk[]` tabele wentylatorów i obudów (starszy NAS-MIB); JavaScript łączy je po ID obudowy, a *Fan Discovery (System and Expansion)* jest teraz regułą zależną od niego. Klucze itemów się nie zmieniły: te same itemy (te same ID) zachowały historię (sprawdzone na obu NAS-ach). Na TVS-473e Fan 1 to wentylator systemowy, a Fan 2 to wentylator karty QM2 (porównane z QTS); *N* to numer wiersza tabeli wentylatorów SNMP, nie fizyczny numer wentylatora.
  * *Speed is too low or stopped* zgłasza problem, gdy wszystkie odczyty z 15 minut są poniżej progu (było: jeden odczyt), i zamyka go przy pierwszym odczycie powyżej; próg można ustawić dla jednego wentylatora, np. `{$FAN.SPEED.MIN:"2"}`. Sprawdzone makrem hosta: problem tylko dla wentylatora z tym kontekstem, zamknął się sam po usunięciu makra.
  * *Status code* zapisuje wartość tylko przy zmianie, co najmniej raz na godzinę.
  * Wentylator procesora TVS-473 nie jest dostępny przez SNMP (patrz *Znane problemy*).
* **Rdzenie CPU:** *CPU Core N: Usage* co 5 minut (było co minutę) – mniej odpytań SNMP; opis wyjaśnia, że rdzenie są liczone inaczej niż *CPU usage*.
* **Dashboard:** *Storage: SMART* dostaje trzecią tabelę, *Drive age and NVMe health* (cała szerokość, pod dwiema pozostałymi): *Power-on time* (żółte od 5 lat, pomarańczowe od 7 lat), *Available spare* i *Unsafe shutdowns*.
* **Bez zmiennych wartości w nazwach triggerów – teraz w całym szablonie:** pięć triggerów temperatury, które miały jeszcze wartość w nazwie (*CPU temperature is high*, *System temperature is high*, *{#COMPNAME}: Temperature is high*, *{#DRIVESLOT}: Temperature is critical*, *{#DRIVESLOT}: Temperature is high*), traci `({ITEM.VALUE1})`; aktualna temperatura jest w *Operational data* (`Current: {ITEM.LASTVALUE1}`), tak jak w triggerach wentylatorów. Wyrażenia, ważność i tagi bez zmian. Sprawdzone makrami hosta: *CPU temperature is high* (`Current: 60 °C`, zamknięty), *TVS-473: Temperature is high* (`Current: 43 °C`, brak problemu dla karty QM2, zamknięty), *HDD1: Temperature is critical* (`Current: 36 °C`), zamknięty po usunięciu makra; *HDD1: Temperature is high* (`Current: 36 °C`), zamknięty po usunięciu makra.
* **Jednostka IOPS:** *{volume}: IOPS* ma jednostkę `IOPS`, więc *Latest data*, wykresy i legenda pokazują `27 IOPS` zamiast `27` (sprawdzone: `Docker_Data (Pool 2): IOPS` = `1 IOPS`).
* **Sprawdzone i bez zmian:** *Ethernet Interface Discovery* zostaje z `^eth[0-3]$` – `eth4` jest w SNMP, ale ma stan down i prędkość 0 i nie ma gniazda w QTS (QTS pokazuje cztery adaptery, wszystkie podłączone); producenta i modelu karty sieciowej nie ma w SNMP (`ifDescr` = nazwa, `ifAlias` pusty); reguł SNMP nie przerobiono na `walk[]` (cały szablon to ok. 42 zapytania SNMP na minutę na TVS-473e).

## ✅ Co nowego w wersji 4.3.0 (względem 4.2.0)

Żaden klucz itemu, nazwa triggera ani tag z 4.2.0 się nie zmienia; import na 4.2.0 tylko dodaje elementy. Sprawdzone na TVS-473e i TS-251 (QTS 5.2).
* **Alarm dysków USB:** *USB drives changed* (Warning) – jeden problem przy każdej zmianie podłączonych dysków USB: podłączenie, odłączenie, przełożenie do innego portu albo wymiana. Nazwa zdarzenia pokazuje dyski po zmianie, np. `USB drives changed on QNAP TVS-473e: now 1 drive: port 1: Kingston DataTraveler 2.0 (C8600088614DEF606A15A200)` albo `… now 0 drives`. Każda zmiana to osobny problem, zamykany ręcznie (jak pułapki QTS).
  * nowe itemy *USB drives: Raw data* (`walk[]` tabel dysków QTS co 2 minuty, zostają tylko dyski USB), *USB drives: Connected count* i *USB drives: List*;
  * alarm przychodzi w ciągu ok. 2–3 minut; pułapek QTS poziomu Information celowo do tego nie używamy (QuLog ma tysiące wpisów Information);
  * widoczne są tylko pamięci masowe (pendrive, dysk USB) – nie klawiatura, karta sieciowa USB ani UPS.
* **Szybsze odkrywanie USB:** *External Drive Discovery (USB/eSATA)* i *USB Drive Hardware Discovery* co 15 minut (było co godzinę).
* **Dwa nowe liczniki błędów SMART (HDD):** *Reported_Uncorrect_Error* (SMART 187, krótka nazwa `Reported unc.`) i *End-to-End_Error* (184, `End-to-End`) w *SMART Error Counters Discovery*, High powyżej zera. Sprawdzone przed dodaniem: wszystkie wartości surowe na obu NAS-ach to małe liczniki (0), nie spakowane wartości Seagate.
* **Dashboard:** nowa strona *Storage: SMART* zaraz za *Storage: Physical*, z dwiema tabelami (*Top items*, jeden wiersz na item, sortowane po nazwie): *SMART error counters* (wszystkie liczniki błędów wszystkich dysków, czerwone od 1) i *Reallocated sectors and NVMe wear* (żółte od 1 realokowanego sektora; NVMe żółte od 70 %, czerwone od 80 %). Zastępują trzy kafelki *Reallocated sectors*, *SMART error counters* i *NVMe wear* ze *Storage: Physical*, które przy 19 parach dysk/licznik były nieczytelne.

## ✅ Co nowego w wersji 4.2.0 (względem 4.1.0)

Żaden klucz itemu, nazwa triggera ani tag z 4.1.0 się nie zmienił; import na 4.1.0 tylko dodaje elementy. Sprawdzone na TVS-473e (QTS 5.2).
* **Atrybuty SMART każdego dysku** z tabeli SMART QTS-MIB (`1.3.6.1.4.1.55062.1.10.3.1`). QTS pokazuje ogólny status SMART jako *Good*, dopóki dysk nie jest w złym stanie; surowe atrybuty pokazują kłopoty wcześniej. Na testowym NAS-ie jeden 7-letni dysk HDD miał 8 realokowanych sektorów, a QTS pokazywał *Good* i „nieprawidłowe sektory: 0”.
  * jeden item nadrzędny *SMART attributes: Raw data* (`walk[]`, co godzinę) i trzy zależne reguły odkrywania; wartości są wybierane po nazwie urządzenia i atrybutu, nie po indeksie wiersza, bo indeks zmienia się po dodaniu lub usunięciu dysku;
  * *Reallocated sectors* (HDD) – Warning, gdy liczba rośnie (zamykany ręcznie);
  * *Current_Pending_Sector*, *Uncorrectable_Sector_Count* (HDD), *Media and Data Integrity Errors*, *Critical Warning* (NVMe) – High, gdy powyżej zera;
  * *Percentage used* (zużycie NVMe) – Warning od `{$SMART.NVME.USED.WARN}` (80 %).
* **Brak danych z tabeli wolumenów QTS-MIB:** *{wolumen}: Status is not responding (No data)* (Average, 2 godziny). Bez niego triggery wolnego miejsca i statusu wolumenu ucichłyby, gdyby przestała odpowiadać tylko ta część agenta SNMP.
* **Brak danych z tabeli SMART:** *SMART attributes are not responding (No data)* (Average) – brak wartości przez 2 godziny albo pusta lista (`[]`, np. gdy aktualizacja QTS usunęła tabelę). Bez niego wszystkie itemy atrybutów SMART i ich triggery ucichłyby.
* **Progi temperatury dysków dla slotu:** triggery temperatury używają `{$TEMP.DISK.WARN:"{#DRIVESLOT}"}` i `{$TEMP.DISK.CRIT:"{#DRIVESLOT}"}`, więc dyski NVMe (cieplejsze) mogą mieć na hoście własne progi, np. `{$TEMP.DISK.WARN:"HDD5"}` = 65.
* **Jakość pingu:** itemy *ICMP loss* i *ICMP response time*, triggery *High ICMP ping loss* i *High ICMP ping response time* (Warning, nazwy i makra jak w szablonie Zabbix *ICMP Ping*).
* **Czas do zapełnienia:** nowe itemy obliczane *Pool {#POOLID}: Time until full* i *{volume}: Time until full* (`timeleft()` wolnego miejsca z ostatnich 7 dni, wyświetlane np. jako `18d 6h`; *Not decreasing*, gdy miejsca nie ubywa). Triggery *Will be full in less than N days* korzystają teraz z nich, pokazują `Time until full: …, Free: …` w *Operational data* i można je zamknąć ręcznie; logika alarmu i progi bez zmian.
* **Dashboard:** na *Storage: Physical* trzy nowe kafelki – *Reallocated sectors* (żółte od 1), *SMART error counters* (czerwone od 1) i *NVMe wear* (żółte od 70 %, czerwone od 80 %); na *Network & Services* wykres *ICMP response time* i kafelek *ICMP loss*; na *Storage: Logical* kafelek *Time until full* dla wszystkich pul i wolumenów (czerwone poniżej 30 dni, żółte 30–60 dni, zielone powyżej 60 dni albo *Not decreasing*).

## ✅ Co nowego w wersji 4.1.0 (względem 4.0.0)

Żaden klucz itemu, nazwa triggera ani tag z 4.0.0 się nie zmienił; import na 4.0.0 tylko dodaje elementy.
* **Trigger opóźnienia I/O wolumenu:** *{wolumen}: High I/O latency (>{$VOL.LATENCY.WARN} ms for 15m)* (Warning) dla każdego wolumenu, gdy opóźnienie przekracza próg przez 15 minut; zamyka się, gdy przez 15 minut jest poniżej 80 % progu. Nowe makro `{$VOL.LATENCY.WARN}` (50 ms) z kontekstem dla wolumenu. Wartość domyślna dobrana na podstawie 7 dni danych z testowego NAS-a: wolumeny HDD do 41 ms w sposób ciągły, pojedyncze skoki do ok. 65 ms przy nocnych kopiach, wolumeny NVMe poniżej 5 ms – w tym tygodniu ani jednego alarmu.
* **Identyfikacja dysków USB:** nowa reguła *USB Drive Hardware Discovery* z itemami *USB port N: Serial number* i *USB port N: Model* dla dysków USB (tabela dysków QTS-MIB, ID jednostki w nowym makrze `{$QNAP.DRIVE.ENC.USB}`, `^33$`). Bez alarmu SMART dla USB: QTS raportuje pendrive bez SMART jako `Abnormal`.
* ***Operational data*** (aktualna wartość w *Problems*) dodane do *Interface is down*, *High bandwidth utilization*, *Fan: Speed is too low or stopped* i *USB drive: Low free space*.
* **Sprawdzone na TS-251:** z podłączonym pełnym szablonem żaden item nie ma stanu *Not supported*. Elementy, których TS-251 nie ma (karta QM2, dysk USB), nie są tam wykrywane, więc nie były sprawdzone na tym modelu.

## ✅ Co nowego w wersji 4.0.0 (względem 3.0.0)

Wersje 3.1.0–3.4.0 były wewnętrznymi wersjami roboczymi i nie zostały opublikowane; 4.0.0 zawiera wszystkie ich zmiany. Klucze istniejących itemów bez zmian, więc historia zostaje, ale zmieniły się nazwy triggerów i część tagów – przed importem przeczytaj *Uwagi do aktualizacji*.
* **Pule pamięci** (nowa reguła *Storage Pool Discovery*, tabela pul QTS-MIB): pojemność, wolne miejsce i zajętość każdej puli z triggerami *Low* (Warning) i *Critically low* (High). Migawki i wolumeny thin korzystają z wolnego miejsca puli, więc pełna pula zatrzymuje migawki i zapis na wolumenach thin, nawet gdy wolumeny pokazują jeszcze wolne miejsce.
* **Prognoza zapełnienia:** *Will be full in less than N days* dla każdej puli i wolumenu (`timeleft()` z ostatnich 7 dni), progi `{$POOL.FULL.DAYS.WARN}` / `{$VFS.FULL.DAYS.WARN}` (30 dni) z kontekstem. Zamyka się, gdy prognoza przekroczy dwukrotność progu; wstrzymana, gdy otwarty jest *Critically low free space*.
* **Dokładne rozmiary:** wolumeny i dyski zewnętrzne USB/eSATA w bajtach z tabeli wolumenów QTS-MIB (`1.3.6.1.4.1.55062.1.10.9.1`) zamiast parsowania zaokrąglonego tekstu typu `665.64 GB`.
* **Status wolumenu:** nowy item *{volume}: Status* i trigger *Status is not Ready* (High) – np. wolumen przełączony w tryb tylko do odczytu.
* **Pamięć bez cache:** nowy item *Memory: Available* (HOST-RESOURCES-MIB `hrStorage`); *Memory utilization* liczone z szacunku jądra o dostępnej pamięci (jak w szablonach Zabbix dla Linuksa), nowy trigger *High memory utilization* powyżej `{$MEMORY.UTIL.MAX}` (90 %) przez 5 minut.
* **Interfejsy sieciowe sterowane makrami:** *High error rate* dopiero powyżej `{$NET.IF.ERRORS.WARN}` błędów/s przez 5 minut (było: każdy błąd; High → Warning, z histerezą); *Interface is down* można wyłączyć dla portu makrem `{$NET.IF.CONTROL:"eth3"}` = 0.
* **Dyski USB nie psują już odkrywania dysków:** podłączony dysk USB pojawia się w tabeli dysków QTS i powodował błąd *Physical Drive Discovery*; teraz jest odfiltrowany (`{$QNAP.DRIVE.ENC.EXCLUDE}`). Nowy item *Serial number* dla każdego dysku, żeby rozpoznać dysk przed wymianą.
* **Link „Open QTS”** w 24 triggerach (menu problemu) – `{$QNAP.WEB.SCHEME}://{HOST.CONN}:{$QNAP.WEB.PORT}/`.
* **Spójne nazwy, tagi i zależności:** każda nazwa triggera kończy się na `on {HOST.NAME}`, małe litery w środku nazw, *No SNMP data collection* (jak w szablonach Zabbix), bez zmiennych wartości w nazwach triggerów (są w operational data), triggery *No data* z tagiem `scope: availability`; testy SMB i WWW QTS zależą tylko od *Host is unavailable*, prędkość wentylatora od jego awarii, histereza temperatur dysków i obciążenia łącza.
* **Dashboard:** rząd stanu pamięci masowej (SMART, RAID, pule) na *System Overview*, lista *QTS events (SNMP traps)*, lustrzany wykres *Network Traffic*, wykres *Temperatures*, kafelki *Free Space* i *Pool Free Space*, lista *Interface Health*; kolory zgodne z progami triggerów, jedna paleta na wszystkich stronach.
* Drobne poprawki: *RAID N: Free space* domyślnie wyłączony (QTS raportuje 0), *Is global spare* odpytywany co godzinę, karty QM2 bez itemu temperatury, usunięty wykres kołowy temperatury jednego dysku, komentarze po angielsku w całym JavaScript.

## ✅ Co nowego w wersji 3.0.0 (względem 2.0.1)

* **Pułapki SNMP ze zdarzeniami QTS** z podziałem na Error (High), Warning i pozostałe (Information). Treść komunikatu QTS trafia do nazwy problemu, a moduł QTS (np. `Security Center`) do tagu `qts_module`.
* **Bez progów wpisanych na sztywno:** nowe makra `{$NET.IF.UTIL.MAX}`, `{$FAN.SPEED.MIN}`, `{$EXT.FREE.MIN}`.
* **Mniej fałszywych i zdublowanych alarmów:** RAID w stanie `Initializing` nie daje już fałszywego Critical, *Interface is down* zamyka się sam, zdublowany trigger temperatury systemu wyłączony, usunięty stale otwarty problem *External Drive Connected*.
* **Spójne nazwy i dokumentacja:** skrócone nazwy wolumenów (`QTS (Pool 1)`), tagi `component` + `scope` wszędzie, opisy EN/PL w każdym obiekcie.
* **Format eksportu Zabbix 8.0.**

Pełna lista: [CHANGELOG.md](CHANGELOG.md).

---

## ⬆️ Uwagi do aktualizacji (5.4.0 → 5.5.0)

* **Import na 5.4.0** z *Create new* i *Update existing*; zaznacz *Template dashboards*, żeby dostać nowy widget. Nic nie jest usuwane, historia zostaje.
* **Status wolumenu:** otwarty problem *Status is not Ready* wolumenu w stanie *Warning* zamyka się przy następnym odczycie statusu, a zamiast niego otwiera się *Status is Warning* (Average). Trigger zachowuje UUID, więc akcje dopasowane po nazwie muszą używać nowej nazwy *Status is critical*.
* **Itemy *Memory used*** pojawiają się przy następnym *Process Discovery*, a wartości dostają przy następnym *Processes: Memory raw data* (do 15 minut; *Execute now* na tym itemie).

## ⬆️ Uwagi do aktualizacji (5.3.0 → 5.4.0)

* **Import na 5.3.0** z *Create new* i *Update existing*; zaznacz *Template dashboards*, żeby dostać zmiany dashboardu. Nic nie jest usuwane, historia zostaje.
* **Prognoza zapełnienia:** przy domyślnym `7d` nic się nie zmienia. Makra hosta `{$VFS.FULL.DAYS.WARN:"…"}` / `{$POOL.FULL.DAYS.WARN:"…"}` zostają bez zmian. Otwarty problem *Will be full* zachowuje nazwę z chwili powstania.
* **NAS udostępniający tylko NFS v4:** *NFS service is down* może się tam teraz zgłosić (do godziny po imporcie, gdy nowy item dostanie pierwszą wartość). Ustaw na hoście `{$QNAP.NFS.CONTROL}` = 0, jeśli ten NAS nie ma być pilnowany.
* **Historia:** itemy *Running VMs* i *Running containers* zapisują teraz każdy odczyt co 5 minut (po 288 wartości dziennie).

## ⬆️ Uwagi do aktualizacji (5.2.0 → 5.3.0)

* **Import na 5.2.0** z *Create new* i *Update existing*; zaznacz *Template dashboards*, aby dostać stronę *Services*. Nic nie znika, historia zostaje.
* **Process Discovery** tworzy itemy przy następnym odczycie *Processes: Raw data* (do 5 minut; *Execute now* na tym itemie). Ustaw na hoście `{$QNAP.PROC.NAME.MATCHES}` dla usług, których używasz; nazwy są takie jak w `hrSWRunName`, obcięte do 15 znaków (sprawdź: `snmpwalk -v2c -c '<COMMUNITY>' <NAS-IP> 1.3.6.1.2.1.25.4.2.1.2`). Planowe zatrzymanie aplikacji daje *Process … is not running*; zamknij problem ręcznie.
* **Telnet, FTP i SSH:** jeśli usługa jest włączona w QTS, jej problem pojawi się w ciągu godziny po imporcie. Wyłącz usługę w QTS albo ustaw na hoście `{$QNAP.TELNET.CONTROL}`, `{$QNAP.FTP.CONTROL}` lub `{$QNAP.SSH.CONTROL}` = 0, jeśli używasz jej celowo.

## ⬆️ Uwagi do aktualizacji (5.1.0 → 5.2.0)

* **Import na 5.1.0** z *Create new* i *Update existing*; zaznacz *Template dashboards*, aby dostać stronę *UPS*. Nic nie znika, historia zostaje.
* ***SNMP requests with a wrong community*** może pojawić się zaraz po imporcie, jeśli coś już odpytuje NAS złym community. Znajdź źródło; żeby dopuścić znaną liczbę zapytań na godzinę, podnieś `{$QNAP.SNMP.BADCOMM.MAX}` na hoście.
* **Planowe zatrzymanie VM albo kontenera** daje *Number of running … decreased*; zamknij problem ręcznie.
* **Nowy walk** tabeli procesów to jeden dodatkowy walk SNMP co 5 minut (ok. 1 s na TVS-473e).

## ⬆️ Uwagi do aktualizacji (5.0.0 → 5.1.0)

* **Import na 5.0.0** z *Create new* i *Update existing*; nic nie znika, historia zostaje.
* **NAS bez UPS-a:** około 2 minut po imporcie pojawi się *UPS is not detected* (Average). Ustaw na tym hoście `{$QNAP.UPS.CONTROL}` = `0`. Itemy danych UPS-a zostaną wtedy bez wartości.
* **`{$QNAP.NFS.CONTROL}` = 0 ustawione na hoście przy 5.0.0** może zostać. Jeśli na tym NAS-ie NFS v2/v3 jest w QTS wyłączony, makro nie jest już potrzebne.
* **NAS udostępniający tylko NFS v4:** *NFS service is down* się tam nie zgłosi (patrz *Znane problemy*).
* **Itemy *Thin volume*** pojawią się przy najbliższym przebiegu *Logical Volume Discovery* (do godziny).

## ⬆️ Uwagi do aktualizacji (4.5.0 → 5.0.0)

* **Nowa nazwa szablonu – import na 4.5.0:** UUID się nie zmieniły, więc Zabbix powinien rozpoznać istniejący *SNMP QNAP TVS-473e* po UUID i zmienić mu nazwę, zachowując hosty, itemy i historię. Niesprawdzone. Dla pewności zmień nazwę szablonu ręcznie przed importem: *Data collection → Templates → SNMP QNAP TVS-473e* → *Template name* i *Visible name* = `QNAP QTS by SNMP` → *Update*; potem import z *Create new* i *Update existing*. Po imporcie sprawdź, że jest tylko jeden szablon *QNAP QTS by SNMP* i że hosty są z nim połączone.
* **Własne odwołania do starej nazwy** (np. akcje albo mapy filtrujące po nazwie szablonu, nazwa w dokumentacji) trzeba zmienić ręcznie. Wyrażenia triggerów w szablonie Zabbix zmienia sam.
* **Import na 4.5.0** z *Create new* i *Update existing*; nic nie znika, historia zostaje. Zaznacz *Template dashboards*, aby dostać nowe widgety.
* **NAS bez NFS:** 3 minuty po imporcie pojawi się *NFS service is down* (High). Ustaw na tym hoście `{$QNAP.NFS.CONTROL}` = `0`; item dalej pokazuje *Down (0)*, wyłączony jest tylko alarm.
* **Trigger swap:** `min(…,15m)` korzysta z historii, więc po obniżeniu `{$SWAP.UTIL.MAX}` problem może pojawić się od razu.
* **Nazwy zdarzeń:** problemy *Version changed* i *Firmware version has changed* otwarte przed importem zachowują stare nazwy; nowe pokazują poprzednią i nową wersję. Nazwy zdarzeń aplikacji zmieniają się przy najbliższym przebiegu *QTS Application Discovery* (do godziny).
* ***CPU model*** wypełnia pole inwentarza *Hardware* tylko przy inwentarzu hosta ustawionym na *Automatic*.

## ⬆️ Uwagi do aktualizacji (4.4.0 → 4.5.0)

* **Import na 4.4.0** z *Create new* i *Update existing*; nic nie znika, historia zostaje.
* **Aplikacje pojawiają się przy pierwszym odczycie** *QTS applications: Raw data* (do godziny; *Execute now* robi to od razu). Pierwsza wartość nie daje *Version changed*.
* **Po aktualizacji firmware QTS** spodziewaj się jednego *Firmware version has changed* i *App …: Version changed* tylko dla aplikacji, których wersja się zmieniła; zamknij je po sprawdzeniu. Na TS-251 (aktualizacja do 5.2.11.3683) QTS przeinstalował 10 aplikacji wbudowanych; dziewięć zachowało wersję (bez zdarzenia), NotificationCenter wrócił do wersji dołączonej do QTS (`1.10.0.3410` → `1.10.0.3331`, *Version changed*), a App Center zaktualizował go ponownie później (→ `1.10.0.3410`, drugie *Version changed*). Aby pominąć aplikacje, ustaw na hoście `{$QNAP.APP.NAME.NOT_MATCHES}`.
* **Problemy *Firmware version has changed*** otwarte przed importem nadal zamykają się same; nowe zostają otwarte do ręcznego zamknięcia. Jeśli akcja korzysta z ich zamknięcia, popraw akcję.
* **NAS z czekającą aktualizacją firmware:** *QTS firmware upgrade available* (Information) pojawi się przy pierwszym odczycie po imporcie.

## ⬆️ Uwagi do aktualizacji (4.3.0 → 4.4.0)

* **Import na 4.3.0** z *Create new* i *Update existing*; nic nie znika, historia zostaje. Zaznacz *Template dashboards* w *Update existing*, żeby dostać trzecią tabelę w *Storage: SMART*.
* **Problemy Information zaraz po imporcie:** każdy dysk z czasem pracy co najmniej 7 lat zgłasza *Drive power-on time is long* przy pierwszej wartości (na testowych NAS-ach: TVS-473e `sda`, `sdc`, `sdd` i TS-251 `sda`). Zostają otwarte do wymiany dysku – oznacz je Acknowledge. Żeby przesunąć próg, zmień `{$SMART.POWERON.INFO}` (sekundy; 157680000 = 5 lat, 220752000 = 7 lat, 315360000 = 10 lat) i progi tabeli *Drive age and NVMe health*.
* **Unsafe shutdowns** porównuje dwie ostatnie wartości, więc licznik, który już jest (3 na testowych NVMe), niczego nie zgłasza; zgłasza dopiero późniejszy wzrost.
* **Nazwy wentylatorów zmieniają się przy najbliższym odkrywaniu wentylatorów** (do godziny; *Execute now* na *Fans: Raw data* robi to od razu). Itemy wentylatorów zachowują ID i historię. Stare zdarzenia mają dawne nazwy. Jeśli odwołujesz się do itemów wentylatorów po nazwie (np. we własnych widgetach albo akcjach), zmień nazwy.
* **Itemy USB:** po najbliższym przebiegu obu reguł USB (do 15 minut) itemy niepodłączonych dysków zostają wyłączone. To oczekiwane; po ponownym podłączeniu dysku włączają się z powrotem.
* **Triggery szablonu** (*CPU temperature is high*, *System temperature is high*) dostają nową nazwę od razu; **triggery z odkrywania** (temperatura obudowy i dysków) przy najbliższym przebiegu *System Component Discovery* i *Physical Drive Discovery* (do godziny; *Execute now* na hoście robi to od razu). Jednostka IOPS trafia na hosta tak samo przez *Disk Performance Discovery*.
* **Stare zdarzenia mają dawne nazwy** z temperaturą w nazwie. Jeśli dopasowujesz nazwy triggerów w akcjach albo filtrach, zmień je.
* **Wykresy wentylatorów:** po zmianie nazwy prototypu wykresu wentylatora widget wykresów wentylatorów na *Hardware Health* może pokazywać stare wykresy obok nowych (np. dwa wykresy *Fan 1*), dopóki utracone stare wykresy nie zostaną usunięte (domyślnie 7 dni) – albo usuń je na hoście (*Graphs*, filtr `Fan`).

## ⬆️ Uwagi do aktualizacji (4.2.0 → 4.3.0)

* **Import na 4.2.0** z *Create new* i *Update existing*; nic w itemach i triggerach nie zmienia nazwy ani nie znika, historia zostaje. Na dashboardzie szablonu zaznacz *Template dashboards* w *Update existing*, żeby dostać nową stronę *Storage: SMART*; trzy kafelki SMART znikają ze *Storage: Physical*.
* **Brak problemu USB zaraz po imporcie:** *USB drives changed* porównuje dwie ostatnie wartości *USB drives: List*, więc działa dopiero przy pierwszej prawdziwej zmianie. Jeśli podczas importu dysk USB jest podłączony, nic się nie dzieje do jego odłączenia.
* **USB drives changed to Warning przy każdej zmianie** – podłączenie i odłączenie mają ten sam poziom. Jeśli akcja wysyła wszystkie problemy Warning, zdecyduj, czy chcesz e-maile o pendrive'ach; filtruj po nazwie triggera albo tagu `scope: audit`.
* **Nowe itemy SMART 187/184** mogą zaraz po pierwszym odczycie zgłosić *… is above zero* (High), jeśli dysk już ma takie błędy. Po imporcie sprawdź *Storage: SMART*.

## ⬆️ Uwagi do aktualizacji (4.1.0 → 4.2.0)

* **Import na 4.1.0** z *Create new* i *Update existing*; nic nie zmienia nazwy ani nie jest usuwane, historia zostaje.
* **Pierwsze wartości SMART:** *… is above zero* zadziała zaraz po pierwszym odczycie, jeśli dysk już ma sektory oczekujące albo nieczytelne. *Reallocated sector count has increased* potrzebuje dwóch wartości, więc istniejąca liczba (np. 8) nie daje alarmu – dopiero późniejszy wzrost.
* **Ustal slot dla każdego /dev/sdX** zawczasu: porównaj *Power-On_Hours* albo *Temperature* w *Latest data* z QTS *Pamięć masowa i migawki → Dyski → Informacje SMART* i zapisz mapowanie (patrz *Znane problemy*).
* **Progi temperatury NVMe:** ustaw na hoście `{$TEMP.DISK.WARN:"HDDn"}` i `{$TEMP.DISK.CRIT:"HDDn"}` dla slotów z dyskami NVMe (np. 65/75 °C dla WD Red SN700, który pracuje do 85 °C); bez nich obowiązuje ogólne 50/60 °C.
* **Triggery pingu zależą od *Host is unavailable*;** 100 % straty zgłasza tylko *Host is unavailable*.
* **Triggery prognozy zapełnienia:** po imporcie otwarte problemy *Will be full…* są liczone z nowych itemów *Time until full*; *Operational data* pokazuje prognozę i wolne miejsce, a po porządkach problem można zamknąć ręcznie (otworzy się ponownie, jeśli miejsca dalej ubywa).

## ⬆️ Uwagi do aktualizacji (4.0.0 → 4.1.0)

* **Import na 4.0.0** z *Create new* i *Update existing*; nic nie zmienia nazwy ani nie jest usuwane, historia zostaje.
* **Nowy trigger Warning** *High I/O latency* – jeśli akcja wysyła wszystkie problemy Warning, najpierw sprawdź próg na obciążonym NAS-ie (np. ustaw wyżej `{$VOL.LATENCY.WARN:"[Volume X, Pool N]"}` dla wolumenu z kopiami).
* **Nowa reguła** *USB Drive Hardware Discovery* tworzy itemy tylko, gdy podłączony jest dysk USB; itemy odłączonego dysku zostają przez 365 dni.

## ⬆️ Uwagi do aktualizacji (3.0.0 → 4.0.0)

* **Import na 3.0.0** zachowuje historię: żaden klucz istniejącego itemu się nie zmienił. Nowe itemy: pule, *Memory: Available*, *Status* wolumenu, *Serial number* dysku.
* **Zmienione nazwy triggerów** – sprawdź akcje i filtry po nazwie triggera. Problemy już otwarte zachowują stare nazwy.

  | 3.0.0 | 4.0.0 |
  |---|---|
  | *Drive Health is NOT Good* | *SMART status is not Good* |
  | *High Error Rate (Cable/Switch failure?)* | *High error rate (>… errors/s for 5m)* |
  | *SNMP Agent is unreachable* | *No SNMP data collection* |
  | *Fan N: System reports failure (Error Code: …)* | *Fan N: System reports failure* (kod w operational data) |
  | *USB Drive Error: …* | *USB drive {etykieta} (port N): Status is not Ready* |
  | *USB Drive Low Space: …* | *USB drive {etykieta} (port N): Low free space (<…%)* |
  | *SMB Service is Down*, inne nazwy | małe litery w środku, np. *SMB service is down*; wszystkie nazwy kończą się na `on {HOST.NAME}` |

* **Zmienione nazwy itemów dysków zewnętrznych:** `USB drive {etykieta} (port N): Free space / Total size / Status` (klucze bez zmian).
* **Tag `scope`:** triggery *No data* komponentów, SMART, wentylatorów i RAID zmienione z `health` na `availability` – sprawdź warunki akcji na `scope = health`.
* ***High error rate*** ma ważność Warning (było High) i zgłasza się dopiero powyżej `{$NET.IF.ERRORS.WARN}` błędów/s.
* **Wartości lekko skaczą** po pierwszym odczycie z tabeli QTS-MIB: wolumeny i dyski zewnętrzne w dokładnych bajtach zamiast zaokrąglonego `xx.xx GB` (do 0,08 % na testowym NAS-ie).
* **Memory utilization lekko rośnie:** liczone z *Memory: Available* zamiast *Memory: Free*; na testowym NAS-ie o ok. 3 punkty procentowe (55,9 % → 58,8 %).
* **Prognozy zapełnienia potrzebują historii:** *Will be full…* korzysta z ostatnich 7 dni; zaraz po aktualizacji może opierać się na mniejszej liczbie wartości.
* **Etykiety slotów dysków:** `HDD1`, `HDD2`… pochodzą ze starszej tabeli slotów NAS-MIB. Na testowym NAS-ie `HDD1`–`HDD4` = zatoki 3.5" 1–4, a `HDD5`–`HDD6` = gniazda M.2 karty QM2 (sprawdzone). Po aktualizacji porównaj *Serial number* z QTS (*Pamięć masowa i migawki → Dyski/VJBOD*).
* **Nowe elementy sprawdzone na TVS-473e** (QTS 5.2) **i na TS-251** (`snmpget` pierwszego wolumenu i puli): status i rozmiary wolumenów z QTS-MIB, *Available memory* z `hrStorage` (indeks 11). Dyski USB na QTS-MIB sprawdzone tylko na TVS-473e. Na innych modelach sprawdź je `snmpget` przed poleganiem na nich.
* **HTTPS do QTS:** ustaw na hoście `{$QNAP.WEB.SCHEME}` = `https` i `{$QNAP.WEB.PORT}` (np. `443`), inaczej *Open QTS* otworzy `http://…:8080/`.

## ⬆️ Uwagi do aktualizacji (2.x → 3.0.0)

* **Wymagany Zabbix 8.0.** Pliku nie da się zaimportować do Zabbix 7.4. Jeśli nadal używasz 7.4, zostań przy 2.0.1.
* **Historia zostaje.** Klucze itemów się nie zmieniły, więc import 3.0.0 na 2.0.1 aktualizuje istniejące itemy. Wykryte itemy dostaną nowe (skrócone) nazwy po najbliższym odkryciu.
* **Makra z kontekstem dla wolumenów** nadal używają pełnej nazwy wolumenu z QTS, np. `{$VFS.FREE.MIN.WARN:"[Volume QTS, Pool 1]"}` – ustawienia na hostach z wersji 2.x działają dalej.
* **Pułapki są opcjonalne.** Bez odbiornika pułapek (patrz niżej) trzy itemy pułapek po prostu pozostają puste; reszta działa jak wcześniej.
* **Progi zmieniane w szablonie** (`80` %, `200` RPM, `10` %) są teraz makrami – ustawiaj je na hoście zamiast edytować triggery.

---

## 📡 Pułapki SNMP (zdarzenia QTS)

QTS wysyła pułapkę SNMP (QTS-MIB, enterprise `1.3.6.1.4.1.55062`) dla każdego zdarzenia, które zapisuje w dzienniku. Szablon dzieli je według typu pułapki:

| Item | Klucz | Trigger | Ważność |
|---|---|---|---|
| `System: Last SNMP trap (Error)` | `snmptrap["55062\.1\.12\.2\.0\.4\b"]` | QNAP error | High |
| `System: Last SNMP trap (Warning)` | `snmptrap["55062\.1\.12\.2\.0\.2\b"]` | QNAP warning | Warning |
| `System: Last SNMP trap (other)` | `snmptrap.fallback` | QNAP SNMP trap (other) | Information |

Każda pułapka otwiera osobny problem (tryb *Multiple*), a problem **zamyka się ręcznie** – wpis w dzienniku QTS nie ma zdarzenia przywrócenia.

### Wymagania na serwerze lub proxy Zabbix, które monitoruje NAS (sprawdzone na Debianie 12 i 13)

1. **snmptrapd** (Debian: pakiet `snmptrapd`) z handlerem Zabbix:
   ```
   snmpTrapdAddr udp:0.0.0.0:162
   authCommunity log,execute,net <twoje_community>
   traphandle default /bin/bash /usr/local/sbin/zabbix_trap_handler.sh
   ```
   W pliku jest community, ale `snmptrapd` czyta go już jako `Debian-snmp`: ustaw `root:Debian-snmp` i `0640`. Przy `0600 root:root` nie przyjmuje żadnej pułapki (patrz *Znane problemy*).
2. **Handler** `zabbix_trap_handler.sh` z oficjalnego repozytorium [zabbix-docker](https://github.com/zabbix/zabbix-docker) (gałąź `8.0`, `templates/scripts/snmptraps/zabbix_trap_handler.sh`), z dwiema lokalnymi zmianami:
   * `ZABBIX_TRAPS_FILE` wskazuje plik **poza `/var/log/zabbix`** (np. `/var/log/zabbix-snmptraps/snmptraps.log`) – patrz *Znane problemy*;
   * rozpoznawanie adresu agenta rozszerzone o postać liczbową wypisywaną bez MIB-ów:
     ```
     if [[ "$oid" =~ (^|::)snmpTrapAddress\.0$ ]] || [[ "$oid" =~ ^\.?1\.3\.6\.1\.6\.3\.18\.1\.3\.0$ ]] || [[ "$oid" =~ ^iso\.3\.6\.1\.6\.3\.18\.1\.3\.0$ ]]; then
     ```
3. **Uprawnienia pliku pułapek:** w Debianie `snmptrapd` działa jako `Debian-snmp`. Katalog `Debian-snmp:zabbix 0750`, plik `Debian-snmp:zabbix 0640`; w logrotate `su Debian-snmp zabbix` i `create 0640 Debian-snmp zabbix`.
4. **Konfiguracja serwera/proxy Zabbix:**
   ```
   SNMPTrapperFile=/var/log/zabbix-snmptraps/snmptraps.log
   StartSNMPTrapper=1
   ```
5. **Start przy rozruchu:** w Debianie `snmptrapd.service` ma stan `static` i uruchamia go `snmptrapd.socket` dopiero przy pierwszej pułapce. Żeby proces działał od razu po starcie systemu: `sudo systemctl add-wants multi-user.target snmptrapd.service`.
6. **Firewall:** UDP 162 tylko z adresu NAS-a.
7. **QTS:** *Panel sterowania → Usługi sieciowe i plików → SNMP* – *Trap Address 1* = adres serwera/proxy, poziomy pułapek *Warning* i *Error*. QTS wysyła pułapki z tym samym community, którego używa do odpytywania. Pułapki sprawdzono na TVS-473e (QTS 5.2) i TS-251; oba używają tego samego formatu QTS-MIB.

**Test bez NAS-a** (na serwerze/proxy):
```
snmptrap -v1 -c '<twoje_community>' 127.0.0.1 1.3.6.1.4.1.55062.1.12.2 <IP_NAS> 6 2 '' 1.3.6.1.4.1.55062.1.12.1.102.0 s "[Test] Warning trap"
```
Na hoście powinien pojawić się problem *QNAP warning: [Test] Warning trap* z tagiem `qts_module: Test`.

---

## ⚙️ Makra (Macros)

Makra dla wolumenów, pul i interfejsów obsługują kontekst, więc próg dla pojedynczego wolumenu, puli lub portu ustawisz na hoście (np. `{$VFS.FREE.MIN.WARN:"[Volume QTS, Pool 1]"}`, `{$POOL.FREE.MIN.WARN:"2"}` – kontekstem puli jest jej numer z QTS).

| Makro | Wartość domyślna | Opis |
|---|---|---|
| `{$CPU.UTIL.CRIT}` | `90` | Krytyczne obciążenie CPU (%), liczone jako średnia z 10 minut. |
| `{$EXT.FREE.MIN}` | `10` | Próg małej ilości wolnego miejsca na dyskach zewnętrznych USB/eSATA (%). |
| `{$FAN.SPEED.MIN}` | `200` | Minimalna prędkość wentylatora (RPM); poniżej niej przez 15 minut wentylator jest traktowany jako zatrzymany. Kontekst dla wentylatora, np. `{$FAN.SPEED.MIN:"2"}` dla Fan 2. |
| `{$ICMP_LOSS_WARN}` | `20` | Próg ostrzeżenia o stracie pakietów ICMP (%), jako minimum z 5 minut. |
| `{$ICMP_RESPONSE_TIME_WARN}` | `0.15` | Próg ostrzeżenia o czasie odpowiedzi ICMP (s), jako średnia z 5 minut. |
| `{$MEMORY.UTIL.MAX}` | `90` | Próg wykorzystania pamięci (%) bez cache i buforów, jako minimum z 5 minut. |
| `{$NET.IF.CONTROL}` | `1` | Alarm, gdy interfejs przestaje działać: 1 = tak, 0 = nie. Kontekst dla interfejsu, np. `{$NET.IF.CONTROL:"eth3"}` = 0 dla portu celowo niepodłączonego. |
| `{$NET.IF.ERRORS.WARN}` | `2` | Próg błędów pakietów na interfejsie (błędy/s), wejście lub wyjście, jako minimum z 5 minut. Kontekst dla interfejsu. |
| `{$NET.IF.IFNAME.MATCHES}` | `^eth[0-3]$` | Wyrażenie regularne dla fizycznych interfejsów sieciowych do odkrycia. |
| `{$NET.IF.IFNAME.NOT_MATCHES}` | `(veth\|vnet\|docker\|lo\|lxc\|qvs\|dummy\|tun)` | Wyrażenie regularne wykluczające interfejsy wirtualne z odkrywania. |
| `{$NET.IF.UTIL.MAX}` | `80` | Próg wykorzystania interfejsu (%), wejście lub wyjście, jako minimum z 10 minut. |
| `{$POOL.FREE.MIN.CRIT}` | `10` | Krytycznie mało wolnego miejsca w puli pamięci (%). |
| `{$POOL.FREE.MIN.WARN}` | `20` | Mało wolnego miejsca w puli pamięci (%). |
| `{$POOL.FULL.DAYS.WARN}` | `30` | Ostrzeżenie, gdy według prognozy pula zapełni się w ciągu tylu dni (trend z okresu `{$POOL.FULL.TREND}`). Kontekst dla puli. |
| `{$POOL.FULL.TREND}` | `7d` | Okres trendu wolnego miejsca do prognozy zapełnienia puli (`timeleft`), maks. `31d` (historia *Free space*). Kontekst dla puli. |
| `{$QNAP.APP.NAME.MATCHES}` | `.*` | Wyrażenie regularne: aplikacje QTS odkrywane po nazwie (*QTS Application Discovery*). |
| `{$QNAP.APP.NAME.NOT_MATCHES}` | `CHANGE_IF_NEEDED` | Wyrażenie regularne: aplikacje QTS pomijane po nazwie, np. `^(ClamAV\|MalwareRemover)$`. |
| `{$QNAP.DRIVE.ENC.EXCLUDE}` | `^33$` | Wyrażenie regularne ID jednostek QNAP pomijanych przez *Physical Drive Discovery* (33 = USB w QTS 5.2). |
| `{$QNAP.DRIVE.ENC.USB}` | `^33$` | Wyrażenie regularne ID jednostek QNAP traktowanych jako USB przez *USB Drive Hardware Discovery* (33 = USB w QTS 5.2). |
| `{$QNAP.FTP.CONTROL}` | `1` | Alarm, gdy w QTS jest włączony FTP bez szyfrowania albo anonimowy FTP (tylko przy włączonym FTP): 1 = tak, 0 = nie. Ustaw 0 na hoście, jeśli jest używany celowo. |
| `{$QNAP.NFS.CONTROL}` | `1` | Alarm, gdy usługa NFS (port TCP 2049) nie działa, a QTS podaje, że NFS v2/v3 albo NFS v4 jest włączony: 1 = tak, 0 = nie. NAS z wyłączonymi oboma nie wymaga zmiany. |
| `{$QNAP.PROC.NAME.MATCHES}` | `^(RTRR\|dataBackupd\|qsyncsrvd\|mysqld\|smbd\|upsd\|Plex Media Serv)$` | Wyrażenie regularne: nazwy monitorowanych procesów QTS (*Process Discovery*), jak w `hrSWRunName`, maks. 15 znaków. |
| `{$QNAP.PROC.NAME.NOT_MATCHES}` | `CHANGE_IF_NEEDED` | Wyrażenie regularne: pomijane nazwy procesów QTS. |
| `{$QNAP.SNMP.BADCOMM.MAX}` | `0` | Liczba zapytań SNMP ze złym community w ciągu godziny (*SNMP: Requests with wrong community per hour*), powyżej której powstaje *SNMP requests with a wrong community*. |
| `{$QNAP.SSH.CONTROL}` | `1` | Alarm, gdy SSH jest włączony w QTS: 1 = tak, 0 = nie. Ustaw 0 na hoście, jeśli SSH jest używany celowo. |
| `{$QNAP.TELNET.CONTROL}` | `1` | Alarm, gdy Telnet jest włączony w QTS: 1 = tak, 0 = nie. |
| `{$QNAP.UPS.CONTROL}` | `1` | Alarm, gdy NAS nie wykrywa swojego UPS-a: 1 = tak, 0 = nie. Ustaw 0 na hostach bez UPS-a. |
| `{$QNAP.UPS.LOAD.MAX}` | `80` | Obciążenie UPS-a (%), które musi być przekroczone przez 15 minut, żeby pojawił się *High UPS load*; wysokie obciążenie skraca czas pracy na baterii. |
| `{$QNAP.WEB.PORT}` | `8080` | Port TCP interfejsu WWW QTS, używany do sprawdzenia usługi i w linku *Open QTS*. |
| `{$QNAP.WEB.SCHEME}` | `http` | Protokół interfejsu WWW QTS (`http` albo `https`), używany w linku *Open QTS*. |
| `{$SMART.NVME.SPARE.WARN}` | `50` | Zapas komórek NVMe (%), poniżej którego powstaje *NVMe available spare is low* (Warning). |
| `{$SMART.NVME.USED.WARN}` | `80` | Próg ostrzeżenia o zużyciu dysku NVMe (%, SMART *Percentage Used*). |
| `{$SMART.POWERON.INFO}` | `220752000` | Czas pracy dysku (sekundy), od którego powstaje *Drive power-on time is long* (Information); 220752000 s = 7 lat. |
| `{$SWAP.UTIL.MAX}` | `50` | Próg wykorzystania swap (%), jako minimum z 15 minut. |
| `{$TEMP.CPU.CRIT}` | `85` | Krytyczna temperatura CPU (°C). |
| `{$TEMP.DISK.CRIT}` | `60` | Krytyczna temperatura dysku (°C). Kontekst dla slotu, np. `{$TEMP.DISK.CRIT:"HDD5"}`. |
| `{$TEMP.DISK.WARN}` | `50` | Ostrzegawcza temperatura dysku (°C). Kontekst dla slotu, np. `{$TEMP.DISK.WARN:"HDD5"}`. |
| `{$TEMP.SYSTEM.CRIT}` | `65` | Krytyczna temperatura systemu (płyty głównej) (°C). |
| `{$VFS.FREE.MIN.CRIT}` | `10` | Krytycznie mało wolnego miejsca na wolumenie (%). |
| `{$VFS.FREE.MIN.WARN}` | `20` | Mało wolnego miejsca na wolumenie (%). |
| `{$VFS.FULL.DAYS.WARN}` | `30` | Ostrzeżenie, gdy według prognozy wolumen zapełni się w ciągu tylu dni (trend z okresu `{$VFS.FULL.TREND}`). Kontekst dla wolumenu. |
| `{$VFS.FULL.TREND}` | `7d` | Okres trendu wolnego miejsca do prognozy zapełnienia wolumenu (`timeleft`), maks. `31d` (historia *Free space*). Kontekst dla wolumenu. |
| `{$VOL.LATENCY.WARN}` | `50` | Próg opóźnienia I/O wolumenu (ms), który musi być przekroczony przez 15 minut. Kontekst dla wolumenu, np. `{$VOL.LATENCY.WARN:"[Volume Docker_Data, Pool 2]"}`. |

**Community SNMP:** nie trzymaj go w szablonie. W interfejsie SNMP hosta ustaw community na `{$SNMP_COMMUNITY}`, a makro zdefiniuj na hoście jako *Secret text*. Nie używaj `public`.

---

## 🔍 Reguły Low-Level Discovery (LLD)

* **Ethernet Interface Discovery**: ruch In/Out, prędkość (`ifHighSpeed`), błędy, odrzucenia i stan operacyjny (interfejsy wirtualne odfiltrowane); próg błędów i *Interface is down* sterowane makrami dla każdego portu.
* **System Component Discovery**: temperatury jednostki głównej i jednostek rozszerzających. *Override LLD nie tworzy itemu ani triggerów temperatury dla kart QM2 PCIe (raportują `-100`).*
* **CPU Core Discovery**: wykorzystanie każdego rdzenia procesora, co 5 minut. QTS liczy je inaczej niż *CPU usage* (patrz *Znane problemy*); służy do wypatrzenia jednego stale zajętego rdzenia.
* **Disk Performance Discovery**: IOPS (jednostka `IOPS`) i opóźnienie dla każdego wolumenu logicznego; trigger *High I/O latency* (`{$VOL.LATENCY.WARN}`, 15 minut).
* **Physical Drive Discovery**: temperatury, pojemność, kody i statusy SMART, numer seryjny dysków wewnętrznych (HDD/SSD, NVMe na kartach QM2); dyski USB są pomijane (`{$QNAP.DRIVE.ENC.EXCLUDE}`), więc nie mają itemu numeru seryjnego; triggery temperatur z histerezą 5 °C.
* **External Drive Discovery (USB/eSATA)**: status, rozmiar i wolne miejsce w dokładnych bajtach (tabela wolumenów QTS-MIB, ten sam indeks co starsza tabela – sprawdzone z dyskiem USB); nazwy pokazują etykietę wolumenu i port USB, np. `USB drive BACKUP (port 4): Free space`. Co 15 minut; itemy wyjętego dysku są od razu wyłączane, a po jego powrocie włączane z powrotem.
* **USB Drive Hardware Discovery**: numer seryjny i model dysków USB (tabela dysków QTS-MIB), nazwane według portu USB, np. `USB port 4: Serial number`; bez triggerów (alarm USB to *USB drives changed*). Co 15 minut; itemy wyjętego dysku są od razu wyłączane, a po jego powrocie włączane z powrotem.
* **SMART Reallocated Sectors / Error Counters / NVMe Wear Discovery** (zależne od *SMART attributes: Raw data*): realokowane sektory, sektory oczekujące i nieczytelne, zgłoszone błędy nienaprawialne (187) i błędy end-to-end (184), błędy nośnika NVMe, ostrzeżenie krytyczne i zużycie dla każdego dysku, nazwane według urządzenia Linux (`/dev/sda: Reallocated sectors`). Liczniki błędów mają krótką nazwę atrybutu: `/dev/sda Pending: Current_Pending_Sector`, `/dev/nvme0n1 Critical warn: Critial Warning`.
* **SMART Power-On Hours Discovery** (zależna): czas pracy każdego dysku w sekundach (`/dev/sda: Power-on time`, pokazywany jako `7y 0m 21d`); spakowane wartości Seagate są rozpakowywane.
* **SMART NVMe Health Discovery** (zależna): *Available spare* (%) i *Unsafe shutdowns* dla każdego dysku NVMe.
* **Fan Discovery** (zależna od *Fans: Raw data*): prędkość (RPM) i status kontrolera wentylatorów NAS-a, kart QM2 i jednostek rozszerzających, nazwane modelem obudowy, np. `Fan 2 (QM2-2P-244A): Speed`.
* **Storage Pool Discovery**: pojemność, wolne miejsce, zajętość i status (*Ready*, *Warning*, *Not ready*, *Error*) każdej puli pamięci (QTS-MIB), triggery statusu i małej ilości wolnego miejsca, prognoza zapełnienia i *Time until full*.
* **RAID Group Discovery**: status macierzy (stany QTS zamienione na kody liczbowe), pojemność i postęp odbudowy. *Free space* domyślnie wyłączony (QTS raportuje 0).
* **Logical Volume Discovery**: wolne miejsce, rozmiar całkowity (dokładne bajty z tabeli wolumenów QTS-MIB `1.3.6.1.4.1.55062.1.10.9.1`; nazwy ze starszej tabeli, ten sam indeks – sprawdzone na 17 wolumenach) i zajętość, status wolumenu (*Status is critical*, High; *Status is Warning*, Average), triggery małej ilości wolnego miejsca i prognoza zapełnienia; *Thin volume* (QTS-MIB kolumna 7: *Yes (thin)* / *No (thick or static)*, od 5.1.0).
* **QTS Application Discovery** (zależna od *QTS applications: Raw data*, co godzinę): zainstalowana wersja każdej aplikacji QTS, np. `App QVPN: Version`, i *Version changed* (Information, zamykany ręcznie). Filtr po nazwie: `{$QNAP.APP.NAME.MATCHES}` / `{$QNAP.APP.NAME.NOT_MATCHES}`. Itemy odinstalowanej aplikacji są od razu wyłączane i usuwane po 30 dniach.
* **Process Discovery** (zależna od *Processes: Raw data*, co 5 minut): liczba uruchomionych procesów dla każdego procesu QTS, którego nazwa pasuje do `{$QNAP.PROC.NAME.MATCHES}`, np. `smbd: Running instances`, i *Process … is not running* (Average, zamykany ręcznie); od 5.5.0 także *{proces}: Memory used* (łączna pamięć jego procesów, z *Processes: Memory raw data*, co 15 minut). Odkrywane są tylko działające procesy; zatrzymany proces nie jest wyłączany, więc jego item dostaje 0; itemy są usuwane 7 dni po zatrzymaniu procesu.

---

## 🚨 Triggery

Wszystkie nazwy triggerów kończą się na `on {HOST.NAME}` (pominięte poniżej). `{volume}` to skrócona nazwa wolumenu, np. `QTS (Pool 1)`. *Open QTS* = link do interfejsu WWW QTS w menu problemu. Triggery *No data* zależą od *Host is unavailable* i *No SNMP data collection*; *Low free space* i *Will be full* zależą od *Critically low free space* tej samej puli lub wolumenu; *Temperature is high* dysku zależy od *Temperature is critical*. Żadna nazwa triggera nie zawiera zmiennej wartości; wartości są w *Operational data*.

| Źródło | Trigger | Ważność | `scope` | Open QTS | Uwagi |
|---|---|---|---|---|---|
| Template | `Host is unavailable` | Disaster | availability |  |  |
| Template | `High ICMP ping loss` | Warning | performance |  |  |
| Template | `High ICMP ping response time` | Warning | performance |  |  |
| Template | `SMB service is down` | High | availability |  |  |
| Template | `NFS service is down` | High | availability |  | tylko gdy QTS podaje włączony NFS v2/v3 albo NFS v4; wyłączany `{$QNAP.NFS.CONTROL}` = 0 |
| Template | `UPS is not detected` | Average | availability |  | wyłączany `{$QNAP.UPS.CONTROL}` = 0; zależy od *No SNMP data collection* |
| Template | `UPS battery charge is below the warning level` | High | capacity |  | zależy od *UPS is not detected*; niesprawdzony przy pracy na baterii |
| Template | `High UPS load (>{$QNAP.UPS.LOAD.MAX}% for 15m)` | Warning | performance |  | zależy od *UPS is not detected* |
| Template | `SNMP requests with a wrong community` | Warning | security |  | *Requests with wrong community per hour* > `{$QNAP.SNMP.BADCOMM.MAX}` |
| Template | `Telnet is enabled` | High | security |  | wyłączany `{$QNAP.TELNET.CONTROL}` = 0 |
| Template | `FTP without encryption is enabled` | Warning | security |  | tylko przy włączonym FTP; wyłączany `{$QNAP.FTP.CONTROL}` = 0 |
| Template | `Anonymous FTP access is enabled` | High | security |  | tylko przy włączonym FTP; wyłączany `{$QNAP.FTP.CONTROL}` = 0 |
| Template | `SSH is enabled` | Warning | security |  | wyłączany `{$QNAP.SSH.CONTROL}` = 0 |
| Template | `Number of running VMs decreased` | Warning | availability |  | jeden problem na zmianę, zamykany ręcznie; poprzednia → obecna liczba w nazwie zdarzenia |
| Template | `Number of running containers decreased` | Warning | availability |  | jeden problem na zmianę, zamykany ręcznie; poprzednia → obecna liczba w nazwie zdarzenia |
| Template | `QTS web interface is down` | Average | availability |  |  |
| Template | `CPU usage data is not responding (No data)` | Average | availability |  |  |
| Template | `High CPU utilization for 10 minutes` | Warning | performance |  |  |
| Template | `QNAP SNMP trap (other)` | Information | health | ✓ |  |
| Template | `QNAP warning` | Warning | health | ✓ |  |
| Template | `QNAP error` | High | health | ✓ |  |
| Template | `CPU temperature is high` | Warning | health | ✓ |  |
| Template | `CPU temperature sensor is not responding (No data)` | Average | availability |  |  |
| Template | `Firmware version has changed` | Information | audit | ✓ | jeden problem na zmianę, zamykany ręcznie; poprzednia → nowa wersja w nazwie zdarzenia |
| Template | `QTS firmware upgrade available` | Information | audit | ✓ | zamyka się po aktualizacji |
| Template | `System temperature is high` | Warning | health |  | wyłączony |
| Template | `System temperature sensor is not responding (No data)` | Average | availability |  |  |
| Template | `System has been restarted` | Warning | availability | ✓ |  |
| Template | `Memory metrics are not responding (No data)` | Average | availability |  |  |
| Template | `High memory utilization (>{$MEMORY.UTIL.MAX}% for 5m)` | Average | performance | ✓ |  |
| Template | `High swap utilization (>{$SWAP.UTIL.MAX}% for 15m)` | Warning | performance | ✓ |  |
| Template | `No SNMP data collection` | Average | availability |  |  |
| Template | `SMART attributes are not responding (No data)` | Average | availability |  |  |
| Template | `USB drives changed` | Warning | audit | ✓ | jeden problem na zmianę, zamykany ręcznie |
| Ethernet Interface | `{#IFNAME}: Interface speed changed` | Information | performance |  |  |
| Ethernet Interface | `{#IFNAME}: Interface is down` | High | availability |  |  |
| Ethernet Interface | `{#IFNAME}: High bandwidth utilization (>{$NET.IF.UTIL.MAX}%)` | Warning | performance |  |  |
| Ethernet Interface | `{#IFNAME}: High error rate (>{$NET.IF.ERRORS.WARN:"{#IFNAME}"} errors/s for 5m)` | Warning | health |  |  |
| System Component | `{#COMPNAME}: Temperature is high` | Warning | health | ✓ |  |
| System Component | `{#COMPNAME}: Temperature sensor is not responding (No data)` | Average | availability |  |  |
| Physical Drive | `{#DRIVESLOT}: SMART status is not Good` | High | health | ✓ |  |
| Physical Drive | `{#DRIVESLOT}: SMART status is not responding (No data)` | Average | availability |  |  |
| Physical Drive | `{#DRIVESLOT}: Temperature is critical` | High | health | ✓ |  |
| Physical Drive | `{#DRIVESLOT}: Temperature is high` | Warning | health | ✓ |  |
| Physical Drive | `{#DRIVESLOT}: Temperature sensor is not responding (No data)` | Average | availability |  |  |
| SMART | `{#SMARTDEV}: Reallocated sector count has increased` | Warning | health | ✓ | manual close |
| SMART | `{#SMARTDEV}: {#SMARTATTR} is above zero` | High | health | ✓ |  |
| SMART | `{#SMARTDEV}: NVMe wear is high (>={$SMART.NVME.USED.WARN}%)` | Warning | health | ✓ |  |
| SMART | `{#SMARTDEV}: Drive power-on time is long` | Information | health | ✓ | otwarty do wymiany dysku; Acknowledge |
| SMART | `{#SMARTDEV}: NVMe available spare is low` | Warning | health | ✓ |  |
| SMART | `{#SMARTDEV}: NVMe unsafe shutdown detected` | Warning | health | ✓ | jeden problem na wzrost, ręczne zamykanie |
| External Drive | `USB drive {#EXTLABEL} (port N): Connected` | Information | availability |  | nieodkrywany |
| External Drive | `USB drive {#EXTLABEL} (port N): Status is not Ready` | High | health | ✓ |  |
| External Drive | `USB drive {#EXTLABEL} (port N): Low free space (<{$EXT.FREE.MIN}%)` | Average | capacity | ✓ |  |
| Fan | `Fan {#FANID} ({#FANENC}): Speed is too low or stopped` | High | health | ✓ | poniżej progu przez 15 minut |
| Fan | `Fan {#FANID} ({#FANENC}): Speed sensor is not responding (No data)` | Average | availability |  |  |
| Fan | `Fan {#FANID} ({#FANENC}): System reports failure` | High | health | ✓ |  |
| Storage Pool | `Pool {#POOLID}: Will be full in less than {$POOL.FULL.DAYS.WARN:"{#POOLID}"} days` | Warning | capacity | ✓ | manual close |
| Storage Pool | `Pool {#POOLID}: Critically low free space` | High | capacity | ✓ |  |
| Storage Pool | `Pool {#POOLID}: Low free space` | Warning | capacity | ✓ |  |
| Storage Pool | `Pool {#POOLID}: Status is Warning` | Warning | health | ✓ |  |
| Storage Pool | `Pool {#POOLID}: Status is critical (Not ready/Error)` | High | health | ✓ | także nieznane kody powyżej 0 |
| Storage Pool | `Pool {#POOLID}: Status is not responding (No data)` | Average | availability |  |  |
| RAID Group | `RAID {#RAIDID}: Maintenance or synchronization in progress` | Warning | health | ✓ |  |
| RAID Group | `RAID {#RAIDID}: Status is critical (Degraded/Failed)` | High | health | ✓ |  |
| RAID Group | `RAID {#RAIDID}: Status is not responding (No data)` | Average | availability |  |  |
| Logical Volume | `{volume}: Will be full in less than {$VFS.FULL.DAYS.WARN:"{#VOLUMENAME}"} days` | Warning | capacity | ✓ | manual close |
| Logical Volume | `{volume}: Status is critical` | High | health | ✓ |  |
| Logical Volume | `{volume}: Status is Warning` | Average | health | ✓ |  |
| Logical Volume | `{volume}: Status is not responding (No data)` | Average | availability |  |  |
| Logical Volume | `{volume}: Critically low free space` | High | capacity | ✓ |  |
| Logical Volume | `{volume}: Low free space` | Warning | capacity | ✓ |  |
| QTS Application | `App {#APPNAME}: Version changed` | Information | audit | ✓ | jeden problem na zmianę, zamykany ręcznie; poprzednia → nowa wersja w nazwie zdarzenia |
| Process | `Process {#PROCNAME} is not running` | Average | availability |  | zamykany ręcznie; zależy od *No SNMP data collection* |
| Disk Performance | `{volume}: High I/O latency (>{$VOL.LATENCY.WARN:"{#VOLNAME}"} ms for 15m)` | Warning | performance | ✓ |  |

---

## 📊 Dashboard

Wbudowany, wielostronicowy dashboard (pokaz slajdów można włączyć ręcznie):
* **System Overview:** model, czas pracy, firmware, dostępność Ping/SNMP; wskaźniki CPU, temperatury CPU i systemu, pamięci; rząd stanu pamięci masowej (SMART dysków, grupy RAID, zajętość pul); *Active Alerts* i *QTS events (SNMP traps)* z tagiem `qts_module`; *CPU model* w górnym rzędzie; *Firmware upgrade*, wskaźnik *Swap* i *QTS applications* (zainstalowane wersje).
* **Storage: Physical:** statusy SMART na kafelkach Honeycomb (wszystkie dyski, także M.2 na kartach QM2), wykres temperatur dysków z liniami progów, najgorętsze dyski.
* **Storage: SMART:** trzy tabele, jeden wiersz na urządzenie `/dev` i atrybut: *SMART error counters* (czerwone od 1), *Reallocated sectors and NVMe wear* (żółte od 1 realokowanego sektora; NVMe żółte od 70 %, czerwone od 80 %) i *Drive age and NVMe health* (czas pracy żółty od 5 lat, pomarańczowy od 7 lat; zapas komórek; nieczyste wyłączenia).
* **Storage: Logical:** status grup RAID i zajętość wolumenów i pul, wolne miejsce każdej puli i każdego wolumenu, wykresy IOPS i opóźnienia, czas do zapełnienia każdej puli i każdego wolumenu; kafelki *Pool status*.
* **Network & Services:** status interfejsów, lustrzany wykres ruchu (przychodzący nad zerem, wychodzący pod zerem), *Interface Health* (prędkość i błędy każdego portu; żółty przy każdym błędzie, czerwony od 2 błędów/s), dostępność SMB, WWW QTS i NFS, wykres czasu odpowiedzi pingu i strata pakietów.
* **Hardware Health:** temperatura CPU i systemu w czasie, obciążenie rdzeni, status i prędkość wentylatorów.
* **UPS:** model, połączenie, status, data produkcji, typ baterii i próg ostrzeżenia; wskaźniki naładowania baterii i obciążenia; wykres naładowania i obciążenia z zaznaczonymi problemami UPS; problemy UPS (tag `component: power`).
* **Services:** kafelki uruchomionych VM i kontenerów, zapytań ze złym community w ostatniej godzinie; Telnetu, SSH, FTP, FTP bez TLS, NFS v2/v3 i NFS v4; honeycomb *Processes* (czerwony przy 0); wykresy VM i kontenerów oraz zapytań ze złym community; *Service problems* (tag `scope: security` albo `component: application`); *Memory of applications* (pamięć odkrytych procesów).

---

## ⚙️ Instalacja i dobre praktyki

1. Pobierz plik `QNAP QTS by SNMP.yaml`.
2. W Zabbix 8.0 przejdź do **Data collection → Templates → Import**.
3. Powiąż szablon z hostem QNAP; w QTS włącz SNMPv2c i użyj własnego community (makro hosta `{$SNMP_COMMUNITY}`, *Secret text*).
4. **KRYTYCZNE:** w interfejsie SNMP hosta **odznacz `Use bulk requests`**. Demon SNMP w QTS odrzuca zapytania zbiorcze pod dużym obciążeniem I/O, co daje fałszywe problemy `[no data]`.
5. Ustaw `Timeout` na serwerze/proxy Zabbix na co najmniej `10s`.
6. Opcjonalnie: skonfiguruj odbiornik pułapek (sekcja *Pułapki SNMP*).

---

## ⚠️ Znane problemy

| Objaw | Przyczyna | Obejście |
|---|---|---|
| QTS raportuje dysk NVMe na karcie QM2 jako SAS | Tak QTS raportuje go przez SNMP | Obsłużone: *Drive type* zamienia SAS na NVMe (sprawdzone na WD Red SN700 w QM2-2P-244A). Skutek uboczny: prawdziwy dysk SAS też byłby pokazany jako NVMe |
| Pułapki nigdy nie trafiają do pliku, w `journalctl -u snmptrapd` jest *Permission denied* | W Debianie `snmptrapd` działa jako `Debian-snmp`, nie jako root | Właściciel `Debian-snmp:zabbix` pliku pułapek i jego katalogu (patrz *Wymagania*, punkt 3) |
| `snmptrapd` jest `active`, ale w dzienniku jest *no access control information configured … will NOT accept any incoming notifications* | `snmptrapd` nie może odczytać `snmptrapd.conf` (np. `0600 root:root`), więc nie widzi `authCommunity` | `root:Debian-snmp`, `0640` dla `snmptrapd.conf`, restart `snmptrapd` i kontrola dziennika |
| Po restarcie serwera/proxy proces `snmptrapd` nie działa | `snmptrapd.service` ma stan `static`; `snmptrapd.socket` uruchamia go dopiero przy pierwszej pułapce | `sudo systemctl add-wants multi-user.target snmptrapd.service` |
| Pułapki przestają dochodzić po aktualizacji pakietu Zabbix | Skrypt poinstalacyjny pakietu Zabbix przy każdej instalacji i aktualizacji wykonuje `chown -R zabbix:zabbix /var/log/zabbix`, więc `snmptrapd` (`Debian-snmp`) traci prawo zapisu do pliku pułapek | Trzymaj plik pułapek poza `/var/log/zabbix` (np. `/var/log/zabbix-snmptraps/`) |
| Pułapka pojawia się tylko jako `ZBXTRAP 127.0.0.1` / niedopasowana | Handler nie rozpoznaje `iso.3.6.1.6.3.18.1.3.0`, gdy MIB-y nie są wczytane | Użyj rozszerzonego wyrażenia regularnego z sekcji *Pułapki SNMP* |
| `\"` w nazwach problemów | `snmptrapd` poprzedza cudzysłowy w komunikatach QTS ukośnikiem | Kosmetyczne |
| `snmpwalk`/`snmpget` zwraca *Timeout* | Złe community albo wyłączone SNMP w QTS | Porównaj community w QTS z makrem `{$SNMP_COMMUNITY}` na hoście |
| *RAID N: Free space* pokazuje 0 B | QTS raportuje wolne miejsce grupy RAID, która jest w całości oddana puli | Domyślnie wyłączony od 4.0.0; używaj *Pool N: Free space* |
| *Storage Pool Discovery* nic nie wykrywa albo itemy są *Not supported* | Dotąd niespotykane: tabela pul QTS-MIB odpowiada na TVS-473e (QTS 5.2) i TS-251. Starsza wersja QTS może jej nie mieć | Sprawdź `snmpwalk -v2c -c '<COMMUNITY>' <IP-NAS> 1.3.6.1.4.1.55062.1.10.7.1.2` – musi pokazać pule. Jeśli nie, wyłącz regułę na tym hoście |
| Wolne miejsce puli różni się od wolnego miejsca wolumenu | Pula obejmuje wolumeny, migawki i rezerwę – to dwa różne pomiary | Normalne |
| Kolory dashboardu nie uwzględniają progu zmienionego na hoście (np. `{$TEMP.CPU.CRIT}`) | Progi w widgetach dashboardu są liczbami, nie makrami | Popraw też progi widgetów w dashboardzie szablonu |
| *Will be full in less than N days* nie zgłasza się zaraz po podłączeniu albo zgłasza się po jednorazowym dużym kopiowaniu | `timeleft()` ekstrapoluje trend wolnego miejsca z okresu `{$VFS.FULL.TREND}` / `{$POOL.FULL.TREND}` (domyślnie 7 dni) | Normalne; zamyka się sam, gdy prognoza przekroczy dwukrotność progu, co po jednorazowym kopiowaniu albo porządkach może potrwać tyle, ile okres trendu (stare wartości muszą wypaść z okna); po porządkach możesz go zamknąć ręcznie. *Time until full* pokazuje aktualną prognozę |
| *Open QTS* otwiera zły adres | Link używa `{HOST.CONN}` (adres interfejsu SNMP hosta), `{$QNAP.WEB.SCHEME}` i `{$QNAP.WEB.PORT}` | Ustaw oba makra na hoście; interfejs SNMP musi mieć adres, pod którym QTS jest osiągalny z przeglądarki |
| *Status is critical* zgłasza się przy krótkiej operacji (np. sprawdzanie wolumenu) | Dotąd zaobserwowano `Ready` i `Warning` (obsługiwany przez *Status is Warning*); innych tekstów statusu QTS nie znamy, więc każdy inny tekst otwiera problem | Jeśli to oczekiwane, zamknij ręcznie; zgłoś tekst statusu, żeby go obsłużyć |
| *Memory: Available* ma stan *Not supported* albo pokazuje złą wartość | Dotąd niespotykane: indeks 11 w `hrStorage` to *Available memory* na TVS-473e (QTS 5.2) i TS-251. Inna wersja QTS lub inny model może nie mieć tego wpisu albo mieć go pod innym indeksem | Sprawdź `snmpget -v2c -c '<COMMUNITY>' <IP-NAS> 1.3.6.1.2.1.25.2.3.1.3.11` – odpowiedź musi brzmieć `"Available memory"`. Jeśli nie, wyłącz na tym hoście *Memory: Available*, *Memory utilization* i *High memory utilization* |
| *Physical Drive Discovery* pokazuje *item prototype with the same key already exists*, gdy podłączony jest dysk USB | 3.x: dysk USB pojawia się w tabeli dysków QTS bez etykiety slotu | Naprawione w 4.0.0 filtrem `{$QNAP.DRIVE.ENC.EXCLUDE}` (`^33$`, jednostka USB w QTS 5.2). Jeśli jednostka USB ma inne ID (QTS-MIB `1.3.6.1.4.1.55062.1.10.34`), zmień makro na hoście |
| Dyski na karcie QM2 mają nazwy `HDD5`, `HDD6`; SSD włożony do wewnętrznego gniazda M.2 może przesunąć etykiety | Etykiety slotów pochodzą ze starszej tabeli slotów NAS-MIB, łączonej z tabelą dysków po indeksie | Po każdej zmianie dysków porównaj *Serial number* z QTS (*Pamięć masowa i migawki → Dyski/VJBOD*) |
| Po odłączeniu dysku USB jego itemy mają stan *Not supported* (*No Such Instance currently exists at this OID*) | Wolumen znika z tabel SNMP; zaobserwowane | Oczekiwane. Od 4.4.0 najbliższy przebieg *External Drive Discovery* i *USB Drive Hardware Discovery* (do 15 minut) wyłącza itemy (*Disable lost resources* = *Immediately*) i trzyma je przez 365 dni, więc historia zostaje; do tego czasu są na liście *Not supported*. Po ponownym podłączeniu Zabbix włącza te same itemy z powrotem; do następnego odczytu mogą pokazywać *Not supported* z ostatniego sprawdzenia przed wyłączeniem (*Execute now* to usuwa) – sprawdzone. Po ponownym podłączeniu tego samego dysku – do tego samego portu i do innego portu (przedni port 1 i z powrotem tylny port 4) – QTS nadał mu ten sam indeks SNMP: te same itemy (te same ID) zbierały dalej, z ciągłą historią, a Zabbix tylko zmienił w nich nazwę portu. Przy kilku dyskach USB naraz indeks może być inny; nie sprawdzano |
| Nazwa dysku USB pokazuje `()` albo pustą etykietę | Wolumen nie ma etykiety (QTS-MIB kolumna 8) albo nazwa QTS nie ma części `Drive: '…'` | Kosmetyczne; klucze itemów używają indeksu SNMP |
| Etykieta *USB port N* nie odpowiada fizycznemu portowi | Numer portu to kolumna slotu tabeli dysków QTS-MIB; sprawdzone na TVS-473e: slot 1 = przedni port USB, sloty 3 i 4 = tylne porty USB; ten sam pendrive miał w obu portach ten sam numer seryjny | Pozostałych portów nie sprawdzano – porównaj z QTS *Urządzenia zewnętrzne*; dysk i tak rozpoznasz po numerze seryjnym |
| *High I/O latency* odpala się na obciążonym wolumenie | Domyślne 50 ms pochodzi z jednego tygodnia na jednym NAS-ie; scrubbing RAID albo długa kopia może trzymać opóźnienie HDD wyżej | Podnieś na hoście `{$VOL.LATENCY.WARN:"[Volume X, Pool N]"}` dla tego wolumenu |
| Itemy SMART mają nazwy `/dev/sda`, `/dev/sdb`… zamiast slotów | Tabela SMART QTS-MIB podaje tylko nazwę urządzenia Linux; kolejność nie odpowiada slotom (testowy NAS: `sdc` = HDD1, `sdd` = HDD2, `sda` = HDD3, `sdb` = HDD4) i może się zmienić po wymianie dysku | Ustal mapowanie raz, porównując *Power-On_Hours* albo *Temperature* z QTS *Pamięć masowa i migawki → Dyski → Informacje SMART*, i ponownie po każdej wymianie dysku |
| Wiele surowych wartości SMART Seagate jest ogromnych (np. *Command_Timeout* 4295032834, *Seek_Error_Rate* w miliardach) | Seagate pakuje kilka liczników w jedną wartość surową | Szablon ich nie używa – wykrywa tylko sektory realokowane, oczekujące i nieczytelne, zgłoszone błędy nienaprawialne (187), błędy end-to-end (184) i liczniki błędów NVMe; 187 i 184 sprawdzone jako zwykłe liczniki na obu testowych NAS-ach |
| Na innym dysku albo innej wersji QTS brakuje atrybutu SMART | Nazwy atrybutów różnią się między producentami i wersjami QTS (QTS 5.2 używa *Retired_Block_Count* i literówki *Critial Warning*) | Filtry przyjmują też *Reallocated_Sector_Ct*, *Offline_Uncorrectable* i *Critical Warning*; nazwy na swoim NAS-ie sprawdzisz w *SMART attributes: Raw data* (Test) |
| *Status is not responding (No data)* wolumenu potrzebuje 2 godzin | Item statusu wolumenu odrzuca niezmienione wartości z heartbeatem 1h; krótsze okno dawałoby fałszywe problemy | Oczekiwane |
| Tabela *Reallocated sectors and NVMe wear* nie zmienia koloru po zmianie `{$SMART.NVME.USED.WARN}` | Progi widgetu są wpisane jako stałe liczby (70/80), niepowiązane z makrem | Po zmianie makra zmień też progi widgetu w *Storage: SMART* |
| *USB drives changed* przychodzi 2–3 minuty po zmianie | *USB drives: Raw data* jest odpytywany co 2 minuty; pułapek QTS Information nie używamy | Oczekiwane. Krócej niż 2 minuty nie schodzić – demon SNMP w QTS jest wrażliwy na obciążenie |
| Brak *USB drives changed* dla klawiatury, karty sieciowej USB albo UPS | Tabela dysków QTS zawiera tylko pamięci masowe | Ograniczenie metody |
| Podłączenie i odłączenie mają ten sam poziom | Jeden trigger na itemie listy; wersje testowe 4.3.0 z osobnymi triggerami *connected*/*removed* na dwóch itemach dawały dwa zdarzenia na zmianę, jedno z nieaktualną listą | Kierunek odczytaj z nazwy zdarzenia: liczba dysków na początku listy w porównaniu z poprzednim zdarzeniem |
| Przełożenie tego samego pendrive'a do innego portu daje *USB drives changed* | Lista zawiera numer portu | Oczekiwane – to też fizyczna ingerencja |
| Kilku dysków USB naraz nie testowano | Był dostępny tylko jeden pendrive | Alarm działa na tekście listy, więc nie zależy od indeksów SNMP; itemów *External Drive Discovery* nie sprawdzano przy dwóch dyskach |
| Kafelek *Time until full* nie zmienia kolorów po zmianie `{$POOL.FULL.DAYS.WARN}` / `{$VFS.FULL.DAYS.WARN}` | Progi widgetu są wpisane jako stałe liczby w sekundach (2592000 = 30 dni, 5184000 = 60 dni) | Po zmianie makr zmień też progi kafelka w *Storage: Logical* |
| *Time until full* pokazuje `Not decreasing (-1s)` | Zabbix przy zmapowanej wartości zawsze dopisuje surową wartość z jednostką; jednostka `s` jest potrzebna do formatu `1M 4d 11h` | Kosmetyka, oczekiwane (sprawdzone w *Latest data*, *Problems* i kafelku) |
| *Drive power-on time is long* (Information) zaraz po imporcie dla kilku dysków | Każdy dysk z czasem pracy co najmniej `{$SMART.POWERON.INFO}` (7 lat); na testowych NAS-ach TVS-473e `sda`, `sdc`, `sdd` i TS-251 `sda` | Oczekiwane – tylko informacja. Obserwuj liczniki błędów SMART i oznacz problemy Acknowledge. Nie da się ich zamknąć ręcznie: czas pracy rośnie co godzinę, więc zamknięty problem wróciłby przy następnej wartości |
| Komórki *Power-on time* nie są żółte ani pomarańczowe, tylko w kolorze ważności | Tabela *Drive age and NVMe health* ma włączone *Show problems*: otwarty problem koloruje komórkę swoją ważnością zamiast progów | Oczekiwane; progi widać, gdy nie ma otwartego problemu |
| Tabela *Drive age and NVMe health* nie zmienia koloru po zmianie `{$SMART.POWERON.INFO}` | Progi widgetu są wpisane jako stałe liczby w sekundach (157680000 = 5 lat, 220752000 = 7 lat) | Po zmianie makra zmień też progi widgetu w *Storage: SMART* |
| *Power-on time* dysku innego producenta pokazuje setki lat | Producent pakuje wartość inaczej niż Seagate `msec24hour32` (używane są tylko dolne 32 bity) | Przyślij surową wartość z *SMART attributes: Raw data* |
| Jeden zanik zasilania daje dwa problemy *NVMe unsafe shutdown detected* | Licznik rośnie naraz na każdym dysku NVMe | Oczekiwane; zamknij oba |
| *NVMe unsafe shutdown detected* przychodzi do godziny po zdarzeniu | *SMART attributes: Raw data* jest czytany co godzinę | Oczekiwane; czas zdarzenia sprawdź w dzienniku systemowym QTS |
| Makro hosta `{$SMART.NVME.SPARE.WARN}` (albo inny próg SMART) nie otwiera ani nie zamyka problemu od razu | Trigger jest liczony dopiero przy nowej zapisanej wartości; itemy SMART odrzucają niezmienione wartości z heartbeatem 1 dzień | Oczekiwane; zmiana działa przy następnej zmienionej wartości albo heartbeacie (do doby) |
| *USB port N: Model* i *Serial number* puste w *Latest data* po ponownym podłączeniu tego samego pendrive'a | Discard unchanged z heartbeatem 1 dzień: ta sama wartość nie jest zapisywana ponownie, a *Latest data* pokazuje tylko wartości młodsze niż *Max history display period* (24 h) | Kosmetyczne; wartość jest w *History* i zapisze się ponownie przy heartbeacie |
| Średnia *CPU Core N: Usage* jest wyższa niż *CPU usage* | QTS liczy je inaczej; na TVS-473e rdzenie były przez godzinę wyżej o ok. 12 punktów, przy tym samym kształcie krzywej (rdzenie 56–75 %, CPU usage 49.5 %). Sposobu liczenia MIB nie opisuje | Nie porównuj ich; alarmowanie korzysta z *CPU usage*, rdzenie pokazują, który rdzeń jest zajęty |
| Wentylator procesora TVS-473 nie ma itemu | Nie ma go w żadnej tabeli SNMP (sprawdzone NAS-MIB i QTS-MIB, QTS 5.2); QTS pokazuje go jako *Wentylator procesora* (ok. 1100 RPM) | Tylko ochrona pośrednia: *CPU temperature is high* (`{$TEMP.CPU.CRIT}`). Wentylator sprawdzisz w QTS: Panel sterowania → Sprzęt → Inteligentne chłodzenie |
| *Fan 2* to jedyny wentylator karty QM2, a nie jej drugi wentylator | *N* w *Fan N* to numer wiersza tabeli wentylatorów SNMP (`{#FANID}`), zostawiony, bo jest częścią kluczy itemów | Czytaj obudowę w nawiasie; kontekst progu dla wentylatora to ten sam numer, np. `{$FAN.SPEED.MIN:"2"}` |
| Nazwa wentylatora pokazuje `enclosure N` zamiast modelu | ID obudowy wentylatora nie ma w tabeli obudów | Przyślij wynik *Test* itemu *Fans: Raw data* |
| *Speed is too low or stopped* przychodzi ok. 15 minut po zatrzymaniu wentylatora | Wszystkie odczyty z 15 minut (3 odczyty co 5 minut) muszą być poniżej progu | Oczekiwane – brak fałszywych alarmów z pojedynczego złego odczytu |
| Zmiana makra progu działa od razu, ale nowe nazwy wentylatorów pojawiają się do godziny później | Zmiany prototypów trafiają na hosta przy najbliższym odkrywaniu wentylatorów (*Fans: Raw data* co godzinę) | *Execute now* na *Fans: Raw data* |
| Dysk zgłasza jednocześnie *Temperature is high* i *Temperature is critical* | Gdy temperatura przekracza oba progi w jednym odczycie, oba triggery zmieniają się przy tej samej wartości i zależność nie wstrzymuje *high* (zaobserwowane w teście z obniżonymi oboma progami) | Oczekiwane; w normalnej pracy temperatura najpierw przekracza próg *high* |
| Stare problemy temperatury mają temperaturę w nazwie | Nazwa zdarzenia zapisuje się w chwili powstania problemu; przed 4.4.0 temperatura była częścią nazwy triggera | Oczekiwane; nowe problemy mają ją w *Operational data* |
| Nazwy interfejsów sieciowych bez producenta i modelu karty | QTS nie podaje ich przez SNMP: `ifDescr` to nazwa (`eth0`), `ifAlias` jest pusty, tabele QNAP mają tylko nazwę (TVS-473e) | Model w QTS: Sieć i przełącznik wirtualny → Interfaces |
| Kolejność `ethN` nie odpowiada *Adapter N* w QTS ani indeksom SNMP (np. `eth3` = indeks 2, `eth0` = indeks 4) | Kolejność nadaje system | Porównaj item *MAC address* z adresem MAC adaptera w QTS |
| `eth4` jest w SNMP, ale nie jest monitorowany | Interfejs bez gniazda w QTS, stale down, prędkość 0 (TVS-473e) | Po dodaniu karty sieciowej ustaw na hoście `{$NET.IF.IFNAME.MATCHES}` = `^eth[0-4]$` |
| Zamknięte problemy puli albo firmware pokazują bieżącą wartość w *Operational data* (np. `Status: Ready (0)` przy zamkniętym *Status is Warning*) | `{ITEM.LASTVALUE1}` jest liczony przy wyświetleniu listy, a nie w chwili zdarzenia | Oczekiwane; wartość z chwili zdarzenia jest w historii itemu |
| *QTS firmware upgrade available* pojawia się albo zamyka do godziny po tym, jak QTS znajdzie albo zainstaluje aktualizację | *Firmware: Upgrade available* jest odpytywany co godzinę (na TS-251 problem zamknął się przy pierwszym odczycie po aktualizacji firmware) | *Execute now* na *Firmware: Upgrade available* |
| Brak „dostępnej aktualizacji” aplikacji QTS | Kolumna *latest version* tabeli applicationsTable jest niewiarygodna: nigdy nie pokazała wersji nowszej od zainstalowanej (QKVM: 4.2.1.127, gdy App Center proponował 4.2.1.148), dla QVRProServer i dla QsyncServer na TS-251 pokazuje starszą; pozostałe kolumny i skalary aplikacji w QTS-MIB zwracają *No Such Object* | Sprawdzaj aktualizacje w App Center |
| Odinstalowane aplikacje zostają jako wyłączone itemy przez 30 dni | *QTS Application Discovery*: *Disable lost resources* = *Immediately*, *Delete lost resources* = 30 dni | Oczekiwane; historia wersji zostaje na 30 dni |
| Proxmox (albo inny zdalny klient) nie może korzystać z NFS, a *NFS service is down* nie ma problemu | Sprawdzenie idzie z serwera Zabbix na port TCP 2049 pod adresem NAS-a w LAN; zdalny klient może łączyć się inną drogą (np. adres publiczny i przekierowanie portu), której szablon nie widzi | Sprawdzaj magazyn NFS po stronie klienta (np. `pvesm status` na Proxmoxie) |
| *NFS service is down* sprawdza tylko port | `net.tcp.service` sprawdza, czy port TCP 2049 odpowiada, a nie eksporty ani uprawnienia | Oczekiwane |
| *Swap: Total* / *Swap: Used* złe albo *Not supported* na innym modelu | Stały indeks `hrStorage` 10, sprawdzony na TVS-473e i TS-251 (QTS 5.2) | Sprawdź `snmpwalk … 1.3.6.1.2.1.25.2.3.1.3` na tym NAS-ie |
| Wiersze widgetu *QTS applications* nie są alfabetycznie | *Top items* sortuje wiersze według własnego ustawienia; sortowania po nazwie itemu nie znaleziono | Kosmetyka |
| Wartości UPS-a przy pracy NAS-a na baterii nie są znane | Niesprawdzone: tekst *UPS: Status*, przebieg *UPS: Battery charge* i to, czy *UPS: Connection* zostaje 1 | *UPS battery charge is below the warning level* jest niesprawdzony; zgłoś wartości po zaniku zasilania |
| Itemy danych UPS-a nie mają nowych wartości na NAS-ie bez UPS-a albo przy odłączonym UPS-ie | Nie sprawdzono, co zwracają wtedy QTS-MIB `13.2`–`13.9`; preprocessing odrzuca błędy i puste wartości, więc itemy zostają wspierane, bez nowych danych | Oczekiwane; na NAS-ie bez UPS-a ustaw `{$QNAP.UPS.CONTROL}` = 0 |
| UPS podłączony przez sieć (*Network UPS slave*) niesprawdzony | Sprawdzono tylko UPS-y na USB | Zgłoś wartości `13.1` i `12.20` |
| `snmpwalk` nie pokazuje modelu, obciążenia ani baterii UPS-a | QTS-MIB `13.2`–`13.9` odpowiadają tylko na bezpośredni GET (sprawdzone na obu NAS-ach) | Użyj `snmpget … 1.3.6.1.4.1.55062.1.13.2.0`; itemy Zabbix używają GET |
| `snmpwalk` nie pokazuje flag NFS v2/v3 ani NFS v4 | QTS-MIB `14.1` i `14.2` odpowiadają tylko na bezpośredni GET (sprawdzone na obu NAS-ach) | Użyj `snmpget … 1.3.6.1.4.1.55062.1.14.2.0`; itemy Zabbixa używają GET |
| Okres trendu dłuższy niż `31d` daje tę samą prognozę co `31d` | `timeleft()` czyta historię *Free space*, przechowywaną 31 dni | Nie ustawiaj więcej niż `31d` albo wydłuż historię prototypów wolnego miejsca |
| *Thin volume* dla wolumenu statycznego niesprawdzony | Na testowych NAS-ach nie ma wolumenu statycznego; według MIB (`volumeThin`: no/yes) wolumen statyczny ma 0 | Zgłoś, jeśli wolumen statyczny pokaże *Yes (thin)* |
| *SNMP requests with a wrong community* nie mówi, kto pyta | `snmpInBadCommunityNames` to tylko licznik; adresu źródła nie ma w SNMP | Sprawdź reguły network discovery Zabbixa z testami SNMP (źródło na TVS-473e), inne systemy monitoringu, skrypty i reguły dostępu SNMP w QTS; źródło może pokazać log firewalla NAS-a |
| *Number of running VMs decreased* po restarcie z wnętrza VM albo po planowym zatrzymaniu | Liczba jest brana co 5 minut z listy procesów; restart dłuższy niż jeden odczyt wygląda jak zatrzymanie | Oczekiwane; zamknij problem ręcznie |
| Kontenery innego typu nie są liczone | Liczone są tylko procesy `containerd-shim` (kontenery Docker w Container Station); sprawdzone z 2 kontenerami na TVS-473e | Zgłoś nazwę procesu używaną przez Twój typ kontenerów |
| Nazwy procesów są obcięte, np. `Plex Media Serv` | `hrSWRunName` ma najwyżej 15 znaków (nazwa procesu w Linuksie) | Wpisz obciętą nazwę w `{$QNAP.PROC.NAME.MATCHES}` |
| Usługa, która nie działała w chwili discovery, nie jest monitorowana | *Process Discovery* tworzy itemy tylko dla działających procesów, więc niezainstalowana aplikacja nie daje problemu | Oczekiwane; item pojawi się do 5 minut po starcie procesu |
| *Process … is not running* zostaje po celowym usunięciu aplikacji | Item zatrzymanego procesu nie jest wyłączany, więc ma 0 | Zamknij problem ręcznie; item i trigger zostaną usunięte po 7 dniach |
| Liczba uruchomionych instancji się zmienia (np. `RTRR` 2–4, `smbd` zależnie od klientów) | Niektóre usługi uruchamiają dodatkowe procesy dla zadań albo połączeń | Oczekiwane; problem daje tylko 0 |
| *{proces}: Memory used* jest wyższe niż w Resource Monitor QTS | `hrSWRunPerfMem` to pamięć rezydentna każdego procesu; biblioteki i pamięć współdzielona liczą się przy każdym procesie aplikacji (np. `smbd`, `mysqld`) | Oczekiwane; traktuj to jako trend, nie dokładny RAM |
| *Memory used* skacze na krótko (np. RTRR +14 MB) | Zadanie uruchomiło w chwili odczytu dodatkowy proces | Oczekiwane; porównaj z *Running instances* |
| Itemy pamięci masowej (wolne miejsce, rozmiar, pule, RAID, discovery pamięci masowej) są opóźnione o kilkadziesiąt minut, widać je w *Administration → Queue* | Gdy QTS usuwa migawki albo wykonuje inne ciężkie zadania Storage & Snapshots, wolno odpowiada na tabele pamięci masowej; Zabbix je odkłada, a na chwilę także inne itemy hosta | Oczekiwane; kolejka czyści się sama ok. 15 minut po zakończeniu zadania |
| Podczas aktualizacji firmware QTS pojawia się na kilka minut wiele problemów *… is not responding (No data)* | QTS zatrzymuje usługi sprzętowe na długo przed restartem, a NAS odpowiada na ping i częściowo na SNMP, więc *Host is unavailable* / *No SNMP data collection* nie zgłaszają się i nie mogą ich ukryć | Na czas aktualizacji ustaw w Zabbixie okres serwisowy hosta (*Data collection → Maintenance*, *With data collection*) |
| *Firmware: Upgrade available* zostaje *No*, choć QTS proponuje już nową wersję | QTS ustawia flagę dopiero po swoim zaplanowanym sprawdzeniu aktualizacji, nie wtedy, gdy nowa wersja jest widoczna w panelu (TS-251 zgłosił ją 6 dni po dacie wydania) | Oczekiwane; trigger zadziała po następnym sprawdzeniu QTS |
| `snmpwalk` nie pokazuje flag Telnet, FTP ani SSH | Flagi usług w QTS-MIB (`14.5`, `14.8`, `14.10`, `14.11`, `14.15`) odpowiadają tylko na bezpośredni GET (sprawdzone na obu NAS-ach) | Użyj `snmpget … 1.3.6.1.4.1.55062.1.14.5.0`; itemy Zabbixa używają GET |
| Kafelek *FTP without TLS* jest żółty przy wyłączonym FTP | QTS trzyma flagę „dozwolony zwykły FTP” = 1 także przy wyłączonym FTP (oba NAS-y) | Oczekiwane; trigger działa tylko przy włączonym FTP |
| Zmiana Telnetu, FTP albo SSH w QTS widać do godziny później | Itemy usług są odczytywane co godzinę | *Execute now* na itemie |
| Nazwy VM i kontenerów nie są pokazywane | SNMP podaje tylko nazwę procesu; parametry zawierają UUID VM i ID Dockera (`hrSWRunParameters`) | Monitoring każdej VM z makrem UUID → nazwa jest planowany w kolejnej wersji |
| Strona dashboardu *UPS* nie uwzględnia zmienionych progów | Progi wskaźników są stałymi liczbami (bateria 50/90 %, obciążenie 60/80 %) | Po zmianie `{$QNAP.UPS.LOAD.MAX}` zmień też wskaźnik na stronie *UPS* |
| Itemy *System Component Discovery* mogą zamienić się obudowami po podłączeniu jednostki rozszerzającej | Klucze itemów używają indeksu tabeli obudów (`{#SNMPINDEX}`); nie sprawdzone – brak jednostki rozszerzającej | Po podłączeniu porównaj *Serial number* obudów z QTS |

---

## 📝 Historia zmian

Zobacz [CHANGELOG.md](CHANGELOG.md).
