# Milvus Docker Installation Guide for Windows

This guide will help you install and run Milvus vector database using Docker on your Windows machine.

## Prerequisites

- Docker Desktop installed and running on Windows
- PowerShell (built-in with Windows)
- Internet connection for downloading Docker images

## Installation Steps

### Method 1: Automated Installation (Recommended)

1. **Download the PowerShell script** (`install-milvus-docker.ps1`)

2. **Open PowerShell as Administrator**
   - Press `Win + X` and select "Windows PowerShell (Admin)"
   
3. **Navigate to the script location**
   ```powershell
   cd C:\path\to\script
   ```

4. **Run the installation script**
   ```powershell
   .\install-milvus-docker.ps1
   ```

The script will:
- ✓ Check if Docker is running
- ✓ Create installation directory at `%USERPROFILE%\milvus-docker`
- ✓ Download the official docker-compose.yml from Milvus GitHub
- ✓ Pull all required Docker images
- ✓ Start Milvus containers
- ✓ Verify installation

### Method 2: Manual Installation

If you prefer to install manually, follow these steps:

#### Step 1: Create Installation Directory

```powershell
# Create directory
New-Item -ItemType Directory -Path "$HOME\milvus-docker" -Force
Set-Location "$HOME\milvus-docker"
```

#### Step 2: Download Docker Compose File

```powershell
# Download docker-compose.yml
$url = "https://github.com/milvus-io/milvus/releases/download/v2.4.17/milvus-standalone-docker-compose.yml"
Invoke-WebRequest -Uri $url -OutFile "docker-compose.yml"
```

#### Step 3: Pull Docker Images

```powershell
# Pull all required images
docker compose pull
```

#### Step 4: Start Milvus

```powershell
# Start containers in detached mode
docker compose up -d
```

#### Step 5: Verify Installation

```powershell
# Check container status
docker compose ps

# View logs
docker compose logs -f
```

## Connection Information

Once installed, Milvus will be accessible at:

- **Milvus Server**: `localhost:19530`
- **Attu Web UI**: http://localhost:8000 (if using the official compose file with Attu)
- **MinIO Console**: http://localhost:9001 (default credentials: minioadmin/minioadmin)

## Python Connection Example

```python
from pymilvus import connections, utility

# Connect to Milvus
connections.connect(
    alias="default",
    host="localhost",
    port="19530"
)

# Check connection
print(f"Milvus version: {utility.get_server_version()}")

# List collections
print(f"Collections: {utility.list_collections()}")
```

## Common Commands

### Container Management

```powershell
# Navigate to Milvus directory
cd $HOME\milvus-docker

# Start Milvus
docker compose start

# Stop Milvus
docker compose stop

# Restart Milvus
docker compose restart

# View logs
docker compose logs -f

# View logs for specific service
docker compose logs -f standalone

# Check status
docker compose ps

# Shutdown and remove containers (data persists)
docker compose down

# Shutdown and remove all data
docker compose down -v
```

### Troubleshooting Commands

```powershell
# Check if Docker is running
docker ps

# View all containers
docker ps -a

# Check Milvus container health
docker inspect milvus-standalone

# View resource usage
docker stats

# Clean up unused images
docker image prune -a
```

## Port Conflicts

If you encounter port conflicts, you can modify the `docker-compose.yml` file:

Default ports:
- 19530: Milvus gRPC
- 9091: Milvus metrics
- 2379: etcd
- 9000: MinIO API
- 9001: MinIO Console
- 8000: Attu (Web UI)

## Data Persistence

Milvus data is stored in Docker volumes:
- `milvus-etcd`: Metadata storage
- `milvus-minio`: Object storage
- `milvus-standalone`: Milvus data

To back up data:
```powershell
# List volumes
docker volume ls

# Inspect volume location
docker volume inspect milvus-standalone
```

## Uninstallation

To completely remove Milvus:

```powershell
# Navigate to installation directory
cd $HOME\milvus-docker

# Stop and remove containers and volumes
docker compose down -v

# Remove images (optional)
docker rmi milvusdb/milvus:v2.4.17
docker rmi minio/minio:RELEASE.2023-03-20T20-16-18Z
docker rmi quay.io/coreos/etcd:v3.5.5

# Remove installation directory
cd ..
Remove-Item -Recurse -Force milvus-docker
```

## Troubleshooting

### Issue: Docker daemon not running
**Solution**: Start Docker Desktop from Windows Start menu

### Issue: Port already in use
**Solution**: 
1. Find process using port: `netstat -ano | findstr :19530`
2. Kill process or modify port in docker-compose.yml

### Issue: Containers not starting
**Solution**: 
```powershell
# Check logs
docker compose logs -f

# Restart Docker Desktop
# Then try again
docker compose up -d
```

### Issue: Permission denied
**Solution**: Run PowerShell as Administrator

### Issue: Images fail to download
**Solution**: 
- Check internet connection
- Check Docker Hub is accessible
- Try manual pull: `docker pull milvusdb/milvus:v2.4.17`

## Next Steps

After installation:
1. Install PyMilvus: `pip install pymilvus`
2. Explore the Attu Web UI at http://localhost:8000
3. Check out Milvus documentation: https://milvus.io/docs
4. Try example code and tutorials

## Resources

- Official Documentation: https://milvus.io/docs
- GitHub Repository: https://github.com/milvus-io/milvus
- PyMilvus Documentation: https://milvus.io/docs/install-pymilvus.md
- Community Forum: https://discuss.milvus.io
