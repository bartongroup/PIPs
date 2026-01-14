FROM tomcat:8.5-jre8-alpine

# Remove default webapps
RUN rm -rf /usr/local/tomcat/webapps/*

# Copy PIPs webapp
COPY pips/ /usr/local/tomcat/webapps/pips/

# Update log4j to use container-appropriate path
RUN sed -i 's|/homes/www-pip/tomcat/logs/www-pips.log|/usr/local/tomcat/logs/www-pips.log|g' \
    /usr/local/tomcat/webapps/pips/WEB-INF/classes/log4j.properties

# Expose HTTP port
EXPOSE 8080

# Use default Tomcat startup
CMD ["catalina.sh", "run"]
