# Service Management Script
# Helps manage running service processes and ports

param(
    [Parameter(Mandatory=$false)]
    [ValidateSet("status", "stop", "stop-all", "help")]
    [string]$Action = "status"
)

$ErrorActionPreference = "Continue"

# Define service ports
$services = @(
    @{ Name = "Gateway"; HttpsPort = 7001; HttpPort = 5001 },
    @{ Name = "HealthService"; HttpsPort = 7002; HttpPort = 5002 },
    @{ Name = "DiagnosticsService"; HttpsPort = 7003; HttpPort = 5003 },
    @{ Name = "WebhooksService"; HttpsPort = 7004; HttpPort = 5004 },
    @{ Name = "IssuesService"; HttpsPort = 7005; HttpPort = 5005 }
)

function Get-ProcessOnPort {
    param([int]$Port)
    
    $netstatOutput = netstat -ano | Select-String ":$Port\s" | Select-Object -First 1
    
    if ($netstatOutput) {
        $line = $netstatOutput.Line
        if ($line -match '\s+(\d+)\s*$') {
            return $matches[1]
        }
    }
    
    return $null
}

function Show-ServiceStatus {
    Write-Host "=== Service Port Status ===" -ForegroundColor Cyan
    Write-Host ""
    
    $runningServices = @()
    
    foreach ($service in $services) {
        Write-Host "$($service.Name):" -ForegroundColor White
        
        # Check HTTPS port
        $httpsPid = Get-ProcessOnPort -Port $service.HttpsPort
        if ($httpsPid) {
            Write-Host "  HTTPS Port $($service.HttpsPort): " -NoNewline -ForegroundColor Yellow
            Write-Host "IN USE (PID: $httpsPid)" -ForegroundColor Red
            $runningServices += @{ Service = $service.Name; Port = $service.HttpsPort; Pid = $httpsPid; Protocol = "HTTPS" }
        } else {
            Write-Host "  HTTPS Port $($service.HttpsPort): " -NoNewline -ForegroundColor Yellow
            Write-Host "FREE" -ForegroundColor Green
        }
        
        # Check HTTP port
        $httpPid = Get-ProcessOnPort -Port $service.HttpPort
        if ($httpPid) {
            Write-Host "  HTTP  Port $($service.HttpPort): " -NoNewline -ForegroundColor Yellow
            Write-Host "IN USE (PID: $httpPid)" -ForegroundColor Red
            $runningServices += @{ Service = $service.Name; Port = $service.HttpPort; Pid = $httpPid; Protocol = "HTTP" }
        } else {
            Write-Host "  HTTP  Port $($service.HttpPort): " -NoNewline -ForegroundColor Yellow
            Write-Host "FREE" -ForegroundColor Green
        }
        
        Write-Host ""
    }
    
    if ($runningServices.Count -gt 0) {
        Write-Host "=== Running Services ===" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "To stop a service, use:" -ForegroundColor Yellow
        Write-Host "  .\manage-services.ps1 -Action stop" -ForegroundColor Gray
        Write-Host ""
        Write-Host "To stop all services:" -ForegroundColor Yellow
        Write-Host "  .\manage-services.ps1 -Action stop-all" -ForegroundColor Gray
        Write-Host ""
    } else {
        Write-Host "✅ All service ports are free!" -ForegroundColor Green
        Write-Host ""
    }
    
    return $runningServices
}

function Stop-ServiceByPort {
    Write-Host "=== Stop Service by Port ===" -ForegroundColor Cyan
    Write-Host ""
    
    $port = Read-Host "Enter port number to free (e.g., 5001, 7001)"
    
    if (-not $port) {
        Write-Host "❌ No port specified" -ForegroundColor Red
        return
    }
    
    $pid = Get-ProcessOnPort -Port $port
    
    if ($pid) {
        Write-Host "Found process $pid using port $port" -ForegroundColor Yellow
        
        try {
            Stop-Process -Id $pid -Force
            Write-Host "✅ Process $pid stopped successfully" -ForegroundColor Green
            
            # Verify
            Start-Sleep -Seconds 1
            $stillRunning = Get-ProcessOnPort -Port $port
            if (-not $stillRunning) {
                Write-Host "✅ Port $port is now free" -ForegroundColor Green
            } else {
                Write-Host "⚠️  Port $port may still be in use" -ForegroundColor Yellow
            }
        }
        catch {
            Write-Host "❌ Error stopping process: $_" -ForegroundColor Red
        }
    } else {
        Write-Host "✅ Port $port is already free" -ForegroundColor Green
    }
    
    Write-Host ""
}

function Stop-AllServices {
    Write-Host "=== Stop All Services ===" -ForegroundColor Cyan
    Write-Host ""
    
    $runningServices = Show-ServiceStatus
    
    if ($runningServices.Count -eq 0) {
        Write-Host "No services to stop." -ForegroundColor Green
        return
    }
    
    Write-Host "Found $($runningServices.Count) running service(s)" -ForegroundColor Yellow
    $confirm = Read-Host "Stop all services? (y/n)"
    
    if ($confirm -ne 'y') {
        Write-Host "Cancelled." -ForegroundColor Yellow
        return
    }
    
    Write-Host ""
    $uniquePids = $runningServices | Select-Object -ExpandProperty Pid -Unique
    
    foreach ($pid in $uniquePids) {
        try {
            Write-Host "Stopping process $pid..." -NoNewline
            Stop-Process -Id $pid -Force -ErrorAction Stop
            Write-Host " ✅" -ForegroundColor Green
        }
        catch {
            Write-Host " ❌ Error: $_" -ForegroundColor Red
        }
    }
    
    Write-Host ""
    Write-Host "Waiting for ports to be released..." -ForegroundColor Yellow
    Start-Sleep -Seconds 2
    
    Write-Host ""
    Show-ServiceStatus | Out-Null
}

function Show-Help {
    Write-Host "=== Service Management Script ===" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Usage:" -ForegroundColor White
    Write-Host "  .\manage-services.ps1 [-Action <action>]" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Actions:" -ForegroundColor White
    Write-Host "  status    - Show status of all service ports (default)" -ForegroundColor Gray
    Write-Host "  stop      - Stop a service by port number (interactive)" -ForegroundColor Gray
    Write-Host "  stop-all  - Stop all running services" -ForegroundColor Gray
    Write-Host "  help      - Show this help message" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Examples:" -ForegroundColor White
    Write-Host "  .\manage-services.ps1" -ForegroundColor Gray
    Write-Host "  .\manage-services.ps1 -Action status" -ForegroundColor Gray
    Write-Host "  .\manage-services.ps1 -Action stop" -ForegroundColor Gray
    Write-Host "  .\manage-services.ps1 -Action stop-all" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Service Ports:" -ForegroundColor White
    foreach ($service in $services) {
        Write-Host "  $($service.Name): HTTPS=$($service.HttpsPort), HTTP=$($service.HttpPort)" -ForegroundColor Gray
    }
    Write-Host ""
}

# Main script logic
switch ($Action) {
    "status" {
        Show-ServiceStatus | Out-Null
    }
    "stop" {
        Stop-ServiceByPort
    }
    "stop-all" {
        Stop-AllServices
    }
    "help" {
        Show-Help
    }
    default {
        Show-ServiceStatus | Out-Null
    }
}

