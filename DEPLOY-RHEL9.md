# PIPs Deployment on RHEL9 with Podman

Guide for deploying PIPs on RHEL9 using Podman (rootless).

## Prerequisites

- RHEL9 server with Podman installed
- podman-compose (or docker-compose compatibility)
- Sufficient storage: ~3GB for database volume, ~500MB for images

## Deployment Steps

### 1. Transfer Files to Server

```bash
# On build machine, export the database volume
./export-db-volume.sh

# Transfer to RHEL9 server
scp pips-mariadb-data.tar.gz rhel9-server:/path/to/pips/
scp -r . rhel9-server:/path/to/pips/
```

### 2. Import Database Volume

On RHEL9 server:

```bash
cd /path/to/pips

# Create volume
podman volume create pips-mariadb-data

# Import data (rootless - recommended)
podman unshare tar xzf pips-mariadb-data.tar.gz \
  -C ~/.local/share/containers/storage/volumes/pips-mariadb-data/_data

# Verify import
podman run --rm -v pips-mariadb-data:/data:ro alpine ls -la /data/nucleolar/*.frm | wc -l
# Should show: 17
```

**Alternative (rootful):**
```bash
sudo podman volume create pips-mariadb-data
sudo tar xzf pips-mariadb-data.tar.gz \
  -C /var/lib/containers/storage/volumes/pips-mariadb-data/_data
```

### 3. Start Services

```bash
# Using podman-compose (rootless)
podman-compose up -d

# Or using docker-compose compatibility
docker-compose up -d
```

**Note:** Podman will automatically use the `pips-mariadb-data` volume referenced in docker-compose.yml

### 4. Verify Deployment

```bash
# Check containers
podman ps

# Test database
podman exec pips-mariadb mysql -u pips -ppipspassword nucleolar \
  -e "SELECT COUNT(*) FROM Protein;"

# Test webapp
curl http://localhost:8080/pips/
```

## Service Management

### Start/Stop Services

```bash
podman-compose start
podman-compose stop
podman-compose restart
```

### View Logs

```bash
podman logs pips-mariadb
podman logs pips-webapp
podman-compose logs -f
```

### Update Application

```bash
# Pull latest images
podman-compose pull

# Restart with new images
podman-compose up -d
```

**Note:** Database volume persists across updates.

## Systemd Integration (Optional)

Create systemd services for auto-start on boot.

### Generate Systemd Unit Files

```bash
cd /path/to/pips

# Generate service files
podman-compose up -d
podman generate systemd --new --files --name pips-mariadb
podman generate systemd --new --files --name pips-webapp

# Move to systemd user directory
mkdir -p ~/.config/systemd/user
mv container-*.service ~/.config/systemd/user/

# Stop compose-managed containers
podman-compose down

# Enable and start services
systemctl --user enable container-pips-mariadb.service
systemctl --user enable container-pips-webapp.service
systemctl --user start container-pips-mariadb.service
systemctl --user start container-pips-webapp.service

# Enable lingering (start services on boot without login)
loginctl enable-linger $USER
```

## SELinux Considerations

Podman handles SELinux labeling automatically for volumes. If you encounter permission issues:

```bash
# Check volume labels
ls -lZ ~/.local/share/containers/storage/volumes/pips-mariadb-data/_data

# Relabel if needed (rarely required)
podman unshare chcon -R -t container_file_t \
  ~/.local/share/containers/storage/volumes/pips-mariadb-data/_data
```

## Firewall Configuration

Open port 8080 for webapp access:

```bash
sudo firewall-cmd --add-port=8080/tcp --permanent
sudo firewall-cmd --reload
```

## Backup and Restore

### Backup Database Volume

```bash
# Export volume to tarball
podman run --rm \
  -v pips-mariadb-data:/data:ro \
  -v $(pwd):/backup:Z \
  alpine tar czf /backup/pips-db-backup-$(date +%Y%m%d).tar.gz -C /data .
```

### Restore Database Volume

```bash
# Stop services
podman-compose down

# Remove old volume
podman volume rm pips-mariadb-data

# Create new volume
podman volume create pips-mariadb-data

# Restore data
podman unshare tar xzf pips-db-backup-YYYYMMDD.tar.gz \
  -C ~/.local/share/containers/storage/volumes/pips-mariadb-data/_data

# Start services
podman-compose up -d
```

## Troubleshooting

### Containers won't start

```bash
# Check logs
podman logs pips-mariadb
podman logs pips-webapp

# Check SELinux denials
sudo ausearch -m avc -ts recent
```

### Database connection errors

```bash
# Verify MariaDB is running
podman exec pips-mariadb mysqladmin ping -u root -prootpassword

# Check network connectivity
podman exec pips-webapp ping pips-mariadb

# Verify volume mount
podman inspect pips-mariadb | grep -A 10 Mounts
```

### Port already in use

```bash
# Find what's using port 8080
ss -tlnp | grep 8080

# Change port in docker-compose.yml
# ports:
#   - "8081:8080"  # Use 8081 instead
```

## Performance Tuning

### Increase MariaDB Buffer Pool (Optional)

Edit docker-compose.yml:

```yaml
  mariadb:
    command: --innodb-buffer-pool-size=512M
```

### Podman Resource Limits

```bash
# Set memory limit
podman update --memory=2g pips-mariadb
```

## Security Hardening

1. **Change default passwords** in docker-compose.yml
2. **Don't expose port 3306** in production (remove from ports section)
3. **Use secrets** for credentials (Podman secrets or env files)
4. **Enable MariaDB SSL** for encrypted connections
5. **Run rootless** (default on RHEL9)

## References

- [Podman Documentation](https://docs.podman.io/)
- [RHEL9 Container Tools](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/9/html/building_running_and_managing_containers/)
- [Podman Compose](https://github.com/containers/podman-compose)
