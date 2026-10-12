# Xilinx FlexLM license server in Docker

Runs AMD/Xilinx's FlexLM license server (`lmgrd` + the `xilinxd` vendor daemon) for floating Vivado/Vitis licenses. The image contains **no Xilinx files**. You supply two files at run time:

- **The license** (`*.lic`), from AMD's licensing site, generated for a host ID (a MAC address).
- **The FlexLM tools zip** (e.g. `linux__flexm_v11.17.2.0.zip`), from AMD's download center ("License Management Tools", Linux).

The image is built by GitHub Actions on every push to `main`: `ghcr.io/spontaneousduck/xilinx_flexlm:latest`.

## Run it

1. Put the license and the zip next to [compose.yaml](compose.yaml). They're git-ignored.
2. `cp .env.example .env` and fill it in from the license's `SERVER` line, `SERVER <host> <hostid> 2100`:
   - `LICENSE_HOST`: the host name.
   - `LICENSE_MAC`: the host ID with colons, e.g. `0011aabbccdd` → `00:11:aa:bb:cc:dd`.
3. `docker compose up -d`, then `docker logs flexlm` should show `xilinxd ... Server started`.

The container gets the license's MAC itself (`mac_address`), so the license works on any Docker host. Clients point at `2100@<server>` (e.g. `XILINXD_LICENSE_FILE=2100@homeserver`). Port 2100 is lmgrd and 2101 is xilinxd (the `VENDOR ... Port=` in the license). If a new license uses different ports, change them in `compose.yaml`.

**Check it:** `docker exec flexlm sh -c 'lmutil lmstat -a -c "$(cat /tmp/license-path)"'` lists each feature and how many are in use. The container's healthcheck runs the same command.

**New license:** replace the `*.lic` file (only one `*.lic` should sit next to `compose.yaml`), update `.env` if the host ID changed, then `docker compose up -d --force-recreate`.

The entrypoint picks the first `*.zip` and `*.lic` in `/flexlm`; set `FLEXLM_ZIP` or `LM_LICENSE_FILE` to choose others.

## Notes

- Base image: Ubuntu 22.04 (on Xilinx's supported list). lmgrd is an LSB binary; the image links the LSB loader name to glibc's loader instead of installing `lsb-core`.
- lmgrd runs as root and warns about it. That's fine in a container on a private network.
- Comply with AMD's license terms. This repository holds only the build instructions.
