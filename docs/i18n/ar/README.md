# إحصائيات SNMP لـ BIND9

[![CI](https://github.com/somethingwithproof/snmp-bind9-statistics/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/somethingwithproof/snmp-bind9-statistics/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/somethingwithproof/snmp-bind9-statistics)](https://github.com/somethingwithproof/snmp-bind9-statistics/releases)
[![License](https://img.shields.io/badge/license-MIT-blue)](../../../LICENSE)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/somethingwithproof/snmp-bind9-statistics/badge)](https://scorecard.dev/viewer/?uri=github.com/somethingwithproof/snmp-bind9-statistics)

**Languages:** [English](../../../README.md) · [Deutsch](../de/README.md) · [Español](../es/README.md) · [Français](../fr/README.md) · [Italiano](../it/README.md) · [Português (BR)](../pt-BR/README.md) · [Nederlands](../nl/README.md) · [Русский](../ru/README.md) · [Українська](../uk/README.md) · [日本語](../ja/README.md) · [한국어](../ko/README.md) · [简体中文](../zh-CN/README.md) · [繁體中文](../zh-TW/README.md) · **العربية** · [हिन्दी](../hi/README.md) · [Polski](../pl/README.md) · [Türkçe](../tr/README.md) · [Svenska](../sv/README.md) · [Tiếng Việt](../vi/README.md) · [Bahasa Indonesia](../id/README.md)

<details><summary>More languages (25 African &amp; Asian locales)</summary>

[Afrikaans](../af-ZA/README.md) · [አማርኛ](../am-ET/README.md) · [العربية (مصر)](../ar-EG/README.md) · [العربية (المغرب)](../ar-MA/README.md) · [বাংলা](../bn/README.md) · [فارسی](../fa/README.md) · [Filipino](../fil/README.md) · [Français (Maroc)](../fr-MA/README.md) · [Français (Sénégal)](../fr-SN/README.md) · [Hausa](../ha-NG/README.md) · [עברית](../he/README.md) · [Igbo](../ig-NG/README.md) · [Malagasy](../mg-MG/README.md) · [मराठी](../mr/README.md) · [Bahasa Melayu](../ms/README.md) · [Kinyarwanda](../rw-RW/README.md) · [Soomaali](../so-SO/README.md) · [Kiswahili](../sw-KE/README.md) · [தமிழ்](../ta/README.md) · [తెలుగు](../te/README.md) · [ไทย](../th/README.md) · [اردو](../ur/README.md) · [isiXhosa](../xh-ZA/README.md) · [Yorùbá](../yo-NG/README.md) · [isiZulu](../zu-ZA/README.md)

</details>

حل مراقبة شامل قائم على لغة Perl لخوادم DNS من نوع BIND9، يتيح عرض الإحصائيات عبر بروتوكول SNMP للتكامل مع أنظمة مراقبة الشبكات.

## 🚀 نظرة عامة

أداة SNMP BIND9 Statistics هي أداة تسد الفجوة بين الإحصائيات المدمجة في BIND9 والبنية التحتية للمراقبة القائمة على SNMP. تجمع الأداة مقاييس خادم DNS التفصيلية باستخدام `rndc stats` وتعرضها عبر SNMP، مما يتيح تكاملاً سلساً مع منصات المراقبة مثل Nagios وZabbix وPRTG وغيرها.

## ✨ الميزات

- 📊 **جمع شامل للإحصائيات**
  - أنواع الاستعلامات (A وAAAA وMX وPTR وTXT وغيرها)
  - رموز الاستجابة ومعدلات الأخطاء
  - مقاييس أداء المحلل (Resolver)

- 🔄 **استطلاع ذكي**
  - فترات استطلاع قابلة للتكوين
  - آلية تخزين مؤقت لتقليل الحمل على النظام
  - إمكانية فرض التحديث

- 🛡️ **جاهز لبيئات المؤسسات**
  - دعم SNMP v2c
  - معالجة شاملة للأخطاء
  - تسجيل تفصيلي باستخدام Log4perl
  - معالجة الإشارات للإيقاف السلس

- 🔧 **تكوين مرن**
  - ملفات تكوين بتنسيق INI

## 📋 المتطلبات

### متطلبات النظام

- **نظام التشغيل**: Linux/Unix مع BIND9
- **Perl**: الإصدار 5.10 أو أحدث
- **BIND9**: مع تكوين `rndc` وعمله بشكل سليم
- **الصلاحيات**: صلاحية القراءة لملف إحصائيات BIND9

### وحدات Perl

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

## 📦 التثبيت

### من GitHub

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

### باستخدام Makefile.PL

```bash
perl Makefile.PL
make
make test
sudo make install
```

## ⚙️ التكوين

أنشئ ملف تكوين باسم `config.ini`:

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

## 🚀 الاستخدام

### الاستخدام الأساسي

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

### التوطين

تدعم تعليمات استخدام سطر الأوامر وتشخيصات السجلات 45 لغة وإعداداً محلياً (`en`, `de`, `es`, `fr`, `it`, `pt-BR`, `nl`, `ru`, `uk`, `ja`, `ko`, `zh-CN`, `zh-TW`, `ar`, `hi`, `pl`, `tr`, `sv`, `vi`, `id`, `af-ZA`, `am-ET`, `ar-EG`, `ar-MA`, `fr-MA`, `fr-SN`, `ha-NG`, `ig-NG`, `mg-MG`, `rw-RW`, `so-SO`, `sw-KE`, `xh-ZA`, `yo-NG`, `zu-ZA`, `bn`, `fa`, `he`, `mr`, `ta`, `te`, `th`, `ur`, `ms`, `fil`) دون أي تبعيات CPAN خارجية عبر `SNMP::BIND9::I18n`. يراعي حل اللغة الخيار `--lang`، ثم `LC_ALL` و`LC_MESSAGES` و`LANG`، مع الرجوع إلى `en` عند التعذر. وتبقى معرفات SNMP OID ورموز البروتوكول والقيم الرقمية للمقاييس دون تغيير عبر جميع اللغات.

### التشغيل كخدمة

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

## 📊 تعيين معرفات SNMP OID

تستخدم الأداة بنية OID التالية:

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

### الاستعلام عبر SNMP

```bash
# Get all statistics
snmpwalk -v2c -c public localhost 1.3.6.1.4.1.99999.1

# Get specific statistic
snmpget -v2c -c public localhost 1.3.6.1.4.1.99999.1.1.1

# Get query type statistics
snmpwalk -v2c -c public localhost 1.3.6.1.4.1.99999.1.1
```

## 🧪 الاختبار

### اختبارات الوحدة

```bash
# Run all unit tests
prove -r t/unit

# Run specific test file
prove t/unit/01_statistics.t

# Run with verbose output
prove -v t/unit/*.t
```

### اختبارات التكامل

```bash
# Uses snmpd, snmpget and snmpwalk when they are installed
prove -r t/integration

# Test SNMP functionality
perl t/integration/02_snmp.t
```

### الاختبار اليدوي

```bash
# Test statistics collection
perl -I lib -MData::Dumper -e 'use SNMP::BIND9::Statistics; my $s = SNMP::BIND9::Statistics->new(); print Dumper($s->get_all_stats());'

# Test SNMP agent
snmpwalk -v2c -c public localhost 1.3.6.1.4.1.99999.1
```

## 🔍 التكامل مع أنظمة المراقبة

### Nagios/Icinga

```bash
# Check plugin example
check_snmp -H localhost -C public -o 1.3.6.1.4.1.99999.1.2.5 -w 100 -c 200
```

### مستشعر PRTG المخصص

استخدم مستشعر SNMP Custom Advanced مع معرفات OID المقدمة

## 🐛 استكشاف الأخطاء وإصلاحها

### المشكلات الشائعة

1. **رفض الإذن على ملف الإحصائيات**

   ```bash
   # Check file permissions
   ls -l /var/cache/bind/named.stats

   # Fix permissions
   sudo chown bind:bind /var/cache/bind/named.stats
   ```

2. **إخفاق أمر rndc**

   ```bash
   # Test rndc manually
   rndc stats

   # Check rndc configuration
   rndc-confgen -a
   ```

### وضع التصحيح

```bash
# Run with debug logging
printf 'get\n.1.3.6.1.4.1.99999.1.1.1\n' | perl bin/snmp_bind9_stats.pl --config=config.ini

# Check log output
tail -f /var/log/bind9-snmp.log
```

## 📈 اعتبارات الأداء

- **فترة الاستطلاع**: الافتراضي 300 ثانية، اضبطها وفق احتياجات المراقبة
- **مدة التخزين المؤقت**: تُخزن الإحصائيات مؤقتاً بين عمليات الاستطلاع لتقليل الحمل
- **عمليات الإدخال والإخراج للملفات**: يُقرأ ملف الإحصائيات عند الحاجة فقط
- **استخدام الذاكرة**: عادةً أقل من 20MB RSS
- **استخدام المعالج**: ضئيل جداً، مع ارتفاع طفيف فقط أثناء جمع الإحصائيات

## 🤝 المساهمة

المساهمات مرحب بها! لا تتردد في إرسال طلب سحب (Pull Request).

1. انسخ المستودع (Fork)
2. أنشئ فرع الميزة الخاص بك (`git checkout -b feature/amazing-feature`)
3. أودِع تغييراتك (`git commit -m 'feat: add amazing feature'`)
4. ادفع إلى الفرع (`git push origin feature/amazing-feature`)
5. افتح طلب سحب (Pull Request)

### إعداد بيئة التطوير

```bash
# Install development dependencies
cpanm Test::More Test::Pod Test::Pod::Coverage

# Run full test suite
make test

# Check code coverage
cover -test
```

## 📄 الترخيص

هذا المشروع مرخص بموجب رخصة MIT. راجع ملف [LICENSE](../../../LICENSE) للتفاصيل.

## 🔒 الأمان

يرجى الاطلاع على [سياسة الأمان](../../../SECURITY.md) للحصول على تفاصيل حول الإبلاغ عن الثغرات الأمنية.

## 👨💻 المؤلف

**Thomas Vincent**

- GitHub: [@thomasvincent](https://github.com/thomasvincent)

## 🙏 الشكر والتقدير

- فريق تطوير BIND9 على خادم DNS الممتاز
- مجتمع Perl على وحدات SNMP القوية
- المساهمين ومستخدمي هذا المشروع

## 📚 الموارد

- [وثائق BIND9](https://bind9.readthedocs.io/)
- [snmpd.conf(5), pass_persist](http://www.net-snmp.org/docs/man/snmpd.conf.html)
- [سجل SNMP OID](http://www.oid-info.com/)
- [ويكي المشروع](https://github.com/somethingwithproof/snmp-bind9-statistics/wiki)

## 🗺️ خارطة الطريق

- [ ] بديل مصدر Prometheus (Prometheus exporter)
- [ ] لوحة تحكم إحصائيات عبر الويب
- [ ] دعم حاويات Docker
- [ ] نص تثبيت تلقائي
- [ ] جمع مقاييس الأداء
- [ ] تخزين البيانات التاريخية
- [ ] تكوين عتبات التنبيه

---

لمزيد من المعلومات أو للإبلاغ عن الأخطاء أو لطلب الميزات، يرجى زيارة [مستودع GitHub](https://github.com/somethingwithproof/snmp-bind9-statistics).
