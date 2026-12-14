#!/bin/sh
# nut_ups.sh - read all variables of a NUT UPS for Zabbix (external check)
# Usage:   nut_ups.sh <ups_name> <host> [port]
# Example: nut_ups.sh qnapups 192.168.0.101 3493
exec /usr/bin/upsc "${1}@${2}:${3:-3493}" 2>&1
