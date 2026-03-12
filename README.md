# PIPs Containerization

Containerized version of the PIPs (Protein-Protein Interaction Prediction) web application.

## Build

```bash
# Sync webapp from production
rsync -av gjb-www-4:/cluster/gjb_lab/webservices/www-pip/tomcat/webapps/pips/ ./pips/

# Build image
docker build -t pips:latest .

# Build and export transferable webapp image archive
./build-webapp-image.sh --tag dev --output pips-webapp-dev.tar.gz
```
## Quick Start

See [DOCKER.md](DOCKER.md) for detailed setup instructions.

```bash
# Start with docker-compose (first run imports database)
docker-compose up -d

# Or use prebuilt database volume (faster)
./export-db-volume.sh  # Export volume
# Then import on target server - see DEPLOY-RHEL9.md
```

Access at: http://localhost:8080/pips/

## Deployment

- **Docker/Docker Compose**: See [DOCKER.md](DOCKER.md)
- **RHEL9/Podman**: See [DEPLOY-RHEL9.md](DEPLOY-RHEL9.md)
- **Volume Export**: Use `./export-db-volume.sh` to create portable database backup

## Untracked Bulk Downloads

The legacy application had two large files under `pips/downloads/full/` that were
served only by direct URL and are not linked from the UI or documented in the
webapp:

- `AllPredScores.7z` (~541 MiB)
- `AllInteractionPredictionAboveLR1_AllModules.txt.gz` (~106 MiB)

These files are intentionally excluded from git history and ignored in the working
tree to keep the repository pushable and to avoid inflating deployment artifacts.
If you need to preserve or publish them, treat them as external release assets or
object storage content rather than shipping them inside the application repo or
container image. See `pips/downloads/full/README.md` for the directory-local note.

## Path Fixes Applied

Fixed hardcoded paths in JSPs to use container-appropriate locations:

- Access logs: `/homes/www-pip/logs/www-pips-AccessLog.txt` → `/usr/local/tomcat/logs/www-pips-AccessLog.txt`
- Application logs: `/homes/www-pip/tomcat/logs/www-pips.log` → `/usr/local/tomcat/logs/www-pips.log` (via Dockerfile sed)

## Known Limitations

The following JSPs have hardcoded paths for external dependencies that are NOT available in container:

- `blast_search.jsp` - References perl scripts, blast databases
- `action_Search.jsp` - References tmp directory and magicmatch binary
- `evidence.jsp` - Has commented-out log path

These features will not work without mounting additional volumes or refactoring.

## Database Dependencies

**CRITICAL**: PIPs requires a MySQL database to function. 18 JSP files contain hardcoded database connections.

### Connection Details

The application now expects database settings from environment variables. Public
documentation intentionally omits any production endpoint or credentials.

```java
jdbc:mysql://${DB_HOST}:${DB_PORT}/${DB_NAME}?allowPublicKeyRetrieval=true&useSSL=false
Username: ${DB_USER}
Password: ${DB_PASSWORD}
```

### JSPs with Database Access

Core functionality (requires database):
- `html_form_action.jsp` - Main protein interaction query
- `evidence.jsp` - Evidence breakdown for interactions
- `predictedInteractions.jsp` - Browse predicted interactions
- `commonInteractions.jsp` - Common interactions with other DBs
- `textSearch.jsp` - Text search functionality
- `Identifier.jsp` - Protein identifier lookup
- `action_Search.jsp` - Search actions
- `multiname_retrieve.jsp` - Multi-name retrieval
- `blast_retrieve.jsp` - BLAST result retrieval
- `getData.jsp` - Data retrieval service
- `OtherDBpred.jsp`, `OtherDBpredictions.jsp` - Other DB predictions
- `htmlActionForm.jsp` - HTML form actions
- `html_form_action2.jsp` - Secondary form actions

### Database Schema

Database name: `nucleolar`

Key tables referenced:
- `Protein` - Protein entries with ID, Name, Accession
- `Other_Accession` - Alternative protein accessions
- `WWWInteractionPredictions` - Predicted protein-protein interactions
  - Fields: Protein1_ID, Protein2_ID, Expression_score, Ortho_score, Combined_score, Transitive_score, Total_score

### Current State

- Container runs but **core functionality is broken** without database access
- A working database endpoint must be supplied via environment variables or
  container configuration
- Static pages (help docs, downloads) work without database
- All interactive queries fail without DB connection

### Next Steps for Full Functionality

1. **Export database schema and data** from production
2. **Set up MySQL container** alongside PIPs
3. **Refactor JSPs** to use environment variables for DB connection
4. **Create JNDI datasource** in Tomcat (proper way to handle DB connections)

## External Process Dependencies

**NOTE**: No SGE/DRMAA integration found. Job execution uses direct `Runtime.exec()` calls.

### BLAST Search (`blast_search.jsp`)

Executes external Perl script for BLAST searches:

```bash
/homes/www-pip/perlscripts/Blast_OO.pl \
  /cluster/gjb_lab/fc/www-pip/query/<TAG>.fasta \
  /cluster/gjb_lab/fc/www-pip/query/ \
  <TAG> \
  /local/gjb_lab/www-pip/ \
  /homes/www-pip/database/prot_human \
  /local/gjb_lab/www-pip/
```

**Dependencies:**
- Perl script: `/homes/www-pip/perlscripts/Blast_OO.pl` (NOT in webapp)
- BLAST database: `/homes/www-pip/database/prot_human`
- Query directory: `/cluster/gjb_lab/fc/www-pip/query/` (shared filesystem)
- Working directories: `/local/gjb_lab/www-pip/` (local to compute nodes)

### MD5 Sequence Matching (`action_Search.jsp`)

Executes MagicMatch binary for sequence lookup:

```bash
/homes/www-pip/database/magicmatch.linux \
  -fe /homes/www-pip/database/MD5sequences.fasta \
  /homes/www-pip/tmp/MD5<TAG>.fasta -c
```

**Dependencies:**
- Binary: `/homes/www-pip/database/magicmatch.linux` (NOT in webapp)
- Database: `/homes/www-pip/database/MD5sequences.fasta`
- Temp directory: `/homes/www-pip/tmp/`

### Impact on Containerization

- **No cluster integration**: Jobs run synchronously via `Runtime.exec()`, not submitted to SGE
- **Missing executables**: Perl script and MagicMatch binary not included in webapp
- **Filesystem dependencies**: Assumes shared cluster filesystem (`/cluster/gjb_lab/`, `/local/gjb_lab/`)
- **BLAST functionality broken** without external dependencies
- **Sequence search broken** without MagicMatch binary and database

### Files Affected

- `blast_search.jsp` - BLAST job submission
- `blast_retrieve.jsp` - BLAST result retrieval
- `action_Search.jsp` - MD5 sequence matching

## Database Version

Production: **MariaDB 5.5.68** (x86_64 Linux)

For containerization:
- MariaDB 5.5 is from 2010, EOL since 2020
- **Recommended**: Use `mariadb:10.5` or `mariadb:10.11` (LTS)
- MariaDB 10.x maintains MySQL 5.5 compatibility
- Database dumps location: `login:/cluster/gjb_lab/mysql-backup/databases/nucleolar/`

## Base Image

Uses `tomcat:8.5-jre8` (Debian-based) with legacy BLAST 2.2.26 binaries installed.

**Platform**: linux/amd64 required - NCBI legacy BLAST binaries are x86-64 only (no ARM builds available).
