#!/bin/sh

# Set the write directory path inside the container environment
BACKUP_DIR="/backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

mkdir -p $BACKUP_DIR
echo "Starting multi-environment database backup..."

# Use native /bin/sh syntax to extract all database structures
docker exec master-db mysqldump -uroot -p"root_secure_password" --all-databases 2>/dev/null | gzip > "$BACKUP_DIR/db_backup_$TIMESTAMP.sql.gz"

if [ $? -eq 0 ]; then
    echo "Saved archive: db_backup_$TIMESTAMP.sql.gz"
    # Automatically delete files older than 7 days to preserve space
    find $BACKUP_DIR -type f -name "*.sql.gz" -mtime +7 -delete
else
    echo "Database extraction failed."
    exit 1
fi
