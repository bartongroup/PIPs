FROM tomcat:8.5-jre8-alpine

# Install runtime dependencies
# perl for Blast_OO.pl script (BLAST functionality requires cluster environment)
RUN apk add --no-cache perl

# Remove default webapps
RUN rm -rf /usr/local/tomcat/webapps/*

# Copy PIPs webapp
COPY pips/ /usr/local/tomcat/webapps/pips/

# Copy external dependencies
COPY dependencies/bin/ /opt/pips/bin/
COPY dependencies/database/ /opt/pips/database/

# Create working directories with appropriate permissions
RUN mkdir -p /opt/pips/tmp /opt/pips/query && \
    chmod +x /opt/pips/bin/* && \
    chmod 1777 /opt/pips/tmp /opt/pips/query

# Update log4j to use container-appropriate path
RUN sed -i 's|/homes/www-pip/tomcat/logs/www-pips.log|/usr/local/tomcat/logs/www-pips.log|g' \
    /usr/local/tomcat/webapps/pips/WEB-INF/classes/log4j.properties

# Expose HTTP port
EXPOSE 8080

# Use default Tomcat startup
CMD ["catalina.sh", "run"]
