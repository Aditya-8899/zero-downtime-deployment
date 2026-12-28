
#!/bin/bash
set -euo pipefail

IMAGE="${1:?Image name required}"
VERSION="${2:?Version required}"

APP_DIR="/home/ubuntu/zero-downtime-deployment"
ACTIVE_FILE="$APP_DIR/active-port"

BLUE_PORT=5001
GREEN_PORT=5002

# Find the currently active port
if [ -f "$ACTIVE_FILE" ]; then
    OLD_PORT=$(cat "$ACTIVE_FILE")
else
    OLD_PORT=""
fi

# Select the inactive port
if [ "$OLD_PORT" = "$BLUE_PORT" ]; then
    NEW_PORT=$GREEN_PORT
else
    NEW_PORT=$BLUE_PORT
fi

NEW_CONTAINER="zero-downtime-app-$NEW_PORT"
OLD_CONTAINER="zero-downtime-app-$OLD_PORT"

echo "Deploying version: $VERSION"
echo "New container port: $NEW_PORT"

# Pull the latest image
docker pull "$IMAGE"

# Remove any old container using the new port
docker rm -f "$NEW_CONTAINER" 2>/dev/null || true

# Start the new container
docker run -d \
    --name "$NEW_CONTAINER" \
    --restart unless-stopped \
    -p "127.0.0.1:$NEW_PORT:5000" \
    -e APP_VERSION="$VERSION" \
    "$IMAGE"

# Health check
HEALTHY=false

for i in {1..20}; do
    if curl -fsS "http://127.0.0.1:$NEW_PORT/health"; then
        HEALTHY=true
        break
    fi
    sleep 3
done

if [ "$HEALTHY" != "true" ]; then
    echo "New container health check failed!"
    docker rm -f "$NEW_CONTAINER"
    exit 1
fi

echo "New container is healthy."

# Save current Nginx configuration for rollback
sudo cp /etc/nginx/conf.d/active-upstream.conf \
    /tmp/active-upstream.conf.backup 2>/dev/null || true

# Switch Nginx to the new container
echo "upstream app_backend {
    server 127.0.0.1:$NEW_PORT;
    keepalive 32;
}" | sudo tee /etc/nginx/conf.d/active-upstream.conf >/dev/null

if ! sudo nginx -t; then
    echo "Nginx configuration failed. Restoring backup."
    if [ -f /tmp/active-upstream.conf.backup ]; then
        sudo cp /tmp/active-upstream.conf.backup \
            /etc/nginx/conf.d/active-upstream.conf
    fi
    docker rm -f "$NEW_CONTAINER"
    exit 1
fi

sudo systemctl reload nginx

# Record the active port
echo "$NEW_PORT" > "$ACTIVE_FILE"

# Stop the previous container after switching
if [ -n "$OLD_PORT" ]; then
    sleep 10
    docker stop "$OLD_CONTAINER" 2>/dev/null || true
    docker rm "$OLD_CONTAINER" 2>/dev/null || true
fi

echo "Deployment completed successfully!"
echo "Active version: $VERSION"
echo "Active port: $NEW_PORT"
