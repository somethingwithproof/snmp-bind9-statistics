# Takwimu za SNMP za BIND9

[![CI](https://github.com/somethingwithproof/snmp-bind9-statistics/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/somethingwithproof/snmp-bind9-statistics/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/somethingwithproof/snmp-bind9-statistics)](https://github.com/somethingwithproof/snmp-bind9-statistics/releases)
[![License](https://img.shields.io/badge/license-MIT-blue)](../../../LICENSE)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/somethingwithproof/snmp-bind9-statistics/badge)](https://scorecard.dev/viewer/?uri=github.com/somethingwithproof/snmp-bind9-statistics)

**Languages:** [English](../../../README.md) · [Deutsch](../de/README.md) · [Español](../es/README.md) · [Français](../fr/README.md) · [Italiano](../it/README.md) · [Português (BR)](../pt-BR/README.md) · [Nederlands](../nl/README.md) · [Русский](../ru/README.md) · [Українська](../uk/README.md) · [日本語](../ja/README.md) · [한국어](../ko/README.md) · [简体中文](../zh-CN/README.md) · [繁體中文](../zh-TW/README.md) · [العربية](../ar/README.md) · [हिन्दी](../hi/README.md) · [Polski](../pl/README.md) · [Türkçe](../tr/README.md) · [Svenska](../sv/README.md) · [Tiếng Việt](../vi/README.md) · [Bahasa Indonesia](../id/README.md)

<details><summary>More languages (25 African &amp; Asian locales)</summary>

[Afrikaans](../af-ZA/README.md) · [አማርኛ](../am-ET/README.md) · [العربية (مصر)](../ar-EG/README.md) · [العربية (المغرب)](../ar-MA/README.md) · [বাংলা](../bn/README.md) · [فارسی](../fa/README.md) · [Filipino](../fil/README.md) · [Français (Maroc)](../fr-MA/README.md) · [Français (Sénégal)](../fr-SN/README.md) · [Hausa](../ha-NG/README.md) · [עברית](../he/README.md) · [Igbo](../ig-NG/README.md) · [Malagasy](../mg-MG/README.md) · [मराठी](../mr/README.md) · [Bahasa Melayu](../ms/README.md) · [Kinyarwanda](../rw-RW/README.md) · [Soomaali](../so-SO/README.md) · **Kiswahili** · [தமிழ்](../ta/README.md) · [తెలుగు](../te/README.md) · [ไทย](../th/README.md) · [اردو](../ur/README.md) · [isiXhosa](../xh-ZA/README.md) · [Yorùbá](../yo-NG/README.md) · [isiZulu](../zu-ZA/README.md)

</details>

Suluhisho kamili la ufuatiliaji linalotegemea Perl kwa seva za DNS za BIND9 ambalo huonyesha takwimu kupitia SNMP kwa ajili ya kuunganishwa na mifumo ya ufuatiliaji wa mtandao.

## 🚀 Muhtasari

SNMP BIND9 Statistics ni zana inayounganisha takwimu za ndani za BIND9 na miundombinu ya ufuatiliaji inayotegemea SNMP. Hukusanya vipimo vya kina vya seva ya DNS kwa kutumia `rndc stats` na kuvionyesha kupitia SNMP, na kuwezesha uunganishaji rahisi na mifumo ya ufuatiliaji kama Nagios, Zabbix, PRTG, na mingineyo.

## ✨ Vipengele

- 📊 **Ukusanyaji Kamili wa Takwimu**
  - Aina za maombi (A, AAAA, MX, PTR, TXT, n.k.)
  - Misimbo ya majibu na viwango vya hitilafu
  - Vipimo vya utendakazi wa kitatuzi

- 🔄 **Uchunguzi Mahiri**
  - Vipindi vya uchunguzi vinavyoweza kusanidiwa
  - Mbinu ya kache kupunguza mzigo wa mfumo
  - Uwezo wa kulazimisha usasishaji

- 🛡️ **Tayari kwa Matumizi ya Biashara**
  - Usaidizi wa SNMP v2c
  - Ushughulikiaji wa kina wa hitilafu
  - Uwekaji kumbukumbu wa kina kwa kutumia Log4perl
  - Ushughulikiaji wa ishara kwa ajili ya kuzima kwa utaratibu

- 🔧 **Usanidi Unaonyumbulika**
  - Faili za usanidi za muundo wa INI

## 📋 Mahitaji

### Mahitaji ya Mfumo

- **Mfumo wa Uendeshaji**: Linux/Unix yenye BIND9
- **Perl**: Toleo la 5.10 au jipya zaidi
- **BIND9**: Ikiwa na `rndc` iliyosanidiwa na inayofanya kazi
- **Ruhusa**: Ruhusa ya kusoma faili ya takwimu ya BIND9

### Moduli za Perl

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

## 📦 Usakinishaji

### Kutoka GitHub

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

### Kwa Kutumia Makefile.PL

```bash
perl Makefile.PL
make
make test
sudo make install
```

## ⚙️ Usanidi

Unda faili ya usanidi `config.ini`:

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

## 🚀 Matumizi

### Matumizi ya Msingi

```bash
# Run with default configuration
./bin/snmp_bind9_stats.pl

# Specify custom configuration file
./bin/snmp_bind9_stats.pl --config=/etc/bind9-snmp/config.ini

# Display help
./bin/snmp_bind9_stats.pl --help

# Show version
./bin/snmp_bind9_stats.pl --version

# Display localized CLI help (supports 45 locales via --lang or LC_ALL/LC_MESSAGES/LANG)
./bin/snmp_bind9_stats.pl --lang=de --help
```

### Ujanibishaji

Matumizi ya CLI na uchunguzi wa kumbukumbu yanasaidia lugha 45 (`en`, `de`, `es`, `fr`, `it`, `pt-BR`, `nl`, `ru`, `uk`, `ja`, `ko`, `zh-CN`, `zh-TW`, `ar`, `hi`, `pl`, `tr`, `sv`, `vi`, `id`, `af-ZA`, `am-ET`, `ar-EG`, `ar-MA`, `fr-MA`, `fr-SN`, `ha-NG`, `ig-NG`, `mg-MG`, `rw-RW`, `so-SO`, `sw-KE`, `xh-ZA`, `yo-NG`, `zu-ZA`, `bn`, `fa`, `he`, `mr`, `ta`, `te`, `th`, `ur`, `ms`, `fil`) bila utegemezi wa nje wa CPAN kupitia `SNMP::BIND9::I18n`. Uchaguzi huheshimu `--lang`, kisha `LC_ALL`, `LC_MESSAGES`, na `LANG`, na kurejea kwenye `en`. OID za SNMP, tokeni za itifaki, na thamani za nambari za vipimo hubaki bila kubadilika katika lugha zote.

### Kuendesha kama Huduma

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

## 📊 Upangaji wa SNMP OID

Zana hutumia muundo ufuatao wa OID:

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

### Kuuliza kupitia SNMP

```bash
# Get all statistics
snmpwalk -v2c -c public localhost 1.3.6.1.4.1.99999.1

# Get specific statistic
snmpget -v2c -c public localhost 1.3.6.1.4.1.99999.1.1.1

# Get query type statistics
snmpwalk -v2c -c public localhost 1.3.6.1.4.1.99999.1.1
```

## 🧪 Majaribio

### Majaribio ya Sehemu

```bash
# Run all unit tests
prove -r t/unit

# Run specific test file
prove t/unit/01_statistics.t

# Run with verbose output
prove -v t/unit/*.t
```

### Majaribio ya Muunganisho

```bash
# Uses snmpd, snmpget and snmpwalk when they are installed
prove -r t/integration

# Test SNMP functionality
perl t/integration/02_snmp.t
```

### Majaribio ya Kawaida

```bash
# Test statistics collection
perl -I lib -MData::Dumper -e 'use SNMP::BIND9::Statistics; my $s = SNMP::BIND9::Statistics->new(); print Dumper($s->get_all_stats());'

# Test SNMP agent
snmpwalk -v2c -c public localhost 1.3.6.1.4.1.99999.1
```

## 🔍 Uunganishaji wa Ufuatiliaji

### Nagios/Icinga

```bash
# Check plugin example
check_snmp -H localhost -C public -o 1.3.6.1.4.1.99999.1.2.5 -w 100 -c 200
```

### Kihisi Maalum cha PRTG

Tumia kihisi cha SNMP Custom Advanced pamoja na OID zilizotolewa

## 🐛 Utatuzi wa Matatizo

### Matatizo ya Kawaida

1. **Ruhusa Imekataliwa kwenye Faili ya Takwimu**

   ```bash
   # Kagua ruhusa za faili
   ls -l /var/cache/bind/named.stats

   # Rekebisha ruhusa
   sudo chown bind:bind /var/cache/bind/named.stats
   ```

2. **Amri ya rndc Inashindwa**

   ```bash
   # Jaribu rndc moja kwa moja
   rndc stats

   # Kagua usanidi wa rndc
   rndc-confgen -a
   ```

### Hali ya Uchunguzi

```bash
# Run with debug logging
printf 'get\n.1.3.6.1.4.1.99999.1.1.1\n' | perl bin/snmp_bind9_stats.pl --config=config.ini

# Check log output
tail -f /var/log/bind9-snmp.log
```

## 📈 Mazingatio ya Utendakazi

- **Muda wa Uchunguzi**: Chaguo-msingi ni sekunde 300, rekebisha kulingana na mahitaji ya ufuatiliaji
- **Muda wa Kache**: Takwimu huhifadhiwa kwenye kache kati ya uchunguzi ili kupunguza mzigo
- **Uendeshaji wa Faili**: Faili ya takwimu husomwa tu inapohitajika
- **Matumizi ya Kumbukumbu**: Kwa kawaida chini ya 20MB RSS
- **Matumizi ya CPU**: Ndogo sana, huongezeka tu wakati wa ukusanyaji wa takwimu

## 🤝 Kuchangia

Michango inakaribishwa! Tafadhali jisikie huru kuwasilisha Pull Request.

1. Tengeneza nakala ya hazina
2. Unda tawi lako la kipengele (`git checkout -b feature/amazing-feature`)
3. Weka mabadiliko yako kwenye commit (`git commit -m 'feat: add amazing feature'`)
4. Sukuma kwenye tawi (`git push origin feature/amazing-feature`)
5. Fungua Pull Request

### Usanidi wa Uendelezaji

```bash
# Install development dependencies
cpanm Test::More Test::Pod Test::Pod::Coverage

# Run full test suite
make test

# Check code coverage
cover -test
```

## 📄 Leseni

Mradi huu umeidhinishwa chini ya Leseni ya MIT - tazama faili ya [LICENSE](../../../LICENSE) kwa maelezo zaidi.

## 🔒 Usalama

Tafadhali tazama [Sera yetu ya Usalama](../../../SECURITY.md) kwa maelezo kuhusu kuripoti udhaifu wa kiusalama.

## 👨💻 Mwandishi

**Thomas Vincent**

- GitHub: [@thomasvincent](https://github.com/thomasvincent)

## 🙏 Shukrani

- Timu ya uendelezaji ya BIND9 kwa seva bora ya DNS
- Jumuiya ya Perl kwa moduli imara za SNMP
- Wachangiaji na watumiaji wa mradi huu

## 📚 Rasilimali

- [Nyaraka za BIND9](https://bind9.readthedocs.io/)
- [snmpd.conf(5), pass_persist](http://www.net-snmp.org/docs/man/snmpd.conf.html)
- [Sajili ya SNMP OID](http://www.oid-info.com/)
- [Wiki ya Mradi](https://github.com/somethingwithproof/snmp-bind9-statistics/wiki)

## 🗺️ Ramani ya Njia

- [ ] Mbadala wa Prometheus exporter
- [ ] Dashibodi ya wavuti ya takwimu
- [ ] Usaidizi wa kontena ya Docker
- [ ] Hati ya usakinishaji otomatiki
- [ ] Ukusanyaji wa vipimo vya utendakazi
- [ ] Uhifadhi wa data ya kihistoria
- [ ] Usanidi wa viwango vya arifa

---

Kwa maelezo zaidi, kuripoti hitilafu, au kuomba vipengele vipya, tafadhali tembelea [hazina ya GitHub](https://github.com/somethingwithproof/snmp-bind9-statistics).
