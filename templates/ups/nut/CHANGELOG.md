# Changelog – NUT UPS by external check

---

## 🇬🇧 English Version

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

- 2026-12-14 12:49 (TVS-473e) / 12:53 (TS-251): `LIST VAR qnapups` on TCP 3493 from the LAN without login; APC Back-UPS XS 1400U and XS 700U, both `OL`, battery 100 %.
- 2026-12-14 13:32: all 14 items with data on both hosts; TVS-473e runtime 28m 36s, load 14 %, 98 W; TS-251 runtime 2h 3m 20s, load 3 %, 11.7 W.
- 2026-12-14 14:06:58: host macro `{$NUT.UPS.NAME}` = `test` on TS-251 – *No data from NUT server for 5m* opened; macro removed – resolved 14:07:58.
- 2026-12-14 about 14:12 (TS-251) / 14:14 (TVS-473e): quick battery self-test on both UPS – *NUT: Self-test result* *No test initiated* → *Done and passed*.

#### ℹ️ Design notes

- One external check per minute and dependent items instead of one check per value (Zabbix warns against overusing external checks).
- Not collected: `battery.date` (APC factory default `2001/09/25` on both UPS), serial numbers (only in *Raw data*, history 1d).
- Not tested yet: work on battery, a failed self-test.

<br>

---

## 🇵🇱 Polska Wersja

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

- 2026-12-14 12:49 (TVS-473e) / 12:53 (TS-251): `LIST VAR qnapups` na TCP 3493 z LAN-u bez logowania; APC Back-UPS XS 1400U i XS 700U, oba `OL`, bateria 100 %.
- 2026-12-14 13:32: wszystkie 14 itemów z danymi na obu hostach; TVS-473e czas pracy 28m 36s, obciążenie 14 %, 98 W; TS-251 czas pracy 2h 3m 20s, obciążenie 3 %, 11,7 W.
- 2026-12-14 14:06:58: makro hosta `{$NUT.UPS.NAME}` = `test` na TS-251 – otworzył się *No data from NUT server for 5m*; po usunięciu makra zamknięty o 14:07:58.
- 2026-12-14 ok. 14:12 (TS-251) / 14:14 (TVS-473e): szybki autotest baterii na obu UPS-ach – *NUT: Self-test result* *No test initiated* → *Done and passed*.

#### ℹ️ Uwagi projektowe

- Jeden external check na minutę i itemy zależne zamiast osobnego checku na każdą wartość (Zabbix ostrzega przed nadużywaniem external checków).
- Nie zbierane: `battery.date` (domyślne `2001/09/25` z fabryki APC na obu UPS-ach), numery seryjne (tylko w *Raw data*, historia 1d).
- Jeszcze nie testowane: praca na baterii, nieudany autotest.
