# PIPs Containerization

Containerized version of the PIPs (Protein-Protein Interaction Prediction) web application.

## Build

```bash
# Sync webapp from production
rsync -av gjb-www-4:/cluster/gjb_lab/webservices/www-pip/tomcat/webapps/pips/ ./pips/

# Build image
docker build -t pips:latest .
```

## Run

```bash
docker run -d -p 8080:8080 --name pips pips:latest
```

Access at: http://localhost:8080/pips/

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

### Connection Details (Hardcoded in JSPs)

```java
jdbc:mysql://mysql-ro.compbio.dundee.ac.uk:3306/nucleolar
Username: mmcdowall
Password: abc123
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
- Read-only MySQL access to remote server: `mysql-ro.compbio.dundee.ac.uk:3306`
- Static pages (help docs, downloads) work without database
- All interactive queries fail without DB connection

### Next Steps for Full Functionality

1. **Export database schema and data** from production
2. **Set up MySQL container** alongside PIPs
3. **Refactor JSPs** to use environment variables for DB connection
4. **Create JNDI datasource** in Tomcat (proper way to handle DB connections)

## Base Image

Uses `tomcat:8.5-jre8-alpine` (stock Tomcat, no custom modifications needed).
