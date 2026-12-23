# snmp-scraper

A profile-driven SNMP telemetry scraper, local subnet discovery tool, and real-time terminal monitor written in pure [ucode](https://mein.io) for OpenWrt routers. Built on top of [`ucode-mod-snmp-client`](../ucode-mod-snmp-client), it normalizes hardware metadata, interface counters, wireless radio stats, and PoE metrics across heterogeneous network gear into a consistent JSON schema.

## Features

* **Automatic Device Fingerprinting:** Detects device profiles automatically and falls back seamlessly from SNMPv2c to SNMPv1. See [Device Profiles](PROFILES.md) for the full list of supported hardware and detection priorities.
* **Normalized Metadata & Units:** Standardizes `hostname`, `model`, `model_name`, `firmware`, `kernel`, `wireless` (`mode` and `ssid`), `sys_uptime` (days), `temp` (°C), `if_speed` (kbps), and 64-bit interface byte counters. See the [Standardized Metric Matrix](METRICS.md) for all fields, types, and units.
* **Local Subnet Discovery (`snmpdiscover`):** Queries local non-`/32` IPv4 interfaces and directly attached routes via netlink (`rtnl`), sweeps hosts in parallel for SNMPv1/v2c responses, and maps each responder to its matching profile.
* **Live Multi-Host Monitor (`snmpmon`):** Polls one or more hosts (`host[:iface_or_peer]`), handles 32-bit counter wraparound, renders rolling Unicode sparkline throughput graphs in the terminal, and prints a session summary table upon `Ctrl+C`.

## Package Layout

```text
/usr/share/ucode/
├── snmp-scraper.uc             # Profile loader, metric scraper, scaling/labeling engine, and discover()
└── snmp-scraper/
    ├── metadata.uc             # Device fingerprinting, SNMPv1/v2c fallback, and metadata extraction
    ├── tracker.uc              # Interface/peer auto-selection, counter delta math, and session statistics
    └── ui.uc                   # Terminal sparklines, rate formatting, ASCII tables, and dashboard/summary UI
/etc/snmp-scraper/
└── *.json                      # Device profile definitions
/usr/bin/
├── snmpscrape                  # CLI tool for scraping a single host to JSON
├── snmpdiscover                # CLI tool for local subnet SNMP discovery (table or JSON)
└── snmpmon                     # CLI tool for real-time terminal throughput monitoring
```

## Dependencies

* `ucode`
* `ucode-mod-rtnl`
* `ucode-mod-snmp-client`

## CLI Usage

### 1. Scrape a Device (`snmpscrape`)
```sh
# Auto-detect profile and SNMP version
snmpscrape 10.31.202.2

# Specify a custom community string, force a profile, or enable debug tracing
snmpscrape 10.31.134.98 -c public -p edgeswitch -d
```

### 2. Discover Local SNMP Devices (`snmpdiscover`)
```sh
# Print a formatted table of reachable SNMP devices on local non-/32 subnets
snmpdiscover

# Restrict discovery to a specific interface or output raw JSON
snmpdiscover -i br-mgmt
snmpdiscover -j
```

### 3. Live Throughput Monitor (`snmpmon`)
```sh
# List all monitorable wireless links and switch/router interfaces on one or more hosts
snmpmon --list 10.31.6.10 10.31.202.2

# Monitor live TX/RX throughput (auto-selects active wireless peer or busiest port; press Ctrl+C for summary)
snmpmon 10.31.202.2

# Monitor specific interfaces/peers across multiple hosts with a 2-second interval
snmpmon 10.31.6.10:wlan0 "10.31.134.98:Core airfiber" 10.31.202.2 -i 2
```

## Documentation

* **[PROFILES.md](PROFILES.md)** — Supported device profiles, priority evaluation order, and JSON profile schema.
* **[METRICS.md](METRICS.md)** — Complete standardized metric matrix, data types, units, and per-profile coverage.

## License

GPL-2.0-only
