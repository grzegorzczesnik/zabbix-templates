# Changelog – NUT UPS by external check

---

## 🇬🇧 English Version

### v1.2.0 – 2026-12-26

**Zabbix Version:** 8.0

Nothing from 1.1.0 is removed or changed; UUIDs of existing elements are unchanged; import over 1.1.0 keeps history.

#### ✨ Added

- Macro **{$NUT.LOAD.MAX}** = 80 and trigger **High UPS load (>{$NUT.LOAD.MAX}% for 15m)** (Warning, `min(/NUT UPS by external check/nut.ups.load,15m)>{$NUT.LOAD.MAX}`, opdata *Load*).
- Triggers **UPS is overloaded** (High, flag `OVER`) and **UPS forced shutdown is in progress** (Disaster, flag `FSD`) on *NUT: Status*, opdata *Status*.
- Item **NUT: Battery charge warning level** (`battery.charge.warning`, %, heartbeat 1d) and trigger **UPS battery charge is below the warning level** (High, `last(charge)<last(warning level)`, opdata *Charge* and *warning level*, depends on *UPS battery is low*).
- Items **NUT: UPS firmware** (`ups.firmware`), **NUT: Driver version** (`driver.version`) and **NUT: UPS serial number** (`ups.serial`, host inventory field *Serial number B*), character, trim, heartbeat 1d, tag `scope: inventory`.

#### 🧪 Tests (QNAP TVS-473e and TS-251, QTS 5.2)

- New items with data on both hosts: warning level 50 %; firmware `926.T2 .I` (XS 1400U) and `924.Z5 .I` (XS 700U); driver `qts_5.2.11.3652-4-g65d71b4`; serial number present.
- Host inventory *Automatic* on both hosts: *Serial number A* (NAS, from QNAP QTS by SNMP) and *Serial number B* (UPS) filled, no conflict.
- Host macro `{$NUT.LOAD.MAX}` = 1 on TS-251 – *High UPS load (>1% for 15m)* with *Load: 3 %* after 15 minutes; macro removed – resolved.
- Expression test in the trigger form: warning level – charge 40 / level 50 TRUE, 100 / 50 FALSE; `OVER` and `FSD` – 1 TRUE, 0 FALSE.
- No other new problems; dashboard unchanged on both hosts.

#### ℹ️ Design notes

- *Serial number B*, because one inventory field can be filled by one item only and *Serial number A* is used by QNAP QTS by SNMP on QNAP hosts.
- Not added: `battery.charge.low` (gives the flag `LB`, handled since 1.0.0), `battery.mfr.date` (UPS manufacturing date, not the battery), `input.sensitivity`, `ups.beeper.status`, timers – settings without value for alarms. Back-UPS XS does not report temperatures, output voltage or frequency.
- The expression test of `find()` takes the function result (0 or 1), not the status text, so the regular expressions of `OVER` and `FSD` are not tested; they use the same pattern as `OB` and `LB`.

### v1.1.0 – 2026-12-24

**Zabbix Version:** 8.0

No item key, trigger or macro changes; UUIDs of existing elements are unchanged; import over 1.0.0 keeps history.

#### ✨ Added

- Dashboard **NUT UPS Overview**, page **UPS** (12 widgets): item value tiles *UPS model*, *UPS status*, *Runtime* (0 red, 600 yellow, 1200 green), *Output power*, *Input voltage*, *Self-test*; gauges **Battery charge** (0 red, 50 yellow, 90 green) and **UPS load** (0 green, 60 yellow, 80 red), settings as on the *UPS* page of QNAP QTS by SNMP; graphs **Battery charge and runtime** (left axis 0–100 %), **Input voltage and transfer points**, **Load and output power**; **UPS problems** (tag `component` equals `power`).

#### 🔧 Changed

- Items **NUT: Input transfer low** and **NUT: Input transfer high**: *Discard unchanged with heartbeat* 5m (was 1d), so the graph has enough values to draw the lines.

#### 🧪 Tests (QNAP TS-251, QTS 5.2)

- Dashboard on TS-251: all 12 widgets with data – `Back-UPS XS 700U`, `OL`, `2h 3m 20s`, `11.7 W`, `222 V`, `No test initiated`; battery 100 %, load 3 %.
- Host macro `{$NUT.RUNTIME.MIN.WARN}` = 99999 on TS-251 – *UPS runtime is below 99999s* shown in *UPS problems* and on the battery graph; macro removed – resolved.
- With heartbeat 1d the transfer lines were missing in ranges shorter than a day; with 5m they are drawn.

#### ℹ️ Design notes

- Text items (model, status, self-test) have no tile colours: item value thresholds work only for numeric items.
- Battery voltage is not on the dashboard (a different scale from the other series); it stays in *Latest data*.

### v1.0.0 – 2026-12-14

**Zabbix Version:** 8.0

First release.

#### ✨ Added

- Master item **NUT: Raw data** – external check `nut_ups.sh["{$NUT.UPS.NAME}","{HOST.CONN}","{$NUT.PORT}"]` (runs `upsc`), every 1 minute, timeout 10s, history 1d.
- Script **nut_ups.sh** for the `ExternalScripts` directory of the Zabbix server or proxy.
- 12 dependent items (regular expression): status, battery charge, runtime, runtime low, battery voltage, input voltage, input transfer low/high, load, nominal real power, model, self-test result; calculated item **NUT: Output power**.
- Triggers **UPS battery is low** (Disaster), **UPS is on battery** (High, depends on *UPS battery is low*), **UPS runtime is below {$NUT.RUNTIME.MIN.WARN}s** (High), **UPS battery needs replacement** (Warning), **UPS self-test failed** (Warning), **No data from NUT server for {$NUT.NODATA.TIME}** (Warning).
- Macros **{$NUT.UPS.NAME}** = qnapups, **{$NUT.PORT}** = 3493, **{$NUT.RUNTIME.MIN.WARN}** = 600, **{$NUT.NODATA.TIME}** = 5m.

#### 🧪 Tests (QNAP TVS-473e and TS-251, QTS 5.2, Zabbix 8.0)

- `LIST VAR qnapups` on TCP 3493 from the LAN without login; APC Back-UPS XS 1400U and XS 700U, both `OL`, battery 100 %.
- All 14 items with data on both hosts; TVS-473e runtime 28m 36s, load 14 %, 98 W; TS-251 runtime 2h 3m 20s, load 3 %, 11.7 W.
- Host macro `{$NUT.UPS.NAME}` = `test` on TS-251 – *No data from NUT server for 5m* opened; macro removed – resolved.
- Quick battery self-test on both UPS – *NUT: Self-test result* *No test initiated* → *Done and passed*.

#### ℹ️ Design notes

- One external check per minute and dependent items instead of one check per value (Zabbix warns against overusing external checks).
- Not collected: `battery.date` (APC factory default `2001/09/25` on both UPS), serial numbers (only in *Raw data*, history 1d).
- Not tested yet: work on battery, a failed self-test.

<br>

---

## 🇵🇱 Polska Wersja

### v1.2.0 – 2026-12-26

**Wersja Zabbix:** 8.0

Nic z 1.1.0 nie jest usuwane ani zmieniane; UUID istniejących elementów bez zmian; import na 1.1.0 zachowuje historię.

#### ✨ Dodane

- Makro **{$NUT.LOAD.MAX}** = 80 i trigger **High UPS load (>{$NUT.LOAD.MAX}% for 15m)** (Warning, `min(/NUT UPS by external check/nut.ups.load,15m)>{$NUT.LOAD.MAX}`, opdata *Load*).
- Triggery **UPS is overloaded** (High, flaga `OVER`) i **UPS forced shutdown is in progress** (Disaster, flaga `FSD`) na *NUT: Status*, opdata *Status*.
- Item **NUT: Battery charge warning level** (`battery.charge.warning`, %, heartbeat 1d) i trigger **UPS battery charge is below the warning level** (High, `last(naładowanie)<last(próg)`, opdata *Charge* i *warning level*, zależy od *UPS battery is low*).
- Itemy **NUT: UPS firmware** (`ups.firmware`), **NUT: Driver version** (`driver.version`) i **NUT: UPS serial number** (`ups.serial`, pole inwentarza hosta *Serial number B*), typ character, trim, heartbeat 1d, tag `scope: inventory`.

#### 🧪 Testy (QNAP TVS-473e i TS-251, QTS 5.2)

- Nowe itemy z danymi na obu hostach: próg ostrzeżenia 50 %; firmware `926.T2 .I` (XS 1400U) i `924.Z5 .I` (XS 700U); driver `qts_5.2.11.3652-4-g65d71b4`; numer seryjny jest.
- Inwentarz *Automatic* na obu hostach: *Serial number A* (NAS, z QNAP QTS by SNMP) i *Serial number B* (UPS) wypełnione, bez konfliktu.
- Makro hosta `{$NUT.LOAD.MAX}` = 1 na TS-251 – *High UPS load (>1% for 15m)* z *Load: 3 %* po 15 minutach; makro usunięte – zamknięty.
- Test wyrażenia w formularzu triggera: próg ostrzeżenia – naładowanie 40 / próg 50 TRUE, 100 / 50 FALSE; `OVER` i `FSD` – 1 TRUE, 0 FALSE.
- Brak innych nowych problemów; dashboard bez zmian na obu hostach.

#### ℹ️ Uwagi projektowe

- *Serial number B*, bo jedno pole inwentarza może wypełniać tylko jeden item, a *Serial number A* na hostach QNAP zajmuje QNAP QTS by SNMP.
- Nie dodane: `battery.charge.low` (daje flagę `LB`, obsługiwaną od 1.0.0), `battery.mfr.date` (data produkcji UPS-a, nie baterii), `input.sensitivity`, `ups.beeper.status`, timery – ustawienia bez wartości dla alarmów. Back-UPS XS nie podaje temperatur, napięcia ani częstotliwości wyjściowej.
- Test wyrażenia dla `find()` przyjmuje wynik funkcji (0 lub 1), nie tekst statusu, więc wyrażenia regularne `OVER` i `FSD` nie są przetestowane; mają ten sam wzorzec co `OB` i `LB`.

### v1.1.0 – 2026-12-24

**Wersja Zabbix:** 8.0

Bez zmian kluczy itemów, triggerów i makr; UUID istniejących elementów bez zmian; import na 1.0.0 zachowuje historię.

#### ✨ Dodane

- Dashboard **NUT UPS Overview**, strona **UPS** (12 widgetów): kafelki item value *UPS model*, *UPS status*, *Runtime* (0 czerwony, 600 żółty, 1200 zielony), *Output power*, *Input voltage*, *Self-test*; wskaźniki **Battery charge** (0 czerwony, 50 żółty, 90 zielony) i **UPS load** (0 zielony, 60 żółty, 80 czerwony), ustawienia jak na stronie *UPS* szablonu QNAP QTS by SNMP; wykresy **Battery charge and runtime** (lewa oś 0–100 %), **Input voltage and transfer points**, **Load and output power**; **UPS problems** (tag `component` równy `power`).

#### 🔧 Zmienione

- Itemy **NUT: Input transfer low** i **NUT: Input transfer high**: *Discard unchanged with heartbeat* 5m (było 1d), żeby wykres miał dość wartości do narysowania linii.

#### 🧪 Testy (QNAP TS-251, QTS 5.2)

- Dashboard na TS-251: wszystkie 12 widgetów z danymi – `Back-UPS XS 700U`, `OL`, `2h 3m 20s`, `11.7 W`, `222 V`, `No test initiated`; bateria 100 %, obciążenie 3 %.
- Makro hosta `{$NUT.RUNTIME.MIN.WARN}` = 99999 na TS-251 – *UPS runtime is below 99999s* widoczny w *UPS problems* i na wykresie baterii; makro usunięte – zamknięty.
- Przy heartbeacie 1d linie progów nie były rysowane w zakresach krótszych niż doba; przy 5m są.

#### ℹ️ Uwagi projektowe

- Itemy tekstowe (model, status, autotest) nie mają kolorów kafelków: progi item value działają tylko dla itemów liczbowych.
- Napięcia baterii nie ma na dashboardzie (inna skala niż pozostałe serie); zostaje w *Latest data*.

### v1.0.0 – 2026-12-14

**Wersja Zabbix:** 8.0

Pierwsze wydanie.

#### ✨ Dodane

- Item główny **NUT: Raw data** – external check `nut_ups.sh["{$NUT.UPS.NAME}","{HOST.CONN}","{$NUT.PORT}"]` (uruchamia `upsc`), co 1 minutę, timeout 10s, historia 1d.
- Skrypt **nut_ups.sh** do katalogu `ExternalScripts` serwera lub proxy Zabbix.
- 12 itemów zależnych (wyrażenie regularne): status, naładowanie baterii, czas pracy, próg czasu pracy, napięcie baterii, napięcie wejściowe, progi przejścia na baterię, obciążenie, moc nominalna, model, wynik autotestu; item kalkulowany **NUT: Output power**.
- Triggery **UPS battery is low** (Disaster), **UPS is on battery** (High, zależy od *UPS battery is low*), **UPS runtime is below {$NUT.RUNTIME.MIN.WARN}s** (High), **UPS battery needs replacement** (Warning), **UPS self-test failed** (Warning), **No data from NUT server for {$NUT.NODATA.TIME}** (Warning).
- Makra **{$NUT.UPS.NAME}** = qnapups, **{$NUT.PORT}** = 3493, **{$NUT.RUNTIME.MIN.WARN}** = 600, **{$NUT.NODATA.TIME}** = 5m.

#### 🧪 Testy (QNAP TVS-473e i TS-251, QTS 5.2, Zabbix 8.0)

- `LIST VAR qnapups` na TCP 3493 z LAN-u bez logowania; APC Back-UPS XS 1400U i XS 700U, oba `OL`, bateria 100 %.
- Wszystkie 14 itemów z danymi na obu hostach; TVS-473e czas pracy 28m 36s, obciążenie 14 %, 98 W; TS-251 czas pracy 2h 3m 20s, obciążenie 3 %, 11,7 W.
- Makro hosta `{$NUT.UPS.NAME}` = `test` na TS-251 – otworzył się *No data from NUT server for 5m*; po usunięciu makra zamknięty.
- Szybki autotest baterii na obu UPS-ach – *NUT: Self-test result* *No test initiated* → *Done and passed*.

#### ℹ️ Uwagi projektowe

- Jeden external check na minutę i itemy zależne zamiast osobnego checku na każdą wartość (Zabbix ostrzega przed nadużywaniem external checków).
- Nie zbierane: `battery.date` (domyślne `2001/09/25` z fabryki APC na obu UPS-ach), numery seryjne (tylko w *Raw data*, historia 1d).
- Jeszcze nie testowane: praca na baterii, nieudany autotest.
