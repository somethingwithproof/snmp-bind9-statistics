# SPDX-FileCopyrightText: 2025-2026 Thomas Vincent <thomasvincent@gmail.com>
# SPDX-License-Identifier: MIT

package SNMP::BIND9::Statistics;

use strict;
use warnings;
use 5.010;
use File::Slurp       qw(read_file);
use Log::Log4perl     qw(:easy);
use Time::HiRes       qw(time);
use SNMP::BIND9::I18n qw(t);

our $VERSION = '1.0.0';

# How much of the end of the statistics file to read first.
our $TAIL_SIZE = 256 * 1024;

# Sections of the dump and the prefix their counters get.
my %PREFIX = (
    'Incoming Queries'            => 'incoming_queries',
    'Outgoing Queries'            => 'outgoing_queries',
    'Name Server Statistics'      => 'ns_stats',
    'Zone Maintenance Statistics' => 'zone_stats',
    'Resolver Statistics'         => 'resolver',
);

sub new {
    my ( $class, %args ) = @_;

    my $self = {
        stats_file    => $args{stats_file}    || '/var/cache/bind/named.stats',
        rndc_command  => $args{rndc_command}  || 'rndc stats',
        poll_interval => $args{poll_interval} || 300,
        last_attempt  => 0,
        cache         => undef,
    };

    return bless $self, $class;
}

# Ask BIND for new statistics when the last attempt is older than the poll
# interval, or always with $force. Returns the counters, or undef when there
# are none, so that a failure is never reported as a row of zeros.
sub collect_stats {
    my ( $self, $force ) = @_;

    my $now = time();
    if ( !$force && $now - $self->{last_attempt} <= $self->{poll_interval} ) {
        return $self->{cache};
    }
    $self->{last_attempt} = $now;
    $self->{cache}        = undef;

    # Standard input and output belong to the SNMP protocol.
    DEBUG("Executing: $self->{rndc_command}");
    if ( system("{ $self->{rndc_command}\n} </dev/null 1>&2") != 0 ) {
        WARN( t('log.rndc_failed') );
        return;
    }

    if ( !-e $self->{stats_file} ) {
        WARN(
            t( 'log.stats_file_not_found', { file => $self->{stats_file} } ) );
        return;
    }

    $self->{cache} = eval { $self->_read_newest_dump() };
    if ($@) {
        ERROR( t( 'log.stats_read_failed', { error => $@ } ) );
        return;
    }
    DEBUG(
        t(
            'log.parsed_stats',
            { count => scalar keys %{ $self->{cache} || {} } }
        )
    );
    return $self->{cache};
}

# BIND appends a dump on every "rndc stats" and never shortens the file, so
# read backwards from the end, in growing steps, until a dump is found.
sub _read_newest_dump {
    my ($self) = @_;

    open my $file, '<', $self->{stats_file} or die "$!\n";
    my $size = -s $file;
    for ( my $length = $TAIL_SIZE ; ; $length *= 4 ) {
        my $start = $length < $size ? $size - $length : 0;
        seek $file, $start, 0 or die "$!\n";
        local $/ = undef;
        my $stats = $self->parse( readline($file) // '' );
        return $stats if $stats || !$start;
    }
}

# Read the newest complete dump in some text. BIND leaves out counters that are
# zero. Returns undef when there is no complete dump.
sub parse {
    my ( $self, $content ) = @_;

    # A dump that was cut off, by a full disk for example, has no last line. The
    # next one can start in the middle of a line.
    my ( undef, @dumps ) =
      split /\+\+\+ Statistics Dump \+\+\+ \(\d+\)\n/, $content;
    my ($dump) = grep { /^--- Statistics Dump ---/m } reverse @dumps;
    return unless defined $dump;

    my %stats;
    my $prefix;
    for my $line ( split /\n/, $dump ) {
        if ( $line =~ /^\+\+ (.+) \+\+$/ ) {
            $prefix = $PREFIX{$1};
        }
        elsif ( defined $prefix && $line =~ /^\s+(\d+) (.+?)\s*$/ ) {
            my ( $count, $name ) = ( $1, $2 );
            $name =~ s/\s+/_/g;
            $name =~ s/\W//g;

            # Views have separate counters; report the server as a whole.
            $stats{"${prefix}_$name"} += $count;
        }
    }
    return \%stats;
}

# One counter: 0 when BIND left it out, undef when there are no statistics.
sub get_stat {
    my ( $self, $key ) = @_;
    my $stats = $self->collect_stats() or return;
    return $stats->{$key} // 0;
}

# A copy of all counters, empty when there are none.
sub get_all_stats {
    my ($self) = @_;
    return { %{ $self->collect_stats() || {} } };
}

1;

__END__

=head1 NAME

SNMP::BIND9::Statistics - Collect and parse BIND9 statistics

=head1 SYNOPSIS

    use SNMP::BIND9::Statistics;
    
    my $stats = SNMP::BIND9::Statistics->new(
        stats_file => '/var/cache/bind/named.stats',
        rndc_command => 'rndc stats',
        poll_interval => 300,
    );
    
    my $all_stats = $stats->get_all_stats();
    my $queries = $stats->get_stat('incoming_queries_A');

=head1 DESCRIPTION

This module collects and parses statistics from BIND9 DNS server.

=head1 METHODS

=head2 new(%args)

Create a new Statistics object.

=head2 collect_stats($force)

Collect statistics from BIND9 when the poll interval has passed, or always when
C<$force> is true. Returns a hash reference, or undef when BIND9 gave none.

=head2 parse($text)

Read the newest dump in the text of a statistics file.

=head2 get_stat($key)

Get one counter: 0 when BIND9 left it out of the dump, undef when no
statistics are available.

=head2 get_all_stats()

Get all collected statistics.

=head1 AUTHOR

Thomas Vincent

=head1 LICENSE

MIT License

=cut
