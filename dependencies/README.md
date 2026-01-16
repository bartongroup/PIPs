# External Process Dependencies

This directory contains external binaries and databases required for BLAST search functionality.

## Contents

### bin/
- **run_blast_simple.pl** - Simplified BLAST wrapper for container execution (~2KB)
- **Blast_OO.pl** - Original cluster-based script (kept for reference, not used)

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

## BLAST Simplification

The original `Blast_OO.pl` used complex Perl modules (`TarO_indevel`, `Clust_int_devel`) to:
1. Split FASTA into chunks
2. Submit jobs to SGE cluster using `qsub`
3. Run BLAST across multiple nodes
4. Aggregate results

**For containerized deployment**, this has been simplified to `run_blast_simple.pl` which:
1. Runs `blastall` directly (no cluster)
2. Produces output in the exact format expected by `blast_retrieve.jsp`
3. No external Perl module dependencies

## Download from Production

These files are NOT stored in git due to size. Download from production server:

```bash
# From repository root
mkdir -p dependencies/bin dependencies/database

# BLAST database (required)
rsync -av 'gjb-www-4:/homes/www-pip/database/prot_human*' dependencies/database/

# Optional: Original cluster script for reference
rsync -av gjb-www-4:/homes/www-pip/perlscripts/Blast_OO.pl dependencies/bin/
```

**Total size**: ~40MB (just BLAST database)

## Environment Variables

The containerized application uses environment variables for paths (see docker-compose.yml):

### BLAST Search
- `BLAST_SCRIPT_PATH` - Path to run_blast_simple.pl (default: /opt/pips/bin/run_blast_simple.pl)
- `BLAST_DB_PATH` - BLAST database path (default: /opt/pips/database/prot_human)
- `BLAST_QUERY_DIR` - Query file directory (default: /opt/pips/query)

### MD5 Sequence Matching
No environment variables needed - uses SQL-based MD5() function in database queries.

## JSPs Refactored

The following JSPs were refactored:

- **blast_search.jsp** - BLAST job submission (uses simplified script, environment variables)
- **blast_retrieve.jsp** - BLAST result retrieval (uses environment variables for paths)
- **action_Search.jsp** - MD5 sequence matching (replaced MagicMatch with SQL-based lookup)

## Container Integration

In the Dockerfile:
1. Runtime dependencies installed: `perl` and legacy BLAST (`blastall`)
2. Dependencies copied to `/opt/pips/`
3. Working directories created with appropriate permissions

## BLAST Command Reference

The container uses `blastall` (legacy BLAST) because:
- Original code was written for BLAST 2.2.x
- Output format expectations in JSPs match legacy format
- Command used: `blastall -p blastp -i input.fasta -d database -e 1e-6 -m 9 -F F`
  - `-p blastp`: Protein-protein BLAST
  - `-e 1e-6`: E-value threshold
  - `-m 9`: Tab-delimited output
  - `-F F`: No low-complexity filtering

## Version Information

These files are from the production PIPs server (gjb-www-4) as of 2007-2012:
- Blast_OO.pl: Aug 22, 2012
- BLAST databases: Oct 2007

The old versions are intentionally preserved to maintain compatibility with the existing application code.
