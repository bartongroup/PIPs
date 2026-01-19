# PIPs Deployment to cb-deeres-prod

Deployment guide for PIPs on cb-deeres-prod using Podman pods.

## Architecture

- **Pod**: `pips-pod` - Groups MariaDB and webapp containers with shared network
- **Port**: 48080 (host) → 8080 (webapp container)
- **Database**: Internal to pod, not exposed to host
- **Systemd**: Single unit file manages entire pod

## Preparation on Build Machine

### 1. Export Database Volume

```bash
# Export the seeded database volume
./export-db-volume.sh
# Creates: pips-mariadb-data.tar.gz (2.7GB)
```

### 2. Save Webapp Image

```bash
# Build if needed
docker-compose build pips

# Save image to tarball
docker save pips-webapp:latest | gzip > pips-webapp.tar.gz
```

### 3. Transfer to Server

```bash
# Transfer artifacts
scp pips-mariadb-data.tar.gz pods@cb-deeres-prod:/path/to/pips/
scp pips-webapp.tar.gz pods@cb-deeres-prod:/path/to/pips/
```

## Deployment on cb-deeres-prod

SSH to server as `pods` user:

```bash
ssh pods@cb-deeres-prod
cd /path/to/pips
```

### 1. Load Webapp Image

```bash
# Load webapp image into Podman
podman load -i pips-webapp.tar.gz

# Verify
podman images | grep pips-webapp
```

### 2. Create and Populate Database Volume

```bash
# Create named volume
podman volume create pips-mariadb-data

# Import database data (rootless)
podman unshare tar xzf pips-mariadb-data.tar.gz \
  -C ~/.local/share/containers/storage/volumes/pips-mariadb-data/_data

# Verify import
podman run --rm -v pips-mariadb-data:/data:ro alpine \
  ls -la /data/nucleolar/*.frm | wc -l
# Should output: 17
```

### 3. Create Podman Pod

```bash
# Create pod with published port 48080
podman pod create \
  --name pips-pod \
  --publish 48080:8080 \
  --network bridge

# Verify pod created
podman pod ls
```

**Note**: Port 48080 is published at the pod level, not container level.

### 4. Start MariaDB Container in Pod

```bash
podman run -d \
  --name pips-mariadb \
  --pod pips-pod \
  --platform linux/amd64 \
  -v pips-mariadb-data:/var/lib/mysql:Z \
  -e MARIADB_ROOT_PASSWORD=rootpassword \
  -e MARIADB_DATABASE=nucleolar \
  -e MARIADB_USER=pips \
  -e MARIADB_PASSWORD=pipspassword \
  docker.io/library/mariadb:10.11

# Wait for MariaDB to be ready
sleep 10
podman exec pips-mariadb mysqladmin ping -u root -prootpassword
```

**Note**: 
- `:Z` on volume mount tells Podman to relabel for SELinux
- No port published - MariaDB only accessible within pod

### 5. Start Webapp Container in Pod

```bash
podman run -d \
  --name pips-webapp \
  --pod pips-pod \
  --platform linux/amd64 \
  -e DB_HOST=localhost \
  -e DB_PORT=3306 \
  -e DB_NAME=nucleolar \
  -e DB_USER=pips \
  -e DB_PASSWORD=pipspassword \
  -e BLAST_SCRIPT_PATH=/opt/pips/bin/run_blast_simple.pl \
  -e BLAST_DB_PATH=/opt/pips/database/prot_human \
  -e BLAST_QUERY_DIR=/opt/pips/query \
  localhost/pips-webapp:latest

# Verify containers running
podman pod ps
podman ps --pod
```

**Note**: `DB_HOST=localhost` because containers in a pod share localhost.

### 6. Test Deployment

```bash
# Check logs
podman logs pips-mariadb | tail -20
podman logs pips-webapp | tail -20

# Test database connectivity
podman exec pips-mariadb mysql -u pips -ppipspassword nucleolar \
  -e "SELECT COUNT(*) FROM Protein;"

# Test webapp
curl http://localhost:48080/pips/
```

From another machine:
```bash
curl http://cb-deeres-prod:48080/pips/
```

### 7. Generate Systemd Unit

```bash
# Generate systemd unit for the entire pod
podman generate systemd --new --files --name pips-pod

# Move to systemd user directory
mkdir -p ~/.config/systemd/user
mv pod-pips-pod.service ~/.config/systemd/user/

# Stop pod managed by Podman
podman pod stop pips-pod
podman pod rm pips-pod

# Enable and start via systemd
systemctl --user daemon-reload
systemctl --user enable pod-pips-pod.service
systemctl --user start pod-pips-pod.service

# Enable lingering (start on boot without login)
loginctl enable-linger pods

# Check status
systemctl --user status pod-pips-pod.service
```

**Note**: `--new` flag means systemd will create/destroy containers on start/stop.

## Service Management

### Check Status

```bash
systemctl --user status pod-pips-pod.service
podman pod ps
podman ps --pod
```

### View Logs

```bash
# Via Podman
podman logs pips-mariadb
podman logs pips-webapp

# Via journalctl
journalctl --user -u pod-pips-pod.service -f
```

### Restart Services

```bash
systemctl --user restart pod-pips-pod.service
```

### Stop Services

```bash
systemctl --user stop pod-pips-pod.service
```

### Disable Auto-start

```bash
systemctl --user disable pod-pips-pod.service
```

## Updating the Application

### Update Webapp Only

```bash
# Transfer new image
scp pips-webapp.tar.gz pods@cb-deeres-prod:/path/to/pips/

# On server
podman load -i pips-webapp.tar.gz

# Restart pod (will use new image)
systemctl --user restart pod-pips-pod.service
```

**Note**: Database volume persists across updates.

### Update Database

```bash
# Stop services
systemctl --user stop pod-pips-pod.service

# Backup current volume
podman run --rm \
  -v pips-mariadb-data:/data:ro \
  -v $(pwd):/backup:Z \
  alpine tar czf /backup/pips-db-backup-$(date +%Y%m%d).tar.gz -C /data .

# Remove old volume
podman volume rm pips-mariadb-data

# Import new volume (see step 2 above)

# Start services
systemctl --user start pod-pips-pod.service
```

## Firewall Configuration

If firewall is enabled, open port 48080:

```bash
sudo firewall-cmd --add-port=48080/tcp --permanent
sudo firewall-cmd --reload
```

## Troubleshooting

### Port 48080 already in use

```bash
# Find what's using the port
ss -tlnp | grep 48080

# Change port in pod creation
podman pod rm pips-pod
podman pod create --name pips-pod --publish 48081:8080
# Then recreate containers
```

### SELinux denials

```bash
# Check for denials
sudo ausearch -m avc -ts recent | grep pips

# If volume access issues, ensure :Z flag on volume mount
```

### Database not accessible from webapp

```bash
# Verify both containers in same pod
podman ps --pod

# Check MariaDB is listening
podman exec pips-mariadb ss -tlnp | grep 3306

# Test connection from webapp container
podman exec pips-webapp nc -zv localhost 3306
```

### Container fails to start

```bash
# Check logs
podman logs pips-mariadb
podman logs pips-webapp

# Inspect container
podman inspect pips-mariadb
podman inspect pips-webapp

# Check systemd logs
journalctl --user -u pod-pips-pod.service -n 50
```

## Cleanup

To completely remove the deployment:

```bash
# Stop and disable service
systemctl --user stop pod-pips-pod.service
systemctl --user disable pod-pips-pod.service

# Remove systemd unit
rm ~/.config/systemd/user/pod-pips-pod.service
systemctl --user daemon-reload

# Remove pod and containers
podman pod rm -f pips-pod

# Remove volume (WARNING: deletes database)
podman volume rm pips-mariadb-data

# Remove images
podman rmi pips-webapp:latest
podman rmi mariadb:10.11
```

## Architecture Notes

### Why Use a Pod?

- **Shared network namespace**: Containers communicate via localhost
- **Atomic management**: Single systemd unit controls both containers
- **Port publishing**: Only webapp port exposed to host
- **Network isolation**: Database not accessible outside pod
- **Simplified networking**: No need for custom Podman networks

### Alternative: Separate Containers

If you prefer separate containers without a pod:

```bash
# Create custom network
podman network create pips-net

# Run MariaDB
podman run -d --name pips-mariadb --network pips-net ...

# Run webapp (connect to mariadb by name)
podman run -d --name pips-webapp --network pips-net \
  -p 48080:8080 \
  -e DB_HOST=pips-mariadb \
  ...

# Generate separate systemd units
podman generate systemd --new --files --name pips-mariadb
podman generate systemd --new --files --name pips-webapp
```

**Pros**: Independent container lifecycle  
**Cons**: Two systemd units to manage, need custom network

## Security Considerations

1. **Change default passwords** before production deployment
2. **Don't expose MariaDB port** (already not exposed in pod setup)
3. **Use Podman secrets** for credentials (instead of env vars)
4. **Run rootless** (already default for pods user)
5. **Keep images updated** (`podman auto-update` with systemd)

## References

- [Podman Pods Documentation](https://docs.podman.io/en/latest/markdown/podman-pod.1.html)
- [Podman Generate Systemd](https://docs.podman.io/en/latest/markdown/podman-generate-systemd.1.html)
- [RHEL9 Container Tools](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/9/html/building_running_and_managing_containers/)
