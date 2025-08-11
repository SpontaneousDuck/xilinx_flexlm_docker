FROM phusion/baseimage:jammy-1.0.4

# Install unzip and lsb-core for FlexLM
RUN apt update && apt install -y unzip lsb-core

# Copy entrypoint and start scripts
COPY flexlm-entrypoint.sh /usr/local/bin/flexlm-entrypoint.sh
RUN chmod +x /usr/local/bin/flexlm-entrypoint.sh

# Set entrypoint
ENTRYPOINT ["/usr/local/bin/flexlm-entrypoint.sh"]
