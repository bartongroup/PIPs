#!/bin/bash
set -e

IMAGE_NAME="pips-mariadb"
IMAGE_TAG="prebuilt"
CONTAINER_NAME="pips-mariadb-builder"

echo "Building base image with SQL files..."
docker build --platform linux/amd64 -t ${IMAGE_NAME}:import mariadb/

echo "Starting temporary container to import data..."
docker run -d --platform linux/amd64 --name ${CONTAINER_NAME} ${IMAGE_NAME}:import

echo "Waiting for MariaDB to complete import and become ready..."
echo "This will take ~4 minutes (without ArrayCorrelation2) or ~25 minutes (with ArrayCorrelation2)"

# Wait for MariaDB to be ready (all imports complete)
timeout=1800  # 30 minute timeout
elapsed=0
while [ $elapsed -lt $timeout ]; do
    if docker exec ${CONTAINER_NAME} mariadb-admin ping -h localhost -u root -prootpassword --silent 2>/dev/null; then
        # Additional wait to ensure all imports are complete
        sleep 10
        
        # Check if init process is complete by looking for the marker
        if docker exec ${CONTAINER_NAME} test -f /var/lib/mysql/.init-complete 2>/dev/null; then
            echo "Import complete!"
            break
        fi
        
        # If marker doesn't exist, check if process is still running
        if ! docker exec ${CONTAINER_NAME} pgrep -f docker-entrypoint >/dev/null 2>&1; then
            echo "Import complete!"
            break
        fi
    fi
    
    echo "Still importing... ($elapsed seconds elapsed)"
    sleep 30
    elapsed=$((elapsed + 30))
done

if [ $elapsed -ge $timeout ]; then
    echo "ERROR: Import timed out after $timeout seconds"
    docker logs ${CONTAINER_NAME}
    docker rm -f ${CONTAINER_NAME}
    exit 1
fi

echo "Verifying data..."
TABLE_COUNT=$(docker exec ${CONTAINER_NAME} mysql -u pips -ppipspassword nucleolar -sNe "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='nucleolar';" 2>/dev/null)
echo "Database has $TABLE_COUNT tables imported"

if [ "$TABLE_COUNT" -eq 0 ]; then
    echo "ERROR: No tables imported!"
    docker logs ${CONTAINER_NAME}
    docker rm -f ${CONTAINER_NAME}
    exit 1
fi

# Show sample from first table
FIRST_TABLE=$(docker exec ${CONTAINER_NAME} mysql -u pips -ppipspassword nucleolar -sNe "SELECT table_name FROM information_schema.tables WHERE table_schema='nucleolar' LIMIT 1;" 2>/dev/null)
if [ -n "$FIRST_TABLE" ]; then
    ROW_COUNT=$(docker exec ${CONTAINER_NAME} mysql -u pips -ppipspassword nucleolar -sNe "SELECT COUNT(*) FROM $FIRST_TABLE;" 2>/dev/null)
    echo "Sample: $FIRST_TABLE has $ROW_COUNT rows"
fi

echo "Stopping container..."
docker stop ${CONTAINER_NAME}

echo "Committing container to new image..."
docker commit ${CONTAINER_NAME} ${IMAGE_NAME}:${IMAGE_TAG}

echo "Cleaning up..."
docker rm ${CONTAINER_NAME}
docker rmi ${IMAGE_NAME}:import

echo ""
echo "✅ Successfully built ${IMAGE_NAME}:${IMAGE_TAG}"
echo ""
echo "Image size:"
docker images ${IMAGE_NAME}:${IMAGE_TAG} --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}"
echo ""
echo "To use this image, update docker-compose.yml:"
echo "  mariadb:"
echo "    image: ${IMAGE_NAME}:${IMAGE_TAG}"
echo "    # Remove the volume mount for /docker-entrypoint-initdb.d"
