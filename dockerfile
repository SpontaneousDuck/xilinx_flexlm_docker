# Xilinx FlexLM license server. Contains no Xilinx files: the FlexLM zip and the license are mounted at run time.
# Ubuntu 22.04 is on Xilinx's supported list. lmgrd is an LSB binary: it asks for the LSB loader, which is the
# normal glibc loader under another name (the lsb-core package would add ~400 MB for just that link).
FROM ubuntu:22.04

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends unzip \
 && rm -rf /var/lib/apt/lists/* \
 && ln -s /lib64/ld-linux-x86-64.so.2 /lib64/ld-lsb-x86-64.so.3

COPY flexlm-entrypoint.sh /usr/local/bin/flexlm-entrypoint.sh
RUN chmod +x /usr/local/bin/flexlm-entrypoint.sh

ENV PATH=/opt/flexlm:$PATH LD_LIBRARY_PATH=/opt/flexlm
EXPOSE 2100 2101
HEALTHCHECK --interval=1m --timeout=15s --start-period=30s \
  CMD lmutil lmstat -c "$(cat /tmp/license-path)" | grep -q "license server UP"
ENTRYPOINT ["/usr/local/bin/flexlm-entrypoint.sh"]
