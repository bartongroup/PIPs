# External Process Dependencies

This directory contains external binaries and databases required for BLAST search and MD5 sequence matching functionality.

## Contents

### bin/
- **Blast_OO.pl** - Perl wrapper script for BLAST searches (1.9KB)
- **magicmatch** - Binary for fast MD5 sequence matching (60KB)

### database/
- **prot_human*** - BLAST database files for human proteins (~40MB total)
  - prot_human (19MB)
  - prot_human.phr (4.9MB)
  - prot_human.pin (267KB)
  - prot_human.psq (16MB)
- **MD5sequences.fasta** - MD5 hash database for sequence lookup (4.5MB)

### tmp/
Working directory for temporary files (created at runtime)

## Download from Production

These files are NOT stored in git due to size. Download from production server:

```bash
# From repository root
mkdir -p dependencies/bin dependencies/database dependencies/tmp

# Perl script
rsync -av gjb-www-4:/homes/www-pip/perlscripts/Blast_OO.pl dependencies/bin/

# MagicMatch binary
rsync -av gjb-www-4:/homes/www-pip/database/magicmatch.linux dependencies/bin/magicmatch

# BLAST database
rsync -av 'gjb-www-4:/homes/www-pip/database/prot_human*' dependencies/database/

# MD5 database
rsync -av gjb-www-4:/homes/www-pip/database/MD5sequences.fasta dependencies/database/
```

**Total size**: ~45MB

## Environment Variables

The containerized application uses environment variables for paths (see docker-compose.yml):

### BLAST Search
- `BLAST_SCRIPT_PATH` - Path to Blast_OO.pl (default: /opt/pips/bin/Blast_OO.pl)
- `BLAST_DB_PATH` - BLAST database path (default: /opt/pips/database/prot_human)
- `BLAST_QUERY_DIR` - Query file directory (default: /opt/pips/query)
- `BLAST_WORK_DIR` - Working directory (default: /opt/pips/tmp)

### MD5 Sequence Matching  
- `MAGICMATCH_BIN` - MagicMatch binary path (default: /opt/pips/bin/magicmatch)
- `MAGICMATCH_DB` - MD5 database path (default: /opt/pips/database/MD5sequences.fasta)
- `MAGICMATCH_TMP` - Temp directory (default: /opt/pips/tmp)

## JSPs Refactored

The following JSPs were updated to use environment variables instead of hardcoded paths:

- **blast_search.jsp** - BLAST job submission
- **action_Search.jsp** - MD5 sequence matching

## Container Integration

In the Dockerfile:
1. Runtime dependencies installed: `blast+` and `perl`
2. Dependencies copied to `/opt/pips/`
3. Working directories created with appropriate permissions

## Version Information

These files are from the production PIPs server (gjb-www-4) as of 2007-2012:
- magicmatch: Oct 8, 2007
- Blast_OO.pl: Aug 22, 2012
- BLAST databases: Oct 2007
- MD5sequences.fasta: Oct 8, 2007

The old versions are intentionally preserved to maintain compatibility with the existing application code.
