# SNMP BIND9 Statistics

[![CI](https://github.com/somethingwithproof/snmp-bind9-statistics/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/somethingwithproof/snmp-bind9-statistics/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/somethingwithproof/snmp-bind9-statistics)](https://github.com/somethingwithproof/snmp-bind9-statistics/releases)
[![License](https://img.shields.io/badge/license-MIT-blue)](./LICENSE)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/somethingwithproof/snmp-bind9-statistics/badge)](https://scorecard.dev/viewer/?uri=github.com/somethingwithproof/snmp-bind9-statistics)

**Languages:** **English** · [Deutsch](docs/i18n/de/README.md) · [Español](docs/i18n/es/README.md) · [Français](docs/i18n/fr/README.md) · [Italiano](docs/i18n/it/README.md) · [Português (BR)](docs/i18n/pt-BR/README.md) · [Nederlands](docs/i18n/nl/README.md) · [Русский](docs/i18n/ru/README.md) · [Українська](docs/i18n/uk/README.md) · [日本語](docs/i18n/ja/README.md) · [한국어](docs/i18n/ko/README.md) · [简体中文](docs/i18n/zh-CN/README.md) · [繁體中文](docs/i18n/zh-TW/README.md) · [العربية](docs/i18n/ar/README.md) · [हिन्दी](docs/i18n/hi/README.md) · [Polski](docs/i18n/pl/README.md) · [Türkçe](docs/i18n/tr/README.md) · [Svenska](docs/i18n/sv/README.md) · [Tiếng Việt](docs/i18n/vi/README.md) · [Bahasa Indonesia](docs/i18n/id/README.md)

<details><summary>More languages (28 locales)</summary>

[Afrikaans](docs/i18n/af-ZA/README.md) · [አማርኛ](docs/i18n/am-ET/README.md) · [العربية (مصر)](docs/i18n/ar-EG/README.md) · [العربية (المغرب)](docs/i18n/ar-MA/README.md) · [বাংলা](docs/i18n/bn/README.md) · [Bosanski](docs/i18n/bs/README.md) · [فارسی](docs/i18n/fa/README.md) · [Filipino](docs/i18n/fil/README.md) · [Français (Maroc)](docs/i18n/fr-MA/README.md) · [Français (Sénégal)](docs/i18n/fr-SN/README.md) · [Hausa](docs/i18n/ha-NG/README.md) · [עברית](docs/i18n/he/README.md) · [Hrvatski](docs/i18n/hr/README.md) · [Igbo](docs/i18n/ig-NG/README.md) · [Malagasy](docs/i18n/mg-MG/README.md) · [मराठी](docs/i18n/mr/README.md) · [Bahasa Melayu](docs/i18n/ms/README.md) · [Kinyarwanda](docs/i18n/rw-RW/README.md) · [Soomaali](docs/i18n/so-SO/README.md) · [Српски](docs/i18n/sr/README.md) · [Kiswahili](docs/i18n/sw-KE/README.md) · [தமிழ்](docs/i18n/ta/README.md) · [తెలుగు](docs/i18n/te/README.md) · [ไทย](docs/i18n/th/README.md) · [اردو](docs/i18n/ur/README.md) · [isiXhosa](docs/i18n/xh-ZA/README.md) · [Yorùbá](docs/i18n/yo-NG/README.md) · [isiZulu](docs/i18n/zu-ZA/README.md)

</details>

A comprehensive Perl-based monitoring solution for BIND9 DNS servers that exposes statistics via SNMP for integration with network monitoring systems.

## 🚀 Overview

SNMP BIND9 Statistics is a tool that bridges the gap between BIND9's built-in statistics and SNMP-based monitoring infrastructure. It collects detailed DNS server metrics using `rndc stats` and exposes them through SNMP, enabling seamless integration with monitoring platforms like Nagios, Zabbix, PRTG, and others.

## ✨ Features

- 📊 **Comprehensive Statistics Collection**
  - Query types (A, AAAA, MX, PTR, TXT, etc.)
  - Response codes and error rates
  - Resolver performance metrics

- 🔄 **Intelligent Polling**
  - Configurable polling intervals
  - Caching mechanism to reduce system load
  - Force refresh capability

- 🛡️ **Enterprise-Ready**
  - SNMP v2c support
  - Comprehensive error handling
  - Detailed logging with Log4perl
  - Signal handling for graceful shutdown

- 🔧 **Flexible Configuration**
  - INI-based configuration files

## 📋 Requirements

### System Requirements

- **Operating System**: Linux/Unix with BIND9
- **Perl**: Version 5.10 or higher
- **BIND9**: With `rndc` configured and operational
- **Privileges**: Read access to BIND9 statistics file

### Perl Modules

```bash
# Required modules
Config::IniFiles
File::Slurp
Log::Log4perl
FindBin
Time::HiRes
Scalar::Util
POSIX

# Test modules (for development)
Test::More
File::Temp
```

## 📦 Installation

### From GitHub

```bash
# Clone the repository
git clone https://github.com/somethingwithproof/snmp-bind9-statistics.git
cd snmp-bind9-statistics

# Install Perl dependencies using CPAN
cpan Config::IniFiles File::Slurp Log::Log4perl

# Or using cpanm (recommended)
cpanm Config::IniFiles File::Slurp Log::Log4perl

# Install net-snmp, for example on Debian and Ubuntu
sudo apt install snmpd snmp

# Make the script executable
chmod +x bin/snmp_bind9_stats.pl
```

### Using Makefile.PL

```bash
perl Makefile.PL
make
make test
sudo make install
```

## ⚙️ Configuration

Create a configuration file `config.ini`:

```ini
[general]
# Path to BIND9 statistics file
stats_file = /var/cache/bind/named.stats

# Command to generate statistics
rndc_command = rndc stats

# Logging level (DEBUG, INFO, WARN, ERROR)
log_level = INFO

# Log file. Without it, messages are only shown when run in a terminal.
log_file = /var/log/bind9-snmp.log

# Statistics polling interval in seconds
poll_interval = 300
```

## 🚀 Usage

### Basic Usage

```bash
# Run with default configuration
./bin/snmp_bind9_stats.pl

# Specify custom configuration file
./bin/snmp_bind9_stats.pl --config=/etc/bind9-snmp/config.ini

# Display help
./bin/snmp_bind9_stats.pl --help

# Show version
./bin/snmp_bind9_stats.pl --version

# Display localized CLI help (supports 48 locales via --lang or LC_ALL/LC_MESSAGES/LANG)
./bin/snmp_bind9_stats.pl --lang=de --help
```

### Localization

CLI usage and log diagnostics support 48 locales (`en`, `de`, `es`, `fr`, `it`, `pt-BR`, `nl`, `ru`, `uk`, `ja`, `ko`, `zh-CN`, `zh-TW`, `ar`, `hi`, `pl`, `tr`, `sv`, `vi`, `id`, `af-ZA`, `am-ET`, `ar-EG`, `ar-MA`, `fr-MA`, `fr-SN`, `ha-NG`, `ig-NG`, `mg-MG`, `rw-RW`, `so-SO`, `sw-KE`, `xh-ZA`, `yo-NG`, `zu-ZA`, `bn`, `fa`, `he`, `mr`, `ta`, `te`, `th`, `ur`, `ms`, `fil`, `bs`, `hr`, `sr`) with zero external CPAN dependencies via `SNMP::BIND9::I18n`. Resolution honors `--lang`, then `LC_ALL`, `LC_MESSAGES`, and `LANG`, falling back to `en`. SNMP OIDs, protocol tokens, and numeric metric values remain unchanged across all locales.

### Running as a Service

```bash
# net-snmp's snmpd starts the script and answers SNMP requests for it.
# Add this line to /etc/snmp/snmpd.conf, with your own paths:
#
#   pass_persist .1.3.6.1.4.1.99999.1 /usr/bin/env LC_ALL=C /usr/local/bin/snmp_bind9_stats.pl --config=/etc/bind9-snmp/config.ini
#
# The community, address and access rules are set in the same file. On Debian and
# Ubuntu the community "public" only sees the system group, so also add:
#
#   view systemonly included .1.3.6.1.4.1.99999.1
sudo systemctl restart snmpd

# The user snmpd runs as (Debian-snmp on Debian and Ubuntu) must be able to run
# the rndc command, read the statistics file and write the log file.
sudo -u Debian-snmp rndc stats

# BIND adds to the statistics file on every poll and never shortens it.
# Rotate it, for example with logrotate.
```

## 📊 SNMP OID Mapping

The tool uses the following OID structure:

```text
Base OID: 1.3.6.1.4.1.99999.1

Query Statistics (1.3.6.1.4.1.99999.1.1.*)
├── .1 = incoming_queries_A
├── .2 = incoming_queries_AAAA
├── .3 = incoming_queries_NS
├── .4 = incoming_queries_MX
├── .5 = incoming_queries_PTR
├── .6 = incoming_queries_TXT
├── .7 = incoming_queries_SOA
└── .8 = incoming_queries_CNAME

Name Server Statistics (1.3.6.1.4.1.99999.1.2.*)
├── .1 = queries_resulted_in_successful_answer
├── .2 = queries_resulted_in_authoritative_answer
├── .3 = queries_resulted_in_non_authoritative_answer
├── .4 = queries_resulted_in_nxrrset
├── .5 = queries_resulted_in_SERVFAIL
├── .6 = queries_resulted_in_NXDOMAIN
├── .7 = queries_caused_recursion
└── .8 = duplicate_queries_received

Resolver Statistics (1.3.6.1.4.1.99999.1.3.*)
├── .1 = IPv4_queries_sent
├── .2 = IPv6_queries_sent
├── .3 = query_timeouts
├── .4 = other_errors_received
└── .5 = EDNS0_query_failures
```

### Querying via SNMP

```bash
# Get all statistics
snmpwalk -v2c -c public localhost 1.3.6.1.4.1.99999.1

# Get specific statistic
snmpget -v2c -c public localhost 1.3.6.1.4.1.99999.1.1.1

# Get query type statistics
snmpwalk -v2c -c public localhost 1.3.6.1.4.1.99999.1.1
```

## 🧪 Testing

### Unit Tests

```bash
# Run all unit tests
prove -r t/unit

# Run specific test file
prove t/unit/01_statistics.t

# Run with verbose output
prove -v t/unit/*.t
```

### Integration Tests

```bash
# Uses snmpd, snmpget and snmpwalk when they are installed
prove -r t/integration

# Test SNMP functionality
perl t/integration/02_snmp.t
```

### Manual Testing

```bash
# Test statistics collection
perl -I lib -MData::Dumper -e 'use SNMP::BIND9::Statistics; my $s = SNMP::BIND9::Statistics->new(); print Dumper($s->get_all_stats());'

# Test SNMP agent
snmpwalk -v2c -c public localhost 1.3.6.1.4.1.99999.1
```

## 🔍 Monitoring Integration

### Nagios/Icinga

```bash
# Check plugin example
check_snmp -H localhost -C public -o 1.3.6.1.4.1.99999.1.2.5 -w 100 -c 200
```

### PRTG Custom Sensor

Use the SNMP Custom Advanced sensor with the provided OIDs

## 🐛 Troubleshooting

### Common Issues

1. **Permission Denied on Stats File**

   ```bash
   # Check file permissions
   ls -l /var/cache/bind/named.stats

   # Fix permissions
   sudo chown bind:bind /var/cache/bind/named.stats
   ```

2. **rndc Command Fails**

   ```bash
   # Test rndc manually
   rndc stats

   # Check rndc configuration
   rndc-confgen -a
   ```

### Debug Mode

```bash
# Run with debug logging
printf 'get\n.1.3.6.1.4.1.99999.1.1.1\n' | perl bin/snmp_bind9_stats.pl --config=config.ini

# Check log output
tail -f /var/log/bind9-snmp.log
```

## 📈 Performance Considerations

- **Polling Interval**: Default 300 seconds, adjust based on monitoring needs
- **Cache Duration**: Statistics are cached between polls to reduce load
- **File I/O**: Stats file is read only when needed
- **Memory Usage**: Typically under 20MB RSS
- **CPU Usage**: Minimal, spike only during statistics collection

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'feat: add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Setup

```bash
# Install development dependencies
cpanm Test::More Test::Pod Test::Pod::Coverage

# Run full test suite
make test

# Check code coverage
cover -test
```

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🔒 Security

Please see our [Security Policy](SECURITY.md) for details on reporting vulnerabilities.

## 👨‍💻 Author

**Thomas Vincent**

- GitHub: [@thomasvincent](https://github.com/thomasvincent)

## 🙏 Acknowledgments

- BIND9 development team for the excellent DNS server
- Perl community for the robust SNMP modules
- Contributors and users of this project

## 📚 Resources

- [BIND9 Documentation](https://bind9.readthedocs.io/)
- [snmpd.conf(5), pass_persist](http://www.net-snmp.org/docs/man/snmpd.conf.html)
- [SNMP OID Registry](http://www.oid-info.com/)
- [Project Wiki](https://github.com/somethingwithproof/snmp-bind9-statistics/wiki)

## 🗺️ Roadmap

- [ ] Prometheus exporter alternative
- [ ] Web-based statistics dashboard
- [ ] Docker container support
- [ ] Automated installer script
- [ ] Performance metrics collection
- [ ] Historical data storage
- [ ] Alert threshold configuration

---

For more information, bug reports, or feature requests, please visit the [GitHub repository](https://github.com/somethingwithproof/snmp-bind9-statistics).
