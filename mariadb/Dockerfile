FROM mariadb:10.11

# Copy SQL dumps and fix permissions
COPY nucleolar/*.sql.gz /docker-entrypoint-initdb.d/
RUN chmod 644 /docker-entrypoint-initdb.d/*.sql.gz

# Set database configuration
ENV MARIADB_ROOT_PASSWORD=rootpassword \
    MARIADB_DATABASE=nucleolar \
    MARIADB_USER=pips \
    MARIADB_PASSWORD=pipspassword
