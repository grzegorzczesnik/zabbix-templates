# Zabbix Templates

Zabbix monitoring templates for network devices, NAS and Linux services, tested in production.

Author / Autor: Grzegorz Cześnik – grzegorz@net59.pl

[English](#english) · [Polski](#polski)

---

## English

### Templates

| Template | Device / service | Version | Zabbix | Folder |
| --- | --- | --- | --- | --- |
| QNAP QTS by SNMP | QNAP NAS (tested on TVS-473e and TS-251, QTS 5.2) | 5.2.0 (2026-12-13) | 8.0 | [templates/servers/qnap](templates/servers/qnap) |
| OpenSSH Debian by Zabbix agent 2 active | OpenSSH server on Debian 12 / 13 | 1.0.0 (2026-11-23) | 8.0 | [templates/servers/openssh](templates/servers/openssh) |
| NUT UPS by external check | UPS through a NUT server (tested with QNAP QTS 5.2 and APC Back-UPS XS) | 1.0.0 (2026-12-14) | 8.0 | [templates/ups/nut](templates/ups/nut) |
| SNMP D-Link DGS-1100-08 | D-Link DGS-1100-08 switch (SNMPv2c) | 2 (2026-10-24) | 7.4 | [templates/network/switches/d-link/DGS-1100-08](templates/network/switches/d-link/DGS-1100-08) |

Each template folder has its own `README.md` (requirements, macros, known issues) and `CHANGELOG.md`. Read the template's README before importing – some templates need preparation on the host or on the device (SNMP, SNMP traps, agent configuration).

### How to import

1. Open the template folder, click the `.yaml` file and use **Download raw file** (download icon on the right).
2. In Zabbix go to **Data collection → Templates** and click **Import** (top right).
3. Choose the downloaded `.yaml` file and click **Import**. For a first import the default options are fine. When updating to a newer version, leave **Update existing** checked so the history of existing items is kept; see the template's CHANGELOG for anything that changes on update.
4. Link the template to a host: **Data collection → Hosts → (host) → Templates → Select**.
5. Complete the host or device preparation described in the template's README.

A template exported from an older Zabbix version (e.g. 7.4) can be imported into a newer one (e.g. 8.0).

### License

MIT – see [LICENSE](LICENSE).

---

## Polski

### Szablony

| Szablon | Urządzenie / usługa | Wersja | Zabbix | Folder |
| --- | --- | --- | --- | --- |
| QNAP QTS by SNMP | NAS QNAP (testowany na TVS-473e i TS-251, QTS 5.2) | 5.2.0 (2026-12-13) | 8.0 | [templates/servers/qnap](templates/servers/qnap) |
| OpenSSH Debian by Zabbix agent 2 active | Serwer OpenSSH na Debianie 12 / 13 | 1.0.0 (2026-11-23) | 8.0 | [templates/servers/openssh](templates/servers/openssh) |
| NUT UPS by external check | UPS przez serwer NUT (testowany z QNAP QTS 5.2 i APC Back-UPS XS) | 1.0.0 (2026-12-14) | 8.0 | [templates/ups/nut](templates/ups/nut) |
| SNMP D-Link DGS-1100-08 | Przełącznik D-Link DGS-1100-08 (SNMPv2c) | 2 (2026-10-24) | 7.4 | [templates/network/switches/d-link/DGS-1100-08](templates/network/switches/d-link/DGS-1100-08) |

Każdy folder szablonu ma własny `README.md` (wymagania, makra, znane problemy) i `CHANGELOG.md`. Przed importem przeczytaj README szablonu – niektóre szablony wymagają przygotowania hosta lub urządzenia (SNMP, pułapki SNMP, konfiguracja agenta).

### Jak zaimportować

1. Otwórz folder szablonu, kliknij plik `.yaml` i użyj **Download raw file** (ikona pobierania po prawej).
2. W Zabbixie przejdź do **Data collection → Templates** i kliknij **Import** (prawy górny róg).
3. Wybierz pobrany plik `.yaml` i kliknij **Import**. Przy pierwszym imporcie domyślne opcje są w porządku. Przy aktualizacji do nowszej wersji zostaw zaznaczone **Update existing**, żeby zachować historię istniejących elementów; co zmienia się przy aktualizacji, opisuje CHANGELOG szablonu.
4. Podłącz szablon do hosta: **Data collection → Hosts → (host) → Templates → Select**.
5. Wykonaj przygotowanie hosta lub urządzenia opisane w README szablonu.

Szablon wyeksportowany ze starszej wersji Zabbixa (np. 7.4) można zaimportować do nowszej (np. 8.0).

### Licencja

MIT – zobacz [LICENSE](LICENSE).
