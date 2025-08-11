# FlexLM License Server Docker Container

This repository provides a simple Docker container for running the Flex License Manager (FlexLM) server, suitable for Xilinx and other FlexLM-based licensed software.

## Features
- Based on Ubuntu Jammy (22.04) for compatibility with legacy FlexLM binaries
- Mount your license file at runtime
- Exposes the default FlexLM port (27000)

## Usage

### 1. Build the Docker Image

```
docker build -t spontaneousduck/flexlm .
```


### 2. Prepare Your License and FlexLM Zip Files

Place your FlexLM license file (e.g., `license.lic`) and the FlexLM zip file (e.g., `linux__flexm_v11.17.2.0.zip`) in the root of this repository. Both files must be mounted into the container at runtime.

### 3. Run with Docker Compose

Edit the `docker-compose.yml` if you need to change the license file path or port.

Start the server:

```
docker compose up -d
```


This will:
- Start the FlexLM server
- Mount your license file into the container at `/home/xilinx_xup.lic`
- Mount your FlexLM zip file into the container at `/home/linux__flexm_v11.17.2.0.zip`
- Expose port 27000 (edit `docker-compose.yml` if your license uses a different port)

### 4. Check Server Status

To see logs:

```
docker compose logs -f
```

To check running containers:

```
docker ps
```

## Environment Variables
- `LM_LICENSE_FILE`: Path to the license file inside the container (default: `/licenses/license.lic`)

## Notes
- This image does **not** include any Xilinx or Flexera proprietary files. You must provide your own FlexLM executables (as a zip file) and license file, and mount them at runtime.
- Make sure you comply with your software vendor's license terms.

## License
This repository contains only open-source Docker build instructions. All proprietary binaries and license files must be supplied by the user.
