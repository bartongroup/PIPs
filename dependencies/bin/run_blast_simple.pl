#!/usr/bin/perl -w
##
## Simplified BLAST wrapper for containerized PIPs
## Replaces the complex cluster-based Blast_OO.pl
##
## Usage: run_blast_simple.pl input.fasta output_dir tag blast_db
##

use strict;
use File::Basename;

die "Usage: run_blast_simple.pl input.fasta output_dir tag blast_db\n" unless @ARGV == 4;

my ($input_fasta, $output_dir, $tag, $blast_db) = @ARGV;

# Validate inputs
die "Input file does not exist: $input_fasta\n" unless -f $input_fasta;
die "Output directory does not exist: $output_dir\n" unless -d $output_dir;
die "BLAST database does not exist: $blast_db\n" unless -f $blast_db;

# Output file naming matches what blast_retrieve.jsp expects
my $output_file = "$output_dir/$tag.tmp.1.blastpout";
my $gz_file = "$output_file.gz";

print "Running BLAST...\n";
print "Input: $input_fasta\n";
print "Database: $blast_db\n";
print "Output: $output_file\n";

# Run blastall with same parameters as Blast_newclus.pl (line 40)
# -p blastp: protein-protein BLAST
# -i: input file
# -d: database
# -e 1e-6: e-value threshold
# -m 9: tab-delimited output (format expected by blast_retrieve.jsp)
# -F F: no low-complexity filtering
my $blast_cmd = "blastall -p blastp -i $input_fasta -d $blast_db -e 1e-6 -m 9 -F F -o $output_file";

print "Command: $blast_cmd\n";
my $result = system($blast_cmd);

if ($result != 0) {
    die "BLAST command failed with exit code: $result\n";
}

# Gzip the output (blast_retrieve.jsp expects .gz file)
print "Compressing output...\n";
my $gzip_cmd = "gzip -f $output_file";
system($gzip_cmd) and die "Failed to gzip output: $!\n";

print "BLAST complete. Output: $gz_file\n";

exit 0;
