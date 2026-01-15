# Quick Start: Prebuilt Database Image

## Why Use Prebuilt Image?

| Approach | First Startup | Subsequent Startups | Storage |
|----------|---------------|---------------------|---------|
| **Standard** | 4-25 minutes (imports SQL) | ~10 seconds | ~200MB (SQL dumps) + ~2-8GB (DB volume) |
| **Prebuilt** | ~10 seconds (data in image) | ~10 seconds | ~2.5-8GB (image) + minimal (DB volume) |

**Use prebuilt when:**
- Deploying to multiple environments
- Frequent container recreations
- Want faster startup times
- Sharing image via registry

**Use standard when:**
- One-time deployment
- Limited disk space
- Need flexibility to change imported tables easily

## Build Prebuilt Image (One-Time)

```bash
# 1. Verify SQL dumps are present
ls mariadb/nucleolar/*.sql.gz
# Should show 17 files

# 2. Build the image
./mariadb/build-db-image.sh
# Takes ~4 minutes (without ArrayCorrelation2) or ~25 minutes (full)
# Outputs: pips-mariadb:prebuilt (~2.5GB or ~8GB)
```

## Deploy with Prebuilt Image

**IMPORTANT**: If you've previously run the standard setup, remove old volumes first:
```bash
# Clean any existing volumes
docker-compose -f docker-compose.yml down -v
docker-compose -f docker-compose.prebuilt.yml down -v
```

```bash
# Start stack
docker-compose -f docker-compose.prebuilt.yml up -d

# Verify
curl http://localhost:8080/pips/
```

**Why clean volumes?** The prebuilt image has data baked in, but if an old volume exists at `/var/lib/mysql`, Docker will use the volume data instead of the image data. This can result in missing tables.

## Standard Deployment (For Comparison)

```bash
# Start stack (imports on first run)
docker-compose up -d

# First startup: 4-25 minutes
# Subsequent: ~10 seconds
```

## Excluding ArrayCorrelation2 (Recommended)

ArrayCorrelation2 is 6GB uncompressed and takes 23 minutes to import. Excluding it:
- Reduces image from ~8GB → ~2.5GB
- Reduces build time from ~25 minutes → ~4 minutes
- Only affects expression correlation charts (rarely used feature)

```bash
mkdir mariadb/nucleolar/excluded
mv mariadb/nucleolar/ArrayCorrelation2.2.sql.gz mariadb/nucleolar/excluded/
./mariadb/build-db-image.sh
```

## Distribution

### Export to File
```bash
docker save pips-mariadb:prebuilt | gzip > pips-mariadb-prebuilt.tar.gz
# Size: ~1-3GB compressed
```

### Import on Another Machine
```bash
gunzip -c pips-mariadb-prebuilt.tar.gz | docker load
docker-compose -f docker-compose.prebuilt.yml up -d
```

### Push to Registry
```bash
docker tag pips-mariadb:prebuilt your-registry.com/pips-mariadb:prebuilt
docker push your-registry.com/pips-mariadb:prebuilt

# On deployment server
docker pull your-registry.com/pips-mariadb:prebuilt
docker tag your-registry.com/pips-mariadb:prebuilt pips-mariadb:prebuilt
docker-compose -f docker-compose.prebuilt.yml up -d
```

## Monitoring Build Progress

```bash
# In another terminal during build
docker logs -f pips-mariadb-builder

# Look for:
# - "executing /docker-entrypoint-initdb.d/TableName.2.sql.gz"
# - "[Note] mysqld: ready for connections"
```

## Troubleshooting

### Build script not found
```bash
chmod +x mariadb/build-db-image.sh
```

### No SQL files found
```bash
# Verify files exist
ls -lh mariadb/nucleolar/*.sql.gz

# Check Dockerfile COPY path
cat mariadb/Dockerfile
```

### Build timeout
```bash
# Check logs
docker logs pips-mariadb-builder

# Increase timeout in build-db-image.sh (line 18)
# Default: 1800 seconds (30 minutes)
```

### Out of disk space
```bash
# Check usage
docker system df -v

# Clean up
docker system prune -a

# Need ~15GB free for full build
```
