# Zabbix Template: NUT UPS by external check

Monitoring of a UPS through a Network UPS Tools (NUT) server, for example the one built into QNAP QTS. One external check per minute reads all UPS variables with `upsc`; dependent items take the values from it. Shows the power status (on line, on battery, low battery, replace battery), estimated runtime, battery charge and voltage, input voltage, load and output power.

Works next to [QNAP QTS by SNMP](../../servers/qnap/): SNMP shows whether QTS sees the UPS, NUT gives the full UPS data and the on-battery state.

**Template version:** 1.0.0 (Release)  
**Requires:** Zabbix 8.0+, package `nut-client` and the script `nut_ups.sh` on the Zabbix server or proxy that monitors the host  
**Author:** Grzegorz Cześnik (grzegorz@net59.pl)

---

## ✅ Version 1.0.0 – first release (2026-12-14)

Tested on Zabbix 8.0 with two QNAP NAS (QTS 5.2, NUT server built in, UPS name `qnapups`), each monitored by its own Zabbix proxy (Debian):

| NAS | UPS (USB) | Runtime at 2026-12-14 13:32 | Load | Output power |
| --- | --- | --- | --- | --- |
| TVS-473e | APC Back-UPS XS 1400U | 28m 36s | 14 % | 98 W |
| TS-251 | APC Back-UPS XS 700U | 2h 3m 20s | 3 % | 11.7 W |

* 2026-12-14 12:49 / 12:53: NUT server answers in the LAN on TCP 3493 without login (`LIST VAR qnapups`).
* 2026-12-14 13:32: all 14 items have data on both hosts; *Output power* = load × nominal power / 100 checked by hand.
* 2026-12-14 14:06:58: test with a wrong UPS name (host macro `{$NUT.UPS.NAME}` = `test` on TS-251) – dependent items became *Not supported* and *No data from NUT server for 5m* opened; macro removed, problem resolved 14:07:58.
* 2026-12-14 about 14:12 (TS-251) and 14:14 (TVS-473e): quick battery self-test (`test.battery.start.quick`, listed by `upscmd -l`) on both UPS – *NUT: Self-test result* changed from *No test initiated* to *Done and passed*.
* Not tested yet: work on battery (flags `OB`, `LB`), a failed self-test.

---

## ⚙️ Installation

### 1. On every Zabbix server or proxy that monitors a host with this template

```
sudo apt install nut-client
upsc qnapups@192.168.0.101:3493
```

`upsc` must print lines like `ups.status: OL`. A first line `Init SSL without certificate database` is only information.

Find the external scripts directory:

```
grep -E '^ *#? *ExternalScripts' /etc/zabbix/zabbix_proxy.conf
```

(on Zabbix server: `/etc/zabbix/zabbix_server.conf`). If the line is commented out, the Debian package default is `/usr/lib/zabbix/externalscripts`.

Copy [`nut_ups.sh`](nut_ups.sh) there:

```
#!/bin/sh
# nut_ups.sh - read all variables of a NUT UPS for Zabbix (external check)
# Usage:   nut_ups.sh <ups_name> <host> [port]
# Example: nut_ups.sh qnapups 192.168.0.101 3493
exec /usr/bin/upsc "${1}@${2}:${3:-3493}" 2>&1
```

```
sudo chown root:root /usr/lib/zabbix/externalscripts/nut_ups.sh
sudo chmod 755 /usr/lib/zabbix/externalscripts/nut_ups.sh
sudo -u zabbix /usr/lib/zabbix/externalscripts/nut_ups.sh qnapups 192.168.0.101 3493 | grep '^ups.status:'
```

### 2. In Zabbix

1. Import `NUT UPS by external check.yaml` (*Data collection → Templates → Import*).
2. Link the template to the NAS host. The host needs an interface with the NAS address (e.g. the SNMP interface); `{HOST.CONN}` is used as the NUT server address.
3. If the UPS on the NUT server is not called `qnapups`, set `{$NUT.UPS.NAME}` on the host.

### QNAP QTS

*Control Panel → System → External Device → UPS*: the UPS connected by USB, *Enable network UPS master* on, with the IP addresses of the Zabbix proxy in the list of allowed clients if your QTS version asks for them. On both test NAS reading worked from the LAN without adding anything.

---

## ⚙️ Macros

| Macro | Default | Description |
| --- | --- | --- |
| `{$NUT.UPS.NAME}` | `qnapups` | Name of the UPS on the NUT server (QNAP QTS always uses `qnapups`). |
| `{$NUT.PORT}` | `3493` | TCP port of the NUT server. |
| `{$NUT.RUNTIME.MIN.WARN}` | `600` | Estimated runtime on battery (seconds) below which a problem is raised. |
| `{$NUT.NODATA.TIME}` | `5m` | Time without data from the NUT server after which a problem is raised. |

## 📦 Items

| Item | Key | Source | Units |
| --- | --- | --- | --- |
| NUT: Raw data | `nut_ups.sh["{$NUT.UPS.NAME}","{HOST.CONN}","{$NUT.PORT}"]` | external check, every 1m, timeout 10s, history 1d | – |
| NUT: Status | `nut.ups.status` | `ups.status` | – |
| NUT: Battery charge | `nut.battery.charge` | `battery.charge` | % |
| NUT: Battery runtime | `nut.battery.runtime` | `battery.runtime` | s |
| NUT: Battery runtime low | `nut.battery.runtime.low` | `battery.runtime.low` | s |
| NUT: Battery voltage | `nut.battery.voltage` | `battery.voltage` | V |
| NUT: Input voltage | `nut.input.voltage` | `input.voltage` | V |
| NUT: Input transfer low | `nut.input.transfer.low` | `input.transfer.low` | V |
| NUT: Input transfer high | `nut.input.transfer.high` | `input.transfer.high` | V |
| NUT: Load | `nut.ups.load` | `ups.load` | % |
| NUT: Nominal real power | `nut.ups.realpower.nominal` | `ups.realpower.nominal` | W |
| NUT: Output power | `nut.ups.power` | calculated: load × nominal real power / 100 | W |
| NUT: Model | `nut.ups.model` | `ups.model` | – |
| NUT: Self-test result | `nut.ups.test.result` | `ups.test.result` | – |

Dependent items use a *Regular expression* step; values that rarely change (status, thresholds, model, self-test) use *Discard unchanged with heartbeat* (1h for status, 1d for the rest). Numeric items keep trends for 365 days.

## 🚨 Triggers

| Trigger | Severity | Expression (short) |
| --- | --- | --- |
| UPS battery is low | Disaster | `ups.status` contains flag `LB` |
| UPS is on battery | High | `ups.status` contains flag `OB`; depends on *UPS battery is low* |
| UPS runtime is below {$NUT.RUNTIME.MIN.WARN}s | High | `last(battery.runtime) < {$NUT.RUNTIME.MIN.WARN}` |
| UPS battery needs replacement | Warning | `ups.status` contains flag `RB` |
| UPS self-test failed | Warning | `ups.test.result` starts with `Done and warning` or `Done and error` |
| No data from NUT server for {$NUT.NODATA.TIME} | Warning | `nodata(battery.runtime, {$NUT.NODATA.TIME})` |

Flags are matched as whole words (`(^| )OB( |$)`), so `OB DISCHRG` is found and `OL` is not. All triggers and items have tags `component: power` and `scope: …`; the template has `class: power` and `target: nut`.

---

## ⚠️ Known issues

| Issue | Effect | What to do |
| --- | --- | --- |
| `battery.date` is `2001/09/25` on both APC UPS (2026-12-14) | Factory default of APC, not the battery installation date | Not collected. Keep the battery replacement date in the host inventory |
| `battery.runtime` is the UPS estimate | Jumps when the load changes; may be too high with an old battery | Treat the runtime trigger as a warning, not a guarantee |
| NUT on QNAP answers in the LAN without login (2026-12-14) | Anyone in the LAN can read UPS data; commands need a password | Do not forward TCP 3493 on the router; limit allowed clients in QTS if possible |
| Work on battery not tested (2026-12-14) | Flags and values on battery are known only from the NUT documentation | Planned test: unplug the UPS for about 2 minutes |
| Flags `CHRG` / `DISCHRG` | Shown next to `OL` / `OB`, no separate triggers | Visible in *NUT: Status* |
| One external check = one process per host every minute | No impact with a few hosts; Zabbix warns against overusing external checks | Do not shorten the interval below 1m |
| `nut-client` or the script missing on the proxy | *NUT: Raw data* is *Not supported* | Install both on every proxy that monitors a host with this template |
| *NUT: Raw data* contains the UPS serial number | Stored in history for 1 day | History of this item is 1d on purpose |

---

## 📝 Changelog

See [CHANGELOG.md](CHANGELOG.md).

<br>
<br>

***
<br>
<br>

# Szablon Zabbix: NUT UPS by external check

Monitoring UPS-a przez serwer Network UPS Tools (NUT), np. wbudowany w QNAP QTS. Jeden external check na minutę czyta wszystkie zmienne UPS-a poleceniem `upsc`; itemy zależne wyciągają z niego wartości. Pokazuje stan zasilania (sieć, bateria, słaba bateria, bateria do wymiany), szacowany czas pracy, naładowanie i napięcie baterii, napięcie wejściowe, obciążenie i moc.

Działa obok szablonu [QNAP QTS by SNMP](../../servers/qnap/): SNMP pokazuje, czy QTS widzi UPS, a NUT daje pełne dane UPS-a i stan pracy na baterii.

**Wersja szablonu:** 1.0.0 (Release)  
**Wymagania:** Zabbix 8.0+, pakiet `nut-client` i skrypt `nut_ups.sh` na serwerze lub proxy Zabbix, które monitoruje host  
**Autor:** Grzegorz Cześnik (grzegorz@net59.pl)

---

## ✅ Wersja 1.0.0 – pierwsze wydanie (2026-12-14)

Testowane na Zabbix 8.0 z dwoma NAS-ami QNAP (QTS 5.2, wbudowany serwer NUT, nazwa UPS-a `qnapups`), każdy monitorowany przez własne proxy Zabbix (Debian):

| NAS | UPS (USB) | Czas pracy 2026-12-14 13:32 | Obciążenie | Moc |
| --- | --- | --- | --- | --- |
| TVS-473e | APC Back-UPS XS 1400U | 28m 36s | 14 % | 98 W |
| TS-251 | APC Back-UPS XS 700U | 2h 3m 20s | 3 % | 11,7 W |

* 2026-12-14 12:49 / 12:53: serwer NUT odpowiada w LAN-ie na TCP 3493 bez logowania (`LIST VAR qnapups`).
* 2026-12-14 13:32: wszystkie 14 itemów ma dane na obu hostach; *Output power* = obciążenie × moc nominalna / 100 sprawdzone ręcznie.
* 2026-12-14 14:06:58: test z błędną nazwą UPS-a (makro hosta `{$NUT.UPS.NAME}` = `test` na TS-251) – itemy zależne stały się *Not supported* i otworzył się problem *No data from NUT server for 5m*; po usunięciu makra problem zamknął się o 14:07:58.
* 2026-12-14 ok. 14:12 (TS-251) i 14:14 (TVS-473e): szybki autotest baterii (`test.battery.start.quick`, widoczny w `upscmd -l`) na obu UPS-ach – *NUT: Self-test result* zmienił się z *No test initiated* na *Done and passed*.
* Jeszcze nie testowane: praca na baterii (flagi `OB`, `LB`), nieudany autotest.

---

## ⚙️ Instalacja

### 1. Na każdym serwerze lub proxy Zabbix, które monitoruje host z tym szablonem

```
sudo apt install nut-client
upsc qnapups@192.168.0.101:3493
```

`upsc` musi wypisać linie typu `ups.status: OL`. Pierwsza linia `Init SSL without certificate database` to tylko informacja.

Sprawdź katalog skryptów zewnętrznych:

```
grep -E '^ *#? *ExternalScripts' /etc/zabbix/zabbix_proxy.conf
```

(na serwerze Zabbix: `/etc/zabbix/zabbix_server.conf`). Jeśli linia jest zakomentowana, domyślny katalog pakietu Debiana to `/usr/lib/zabbix/externalscripts`.

Skopiuj tam [`nut_ups.sh`](nut_ups.sh) (treść jak w części angielskiej), potem:

```
sudo chown root:root /usr/lib/zabbix/externalscripts/nut_ups.sh
sudo chmod 755 /usr/lib/zabbix/externalscripts/nut_ups.sh
sudo -u zabbix /usr/lib/zabbix/externalscripts/nut_ups.sh qnapups 192.168.0.101 3493 | grep '^ups.status:'
```

### 2. W Zabbix

1. Zaimportuj `NUT UPS by external check.yaml` (*Data collection → Templates → Import*).
2. Podłącz szablon do hosta NAS. Host potrzebuje interfejsu z adresem NAS-a (np. interfejsu SNMP); `{HOST.CONN}` jest adresem serwera NUT.
3. Jeśli UPS na serwerze NUT nie nazywa się `qnapups`, ustaw `{$NUT.UPS.NAME}` na hoście.

### QNAP QTS

*Control Panel → System → External Device → UPS*: UPS podłączony przez USB, włączone *Enable network UPS master*, z adresami IP proxy Zabbix na liście dozwolonych klientów, jeśli Twoja wersja QTS o nie pyta. Na obu testowych NAS-ach odczyt z LAN-u działał bez dodawania czegokolwiek.

---

## ⚙️ Makra

| Makro | Domyślnie | Opis |
| --- | --- | --- |
| `{$NUT.UPS.NAME}` | `qnapups` | Nazwa UPS-a na serwerze NUT (QNAP QTS zawsze używa `qnapups`). |
| `{$NUT.PORT}` | `3493` | Port TCP serwera NUT. |
| `{$NUT.RUNTIME.MIN.WARN}` | `600` | Szacowany czas pracy na baterii (sekundy), poniżej którego powstaje problem. |
| `{$NUT.NODATA.TIME}` | `5m` | Czas bez danych z serwera NUT, po którym powstaje problem. |

## 📦 Itemy

| Item | Klucz | Źródło | Jednostka |
| --- | --- | --- | --- |
| NUT: Raw data | `nut_ups.sh["{$NUT.UPS.NAME}","{HOST.CONN}","{$NUT.PORT}"]` | external check co 1m, timeout 10s, historia 1d | – |
| NUT: Status | `nut.ups.status` | `ups.status` | – |
| NUT: Battery charge | `nut.battery.charge` | `battery.charge` | % |
| NUT: Battery runtime | `nut.battery.runtime` | `battery.runtime` | s |
| NUT: Battery runtime low | `nut.battery.runtime.low` | `battery.runtime.low` | s |
| NUT: Battery voltage | `nut.battery.voltage` | `battery.voltage` | V |
| NUT: Input voltage | `nut.input.voltage` | `input.voltage` | V |
| NUT: Input transfer low | `nut.input.transfer.low` | `input.transfer.low` | V |
| NUT: Input transfer high | `nut.input.transfer.high` | `input.transfer.high` | V |
| NUT: Load | `nut.ups.load` | `ups.load` | % |
| NUT: Nominal real power | `nut.ups.realpower.nominal` | `ups.realpower.nominal` | W |
| NUT: Output power | `nut.ups.power` | kalkulowany: obciążenie × moc nominalna / 100 | W |
| NUT: Model | `nut.ups.model` | `ups.model` | – |
| NUT: Self-test result | `nut.ups.test.result` | `ups.test.result` | – |

Itemy zależne używają kroku *Regular expression*; wartości zmieniające się rzadko (status, progi, model, autotest) mają *Discard unchanged with heartbeat* (1h dla statusu, 1d dla reszty). Itemy liczbowe mają trendy przez 365 dni.

## 🚨 Triggery

| Trigger | Ważność | Wyrażenie (skrót) |
| --- | --- | --- |
| UPS battery is low | Disaster | `ups.status` zawiera flagę `LB` |
| UPS is on battery | High | `ups.status` zawiera flagę `OB`; zależy od *UPS battery is low* |
| UPS runtime is below {$NUT.RUNTIME.MIN.WARN}s | High | `last(battery.runtime) < {$NUT.RUNTIME.MIN.WARN}` |
| UPS battery needs replacement | Warning | `ups.status` zawiera flagę `RB` |
| UPS self-test failed | Warning | `ups.test.result` zaczyna się od `Done and warning` lub `Done and error` |
| No data from NUT server for {$NUT.NODATA.TIME} | Warning | `nodata(battery.runtime, {$NUT.NODATA.TIME})` |

Flagi są dopasowywane jako całe słowa (`(^| )OB( |$)`), więc `OB DISCHRG` zostanie znalezione, a `OL` nie. Wszystkie triggery i itemy mają tagi `component: power` i `scope: …`; szablon ma `class: power` i `target: nut`.

---

## ⚠️ Znane problemy

| Problem | Skutek | Co robić |
| --- | --- | --- |
| `battery.date` = `2001/09/25` na obu UPS-ach APC (2026-12-14) | Wartość domyślna z fabryki APC, nie data montażu baterii | Szablon jej nie zbiera. Datę wymiany baterii zapisuj w inwentarzu hosta |
| `battery.runtime` to szacunek UPS-a | Skacze przy zmianie obciążenia; przy starej baterii bywa zawyżony | Trigger na czas pracy traktuj jako ostrzeżenie, nie gwarancję |
| NUT na QNAP odpowiada w LAN-ie bez logowania (2026-12-14) | Każdy w LAN-ie może czytać dane UPS-a; komendy wymagają hasła | Nie przekierowuj TCP 3493 na routerze; jeśli się da, ogranicz dozwolonych klientów w QTS |
| Praca na baterii nie była testowana (2026-12-14) | Flagi i wartości na baterii znane tylko z dokumentacji NUT | Planowany test: odłączenie UPS-a od sieci na ok. 2 minuty |
| Flagi `CHRG` / `DISCHRG` | Pojawiają się obok `OL` / `OB`, bez osobnych triggerów | Widać je w *NUT: Status* |
| Jeden external check = jeden proces na host co minutę | Przy kilku hostach bez znaczenia; Zabbix ostrzega przed nadużywaniem external checków | Nie skracaj interwału poniżej 1m |
| Brak `nut-client` lub skryptu na proxy | *NUT: Raw data* jest *Not supported* | Zainstaluj oba na każdym proxy, które monitoruje host z tym szablonem |
| *NUT: Raw data* zawiera numer seryjny UPS-a | Zapisany w historii przez 1 dzień | Historia tego itemu celowo wynosi 1d |

---

## 📝 Historia zmian

Zobacz [CHANGELOG.md](CHANGELOG.md).
