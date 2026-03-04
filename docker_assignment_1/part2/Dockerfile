FROM ubuntu:24.04

# Copy our script into the image
COPY setup_ninjas.sh /usr/local/bin/setup_ninjas.sh

# Make the script executable and run it to set up the system
RUN chmod +x /usr/local/bin/setup_ninjas.sh && /usr/local/bin/setup_ninjas.sh

# This keeps the container running so we can log in and test
CMD ["tail", "-f", "/dev/null"]
