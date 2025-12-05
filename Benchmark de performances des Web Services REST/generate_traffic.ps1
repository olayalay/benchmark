# Script to generate traffic on the 3 REST services
param([int]$RequestCount = 100)

Write-Host "Generating traffic on 3 REST services..." -ForegroundColor Cyan
Write-Host "Number of requests per service: $RequestCount" -ForegroundColor Yellow
Write-Host ""

$jerseyUrl = "http://localhost:8084/api/categories?page=0&size=10"
$springMvcUrl = "http://localhost:8083/api/categories?page=0&size=10"
$springDataUrl = "http://localhost:8082/api/categories?page=0&size=10"

$totalRequests = $RequestCount * 3
$currentRequest = 0

for ($i = 1; $i -le $RequestCount; $i++) {
    # Jersey
    $currentRequest++
    $progress = [math]::Round(($currentRequest / $totalRequests) * 100, 1)
    Write-Progress -Activity "Generating traffic" -Status "$progress% - Request $currentRequest/$totalRequests" -PercentComplete $progress
    try {
        $response = Invoke-WebRequest -Uri $jerseyUrl -UseBasicParsing -TimeoutSec 5 -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            Write-Host "OK Jersey - Request $i/$RequestCount" -ForegroundColor Green
        }
    } catch {
        Write-Host "ERROR Jersey - Request $i/$RequestCount" -ForegroundColor Red
    }
    Start-Sleep -Milliseconds 50
    
    # Spring MVC
    $currentRequest++
    $progress = [math]::Round(($currentRequest / $totalRequests) * 100, 1)
    Write-Progress -Activity "Generating traffic" -Status "$progress% - Request $currentRequest/$totalRequests" -PercentComplete $progress
    try {
        $response = Invoke-WebRequest -Uri $springMvcUrl -UseBasicParsing -TimeoutSec 5 -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            Write-Host "OK Spring MVC - Request $i/$RequestCount" -ForegroundColor Green
        }
    } catch {
        Write-Host "ERROR Spring MVC - Request $i/$RequestCount" -ForegroundColor Red
    }
    Start-Sleep -Milliseconds 50
    
    # Spring Data REST
    $currentRequest++
    $progress = [math]::Round(($currentRequest / $totalRequests) * 100, 1)
    Write-Progress -Activity "Generating traffic" -Status "$progress% - Request $currentRequest/$totalRequests" -PercentComplete $progress
    try {
        $response = Invoke-WebRequest -Uri $springDataUrl -UseBasicParsing -TimeoutSec 5 -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            Write-Host "OK Spring Data REST - Request $i/$RequestCount" -ForegroundColor Green
        }
    } catch {
        Write-Host "ERROR Spring Data REST - Request $i/$RequestCount" -ForegroundColor Red
    }
    Start-Sleep -Milliseconds 50
}

Write-Progress -Activity "Generating traffic" -Completed

Write-Host ""
Write-Host "Traffic generated successfully!" -ForegroundColor Green
Write-Host "Total requests sent: $totalRequests" -ForegroundColor Cyan
Write-Host ""
Write-Host "View data in Grafana:" -ForegroundColor Yellow
Write-Host "  http://localhost:3001 (admin/admin)" -ForegroundColor White
Write-Host "  Dashboards -> Browse -> JVM Metrics" -ForegroundColor White
