# Service Verification Script
# This script builds all C# services and optionally tests their health endpoints

param(
    [switch]$BuildOnly,
    [switch]$TestHealth
)

$ErrorActionPreference = "Stop"
$projectRoot = $PSScriptRoot

Write-Host "=== AEC Project Health Orchestrator - Service Verification ===" -ForegroundColor Cyan
Write-Host ""

# Define services
$services = @(
    @{ Name = "Gateway"; Path = "src/gateway/Gateway/Gateway.csproj"; Port = 7001 },
    @{ Name = "HealthService"; Path = "src/health-service/HealthService/HealthService.csproj"; Port = 7002 },
    @{ Name = "DiagnosticsService"; Path = "src/diagnostics-service/DiagnosticsService/DiagnosticsService.csproj"; Port = 7003 },
    @{ Name = "WebhooksService"; Path = "src/webhooks-service/WebhooksService/WebhooksService.csproj"; Port = 7004 },
    @{ Name = "IssuesService"; Path = "src/issues-service/IssuesService/IssuesService.csproj"; Port = 7005 }
)

# Build all services
Write-Host "Building all services..." -ForegroundColor Yellow
Write-Host ""

$buildResults = @()

foreach ($service in $services) {
    Write-Host "Building $($service.Name)..." -ForegroundColor White
    
    $projectPath = Join-Path $projectRoot $service.Path
    
    try {
        $output = dotnet build $projectPath 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  ✅ $($service.Name) built successfully" -ForegroundColor Green
            $buildResults += @{ Service = $service.Name; Status = "Success"; Error = $null }
        }
        else {
            Write-Host "  ❌ $($service.Name) build failed" -ForegroundColor Red
            $buildResults += @{ Service = $service.Name; Status = "Failed"; Error = $output }
        }
    }
    catch {
        Write-Host "  ❌ $($service.Name) build error: $_" -ForegroundColor Red
        $buildResults += @{ Service = $service.Name; Status = "Error"; Error = $_.Exception.Message }
    }
    
    Write-Host ""
}

# Summary
Write-Host "=== Build Summary ===" -ForegroundColor Cyan
$successCount = ($buildResults | Where-Object { $_.Status -eq "Success" }).Count
$totalCount = $buildResults.Count

Write-Host "Successfully built: $successCount/$totalCount services" -ForegroundColor $(if ($successCount -eq $totalCount) { "Green" } else { "Yellow" })
Write-Host ""

# Test health endpoints if requested
if ($TestHealth) {
    Write-Host "=== Testing Health Endpoints ===" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "To test health endpoints, start each service and run:" -ForegroundColor Yellow
    Write-Host ""
    
    foreach ($service in $services) {
        $url = "https://localhost:$($service.Port)/healthz"
        Write-Host "  # $($service.Name)"
        Write-Host "  Invoke-WebRequest -Uri $url -SkipCertificateCheck" -ForegroundColor Gray
        Write-Host ""
    }
    
    Write-Host "Or use curl:" -ForegroundColor Yellow
    Write-Host ""
    
    foreach ($service in $services) {
        $url = "https://localhost:$($service.Port)/healthz"
        Write-Host "  curl $url" -ForegroundColor Gray
    }
    Write-Host ""
}

# Show next steps
Write-Host "=== Next Steps ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. Review documentation:" -ForegroundColor White
Write-Host "   - docs/QUICK-START.md" -ForegroundColor Gray
Write-Host "   - docs/architecture/services-overview.md" -ForegroundColor Gray
Write-Host "   - docs/architecture/service-architecture.md" -ForegroundColor Gray
Write-Host ""
Write-Host "2. Run a service:" -ForegroundColor White
Write-Host "   cd src/gateway/Gateway" -ForegroundColor Gray
Write-Host "   dotnet run" -ForegroundColor Gray
Write-Host ""
Write-Host "3. Access Swagger UI:" -ForegroundColor White
Write-Host "   https://localhost:7001/swagger" -ForegroundColor Gray
Write-Host ""
Write-Host "4. Test health endpoint:" -ForegroundColor White
Write-Host "   Invoke-WebRequest -Uri https://localhost:7001/healthz -SkipCertificateCheck" -ForegroundColor Gray
Write-Host ""

# Exit with appropriate code
if ($successCount -eq $totalCount) {
    Write-Host "✅ All services verified successfully!" -ForegroundColor Green
    exit 0
}
else {
    Write-Host "⚠️  Some services failed verification" -ForegroundColor Yellow
    exit 1
}

