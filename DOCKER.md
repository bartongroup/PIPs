# PIPs Docker Compose Setup

Multi-container deployment with MariaDB and Tomcat.

## Deployment Options

### Option 1: Prebuilt Database Image (Recommended)
Use a prebuilt MariaDB image with data already imported. Fast startup (~10 seconds).

### Option 2: Import on First Startup
Import SQL dumps on first startup. Slower initial startup (4-25 minutes depending on data).

## Services

### mariadb
- **Image**: `mariadb:10.11` (LTS, compatible with production's MariaDB 5.5.68)
- **Database**: nucleolar
- **User**: pips / pipspassword
- **Port**: 3306 (exposed for debugging)
- **Data**: Persistent volume `pips-mariadb-data`
- **Auto-import**: SQL files from `mariadb/nucleolar/*.sql.gz` loaded on first startup

### pips
- **Build**: Tomcat 8.5-jre8 (Debian) with PIPs webapp and legacy BLAST 2.2.26
- **Platform**: linux/amd64 (required for x86-64 BLAST binaries)
- **Port**: 8080
- **Dependencies**: Waits for MariaDB health check
- **Environment**: DB connection details and BLAST paths passed via env vars

## Quick Start

### Option 1: Using Prebuilt Database Image

#### 1. Build the Database Image (One-Time)

```bash
# Ensure SQL dumps are in place
ls mariadb/nucleolar/*.sql.gz

# Build the prebuilt database image
./mariadb/build-db-image.sh
```

This will:
- Build a temporary image with SQL files
- Start a container and import all data (~4-25 minutes)
- Commit the container to `pips-mariadb:prebuilt` image
- Clean up temporary containers

**Image size**: ~2.5GB (without ArrayCorrelation2) or ~8GB (full)

#### 2. Start Stack with Prebuilt Image

```bash
docker-compose -f docker-compose.prebuilt.yml up -d
```

**Startup time**: ~10 seconds (data already in image)

**Note**: The prebuilt compose doesn't mount a volume - all data is in the image. This eliminates volume persistence issues.

### Option 2: Import on First Startup

#### 1. Prepare Database Files

Ensure database dumps are in place:
```bash
ls mariadb/nucleolar/*.sql.gz
```

Should show 17 SQL files (or 4 for minimal deployment).

#### 2. Start Stack

```bash
docker-compose up -d
```

**First startup**: MariaDB will import all `*.sql.gz` files from `mariadb/nucleolar/`.

**Actual import times (M1 Mac):**
- **4 core tables**: ~2 minutes
- **12 tables (no ArrayCorrelation2)**: ~4 minutes  
- **13 tables (full)**: ~25 minutes
  - ArrayCorrelation2 alone: ~23 minutes (92% of total time)
  - All other 12 tables: ~2 minutes combined

**Subsequent startups**: ~10 seconds (data persists in volume)

#### 3. Monitor Progress

Watch logs during first import:
```bash
docker-compose logs -f mariadb
```

Look for: `[Note] mysqld: ready for connections` (may appear multiple times during import)

#### 4. Verify

```bash
# Check services
docker-compose ps

# Test PIPs
curl http://localhost:8080/pips/

# Test database connection
docker-compose exec mariadb mysql -u pips -ppipspassword nucleolar -e "SELECT COUNT(*) FROM Protein;"
```

## Database Import Strategy

### Option 1: Full Import (All 13 Tables)
Place all `.sql.gz` files in `mariadb/nucleolar/`
- Size: 965MB compressed
- Import time: ~8-10 minutes
- Features: Complete functionality

### Option 2: Recommended (12 Tables)
Exclude `ArrayCorrelation2.2.sql.gz`:
```bash
mkdir mariadb/nucleolar/excluded
mv mariadb/nucleolar/ArrayCorrelation2.2.sql.gz mariadb/nucleolar/excluded/
```
- Size: 190MB compressed
- Import time: ~3-4 minutes
- Features: Everything except expression correlation charts

### Option 3: Minimal (4 Core Tables)
Keep only core tables:
```bash
mkdir mariadb/nucleolar/excluded
mv mariadb/nucleolar/{Interaction,DB_Object_Name,Protein_InteractionCount,PTMs,Localization,Has_motif,MotifPairScore,Orthologues,ArrayCorrelation2}.2.sql.gz mariadb/nucleolar/excluded/
```
- Size: 185MB compressed
- Import time: ~2-3 minutes
- Features: Basic protein lookup and interaction browsing

## Management

### Prebuilt Image Management

#### Rebuild Database Image
If you update SQL files or want to change the included tables:
```bash
# Remove old image
docker rmi pips-mariadb:prebuilt

# Rebuild
./mariadb/build-db-image.sh
```

#### Export/Import Image
Share the prebuilt image without rebuilding:
```bash
# Export
docker save pips-mariadb:prebuilt | gzip > pips-mariadb-prebuilt.tar.gz

# Import (on another machine)
gunzip -c pips-mariadb-prebuilt.tar.gz | docker load
```

#### Tag for Registry
```bash
docker tag pips-mariadb:prebuilt your-registry.com/pips-mariadb:prebuilt
docker push your-registry.com/pips-mariadb:prebuilt
```

### Stop Services
```bash
docker-compose down
```

### Stop and Remove Data
```bash
docker-compose down -v
```
⚠️ This deletes the database! You'll need to re-import on next startup.

### Rebuild PIPs Container
```bash
docker-compose up -d --build pips
```

### Build and Export Webapp Image Archive
```bash
# Build + export default latest tag
./build-webapp-image.sh

# Build + export dev tag
./build-webapp-image.sh --tag dev --output pips-webapp-dev.tar.gz
```

**Note**: On Apple Silicon Macs, the PIPs image requires `platform: linux/amd64` due to BLAST binaries (see compose files).

### Database Shell
```bash
docker-compose exec mariadb mysql -u pips -ppipspassword nucleolar
```

### View Logs
```bash
docker-compose logs -f pips
docker-compose logs -f mariadb
```

## Troubleshooting

### MariaDB won't start after first import
Check disk space - database expands 5-10x when uncompressed:
```bash
docker system df -v
```

### PIPs can't connect to database
1. Check MariaDB is healthy: `docker-compose ps`
2. Check network: `docker-compose exec pips ping mariadb`
3. Check credentials in logs: `docker-compose logs pips`

### Import taking too long
- Normal for full import (13 tables)
- Consider using minimal or recommended import strategy
- You can monitor: `docker stats pips-mariadb`

### Need to re-import database
```bash
docker-compose down -v
docker-compose up -d
```

## Notes

- **First startup is slow** - MariaDB imports all SQL files
- **Data persists** - Database survives container restarts
- **Connection details** hardcoded in JSPs will be refactored in future
- **Port 3306 exposed** for debugging (can remove in production)
