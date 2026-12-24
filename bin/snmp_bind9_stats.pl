#!/usr/bin/env perl
# SPDX-FileCopyrightText: 2025-2026 Thomas Vincent <thomasvincent@gmail.com>
# SPDX-License-Identifier: MIT

use strict;
use warnings;
use 5.010;
use Getopt::Long;
use Pod::Usage;
use Config::IniFiles;
use Log::Log4perl qw(:easy);
use FindBin       qw($Bin);
use lib "$Bin/../lib";
use SNMP::BIND9::Statistics;
use SNMP::BIND9::Agent;
use SNMP::BIND9::I18n qw(format_help set_locale t);
use sigtrap           qw(handler sig_handler normal-signals);

# Version
our $VERSION = '1.0.0';

# Initialize logging
sub init_logging {
    my $log_level = shift || 'INFO';
    my $log_conf  = qq{
        log4perl.rootLogger=$log_level, SCREEN
        log4perl.appender.SCREEN=Log::Log4perl::Appender::Screen
        log4perl.appender.SCREEN.stderr=1
        log4perl.appender.SCREEN.layout=PatternLayout
        log4perl.appender.SCREEN.layout.ConversionPattern=[%d] [%p] %m%n
    };
    Log::Log4perl->init( \$log_conf );
}

# Parse command line options
sub parse_options {
    my %opts;
    GetOptions(
        'config=s' => \$opts{config},
        'lang=s'   => \$opts{lang},
        'help|?'   => \$opts{help},
        'man'      => \$opts{man},
        'version'  => \$opts{version},
    ) or pod2usage(2);

    binmode( STDOUT, ':encoding(UTF-8)' );
    binmode( STDERR, ':encoding(UTF-8)' );
    set_locale( $opts{lang} );

    if ( $opts{help} ) {
        print format_help();
        exit 0;
    }
    if ( $opts{man} ) {
        pod2usage( -exitval => 0, -verbose => 2 );
    }
    if ( $opts{version} ) {
        say t( 'cli.version_line', { version => $VERSION } );
        exit 0;
    }

    # Default config file location
    $opts{config} ||= "$Bin/../config.ini";

    return \%opts;
}

# Load configuration
sub load_config {
    my $config_file = shift;

    unless ( -f $config_file ) {
        die t( 'log.config_not_found', { file => $config_file } ), "\n";
    }

    my $cfg = Config::IniFiles->new( -file => $config_file );
    unless ($cfg) {
        die t(
            'log.config_parse_failed',
            { errors => join( "\n", $config_file, @Config::IniFiles::errors ) }
          ),
          "\n";
    }

    my %allowed = (
        log_level     => qr/^(?:ALL|TRACE|DEBUG|INFO|WARN|ERROR|FATAL|OFF)$/,
        poll_interval => qr/^[1-9]\d*$/,
    );
    for my $name ( sort keys %allowed ) {
        my $value = $cfg->val( 'general', $name );
        next if !defined $value || $value =~ $allowed{$name};
        die "$config_file: '$value' is not a valid $name\n";
    }

    return $cfg;
}

# snmpd stops the agent by closing its input or with a signal.
sub sig_handler {
    my $sig = shift;
    INFO( t( 'log.signal_shutdown', { signal => $sig } ) );
    exit 0;
}

# Main function
sub main {
    my $opts = parse_options();
    my $cfg  = load_config( $opts->{config} );

    # snmpd reads standard error as if it were our answers, so nothing may be
    # written there unless a person is watching.
    my $log_file = $cfg->val( 'general', 'log_file' );
    ## no critic (ProhibitInteractiveTest)
    if ( $log_file || !-t STDERR ) {
        open STDERR, '>>', $log_file || '/dev/null'
          or die "Cannot write to $log_file: $!\n";
    }

    # Initialize logging with configured level
    my $log_level = $cfg->val( 'general', 'log_level', 'INFO' );
    init_logging($log_level);

    INFO( t( 'log.agent_starting', { version => $VERSION } ) );

    my $stats = SNMP::BIND9::Statistics->new(
        stats_file =>
          $cfg->val( 'general', 'stats_file', '/var/cache/bind/named.stats' ),
        rndc_command  => $cfg->val( 'general', 'rndc_command',  'rndc stats' ),
        poll_interval => $cfg->val( 'general', 'poll_interval', 300 ),
    );

    my $agent = SNMP::BIND9::Agent->new( stats => $stats );
    $agent->run( \*STDIN, \*STDOUT );
    INFO( t('log.agent_stopped') );
}

# Run the main function
main();

__END__

=head1 NAME

snmp_bind9_stats.pl - BIND9 DNS server statistics via SNMP

=head1 SYNOPSIS

snmp_bind9_stats.pl [options]

 Options:
   --config=FILE    Path to configuration file
   --help           Brief help message
   --man            Full documentation
   --version        Show version

=head1 DESCRIPTION

This script collects statistics from a BIND9 DNS server using the 'rndc stats'
command and serves them to net-snmp's C<snmpd>. Run it from F<snmpd.conf>:

 pass_persist .1.3.6.1.4.1.99999.1 /usr/bin/env LC_ALL=C /path/to/snmp_bind9_stats.pl --config=/path/to/config.ini

C<snmpd> starts the script, so its user must be allowed to run the rndc command
and read the statistics file.

C<snmpd> also reads anything the script prints on standard error as an answer. Log
messages therefore go to C<log_file>, or nowhere when it is not set. They are
shown when the script is run in a terminal. C<LC_ALL=C> stops Perl from printing a
warning when the locale of C<snmpd> is not installed.

=head1 OPTIONS

=over 8

=item B<--config>=FILE

Path to the configuration file. Default is '../config.ini' relative to the script.

=item B<--help>

Print a brief help message and exit.

=item B<--man>

Print the manual page and exit.

=item B<--version>

Print version information and exit.

=back

=head1 CONFIGURATION

The configuration file uses INI format with the following sections and options:

 [general]
 stats_file = /var/cache/bind/named.stats
 rndc_command = rndc stats
 log_level = INFO
 log_file = /var/log/bind9-snmp.log
 poll_interval = 300

=head1 AUTHOR

Thomas Vincent

=head1 LICENSE

This is released under the MIT License. See the LICENSE file for details.

=cut
