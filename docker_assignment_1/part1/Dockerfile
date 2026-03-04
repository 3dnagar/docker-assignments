FROM nginx:alpine
COPY monitor.sh /usr/local/bin/monitor.sh
RUN chmod +x /usr/local/bin/monitor.sh

# This tells Docker: Start the script in the background AND start Nginx in the foreground
CMD ["sh", "-c", "/usr/local/bin/monitor.sh & nginx -g 'daemon off;'"]
