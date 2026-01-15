# Prebuilt MariaDB Image for PIPs

This directory contains files for building a prebuilt MariaDB image with the PIPs database already imported.

## Purpose

The standard Docker approach imports SQL dumps on first startup, which takes 4-25 minutes depending on which tables are included. This prebuilt image approach does the import once and saves the result as a Docker image, reducing subsequent startup times to ~10 seconds.

## Files

- **Dockerfile** - Base image definition (MariaDB 10.11 + SQL dumps)
- **build-db-image.sh** - Build script that imports data and commits to image
- **nucleolar/** - Directory containing `*.sql.gz` database dumps (gitignored)

## Build Process

```bash
./build-db-image.sh
```

This script:
1. Builds a base image with SQL files embedded
2. Starts a temporary container
3. Waits for MariaDB to complete all imports (~4-25 minutes)
4. Verifies data was imported successfully
5. Commits the container to `pips-mariadb:prebuilt`
6. Cleans up temporary images

## Image Size

- **Without ArrayCorrelation2**: ~2.5GB
- **Full dataset**: ~8GB

ArrayCorrelation2 table alone is ~6GB uncompressed and takes 23 minutes to import.

## Usage

After building, use the prebuilt image with:
```bash
# Clean any old volumes first (important!)
docker-compose down -v
docker-compose -f docker-compose.prebuilt.yml down -v

# Start with prebuilt image
docker-compose -f docker-compose.prebuilt.yml up -d
```

**Critical**: Old volumes will mask the prebuilt image data. Always clean volumes when switching between standard and prebuilt deployments.

## Customizing Tables

To exclude ArrayCorrelation2 (recommended for faster builds):
```bash
mkdir nucleolar/excluded
mv nucleolar/ArrayCorrelation2.2.sql.gz nucleolar/excluded/
./build-db-image.sh
```

To include only core tables (4 tables, ~2GB):
```bash
mkdir nucleolar/excluded
mv nucleolar/{Interaction,DB_Object_Name,Protein_InteractionCount,PTMs,Localization,Is_located_in,Has_motif,Motif,MotifPairScore,Orthologues,ArrayCorrelation2,GOgene_association,Taxon}.2.sql.gz nucleolar/excluded/
mv nucleolar/excluded/{Protein,WWWInteractionPredictions,Other_Accession,GeneProteinUpdated}.2.sql.gz nucleolar/
./build-db-image.sh
```

## Distribution

### Save to File
```bash
docker save pips-mariadb:prebuilt | gzip > pips-mariadb-prebuilt.tar.gz
```

### Load from File
```bash
gunzip -c pips-mariadb-prebuilt.tar.gz | docker load
```

### Push to Registry
```bash
docker tag pips-mariadb:prebuilt your-registry.com/pips-mariadb:prebuilt
docker push your-registry.com/pips-mariadb:prebuilt
```

## Troubleshooting

### Build fails with timeout
- Check that SQL files are present in `nucleolar/`
- Increase timeout in `build-db-image.sh` (default: 1800 seconds / 30 minutes)
- Monitor with: `docker logs -f pips-mariadb-builder`

### Container shows 0 rows after import
- Import likely failed silently
- Check logs: `docker logs pips-mariadb-builder`
- Verify SQL file integrity: `gunzip -t nucleolar/*.sql.gz`

### Out of disk space
- Full dataset requires ~15GB free space (compressed dumps + uncompressed database + image)
- Check: `docker system df -v`
- Clean up: `docker system prune -a`
