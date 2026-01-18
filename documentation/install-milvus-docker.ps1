# Milvus Docker Installation Script for Windows
# This script downloads and runs Milvus standalone using Docker Compose

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Milvus Docker Installation Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Check if Docker is running
Write-Host "Step 1: Checking if Docker is running..." -ForegroundColor Yellow
try {
    $dockerVersion = docker --version
    Write-Host "✓ Docker is installed: $dockerVersion" -ForegroundColor Green
    
    docker ps | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Docker daemon is running" -ForegroundColor Green
    } else {
        Write-Host "✗ Docker daemon is not running. Please start Docker Desktop." -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "✗ Docker is not installed or not in PATH. Please install Docker Desktop." -ForegroundColor Red
    exit 1
}
Write-Host ""

# Step 2: Check if Docker Compose is available
Write-Host "Step 2: Checking Docker Compose..." -ForegroundColor Yellow
try {
    $composeVersion = docker compose version
    Write-Host "✓ Docker Compose is available: $composeVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker Compose is not available. Please update Docker Desktop." -ForegroundColor Red
    exit 1
}
Write-Host ""

# Step 3: Create installation directory
Write-Host "Step 3: Creating Milvus installation directory..." -ForegroundColor Yellow
$milvusDir = Join-Path $HOME "milvus-docker"
if (-Not (Test-Path $milvusDir)) {
    New-Item -ItemType Directory -Path $milvusDir | Out-Null
    Write-Host "✓ Created directory: $milvusDir" -ForegroundColor Green
} else {
    Write-Host "✓ Directory already exists: $milvusDir" -ForegroundColor Green
}
Set-Location $milvusDir
Write-Host ""

# Step 4: Download docker-compose.yml from Milvus repository
Write-Host "Step 4: Downloading docker-compose.yml from Milvus GitHub..." -ForegroundColor Yellow
$composeUrl = "https://github.com/milvus-io/milvus/releases/download/v2.4.17/milvus-standalone-docker-compose.yml"
$composePath = Join-Path $milvusDir "docker-compose.yml"

try {
    Invoke-WebRequest -Uri $composeUrl -OutFile $composePath -UseBasicParsing
    Write-Host "✓ Downloaded docker-compose.yml" -ForegroundColor Green
} catch {
    Write-Host "✗ Failed to download docker-compose.yml: $_" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Step 5: Create volumes directory for data persistence
Write-Host "Step 5: Creating volumes directory for data persistence..." -ForegroundColor Yellow
$volumesDir = Join-Path $milvusDir "volumes"
if (-Not (Test-Path $volumesDir)) {
    New-Item -ItemType Directory -Path $volumesDir | Out-Null
    @("milvus", "etcd", "minio") | ForEach-Object {
        New-Item -ItemType Directory -Path (Join-Path $volumesDir $_) -Force | Out-Null
    }
    Write-Host "✓ Created volumes directory structure" -ForegroundColor Green
} else {
    Write-Host "✓ Volumes directory already exists" -ForegroundColor Green
}
Write-Host ""

# Step 6: Pull Milvus Docker images
Write-Host "Step 6: Pulling Milvus Docker images (this may take a few minutes)..." -ForegroundColor Yellow
try {
    docker compose pull
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Successfully pulled all required images" -ForegroundColor Green
    } else {
        Write-Host "✗ Failed to pull images" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "✗ Error pulling images: $_" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Step 7: Start Milvus containers
Write-Host "Step 7: Starting Milvus containers..." -ForegroundColor Yellow
try {
    docker compose up -d
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Milvus containers started successfully" -ForegroundColor Green
    } else {
        Write-Host "✗ Failed to start containers" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "✗ Error starting containers: $_" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Step 8: Wait for Milvus to be ready
Write-Host "Step 8: Waiting for Milvus to be ready (this may take 30-60 seconds)..." -ForegroundColor Yellow
$maxAttempts = 30
$attempt = 0
$ready = $false

while ($attempt -lt $maxAttempts -and -not $ready) {
    Start-Sleep -Seconds 2
    $attempt++
    
    try {
        $health = docker compose ps --format json | ConvertFrom-Json
        $standaloneHealth = $health | Where-Object { $_.Service -eq "standalone" }
        
        if ($standaloneHealth.State -eq "running") {
            $ready = $true
            Write-Host "✓ Milvus is ready!" -ForegroundColor Green
        } else {
            Write-Host "  Attempt $attempt/$maxAttempts - Waiting for Milvus to start..." -ForegroundColor Gray
        }
    } catch {
        Write-Host "  Attempt $attempt/$maxAttempts - Checking status..." -ForegroundColor Gray
    }
}

if (-not $ready) {
    Write-Host "⚠ Milvus may still be starting. Check logs with: docker compose logs -f" -ForegroundColor Yellow
}
Write-Host ""

# Step 9: Display status and connection information
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Installation Complete!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Milvus Connection Information:" -ForegroundColor Green
Write-Host "  Host: localhost" -ForegroundColor White
Write-Host "  Port: 19530" -ForegroundColor White
Write-Host "  Attu (Web UI): http://localhost:8000" -ForegroundColor White
Write-Host ""
Write-Host "Container Status:" -ForegroundColor Green
docker compose ps
Write-Host ""

# Step 10: Display useful commands
Write-Host "Useful Commands:" -ForegroundColor Green
Write-Host "  Stop Milvus:     docker compose stop" -ForegroundColor White
Write-Host "  Start Milvus:    docker compose start" -ForegroundColor White
Write-Host "  Restart Milvus:  docker compose restart" -ForegroundColor White
Write-Host "  View Logs:       docker compose logs -f" -ForegroundColor White
Write-Host "  Shutdown:        docker compose down" -ForegroundColor White
Write-Host "  Remove All Data: docker compose down -v" -ForegroundColor White
Write-Host ""
Write-Host "Installation directory: $milvusDir" -ForegroundColor Cyan
Write-Host ""
