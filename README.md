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

## Base Image

Uses `tomcat:8.5-jre8-alpine` (stock Tomcat, no custom modifications needed).
