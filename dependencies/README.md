# External Process Dependencies

This directory contains external binaries and databases required for BLAST search functionality.

## Contents

### bin/
- **Blast_OO.pl** - Perl wrapper script for BLAST searches (1.9KB)

### database/
- **prot_human*** - BLAST database files for human proteins (~40MB total)
  - prot_human (19MB)
  - prot_human.phr (4.9MB)
  - prot_human.pin (267KB)
  - prot_human.psq (16MB)

### tmp/
Working directory for temporary files (created at runtime)

## Note on MD5 Sequence Matching

Previously, MD5 sequence matching used the `magicmatch` binary and `MD5sequences.fasta` database.
This has been replaced with a simpler SQL-based lookup using MySQL's MD5() function directly in the database query.
No external dependencies or files are needed for sequence matching.

## Download from Production

These files are NOT stored in git due to size. Download from production server:

```bash
# From repository root
mkdir -p dependencies/bin dependencies/database dependencies/tmp

# Perl script
rsync -av gjb-www-4:/homes/www-pip/perlscripts/Blast_OO.pl dependencies/bin/

# BLAST database
rsync -av 'gjb-www-4:/homes/www-pip/database/prot_human*' dependencies/database/
```

**Total size**: ~40MB

## Environment Variables

The containerized application uses environment variables for paths (see docker-compose.yml):

### BLAST Search
- `BLAST_SCRIPT_PATH` - Path to Blast_OO.pl (default: /opt/pips/bin/Blast_OO.pl)
- `BLAST_DB_PATH` - BLAST database path (default: /opt/pips/database/prot_human)
- `BLAST_QUERY_DIR` - Query file directory (default: /opt/pips/query)
- `BLAST_WORK_DIR` - Working directory (default: /opt/pips/tmp)

### MD5 Sequence Matching
No environment variables needed - uses SQL-based MD5() function in database queries.

## JSPs Refactored

The following JSPs were refactored:

- **blast_search.jsp** - BLAST job submission (uses environment variables)
- **action_Search.jsp** - MD5 sequence matching (replaced MagicMatch with SQL-based lookup)

## Container Integration

In the Dockerfile:
1. Runtime dependencies installed: `blast+` and `perl`
2. Dependencies copied to `/opt/pips/`
3. Working directories created with appropriate permissions

## Version Information

These files are from the production PIPs server (gjb-www-4) as of 2007-2012:
- Blast_OO.pl: Aug 22, 2012
- BLAST databases: Oct 2007

The old versions are intentionally preserved to maintain compatibility with the existing application code.
