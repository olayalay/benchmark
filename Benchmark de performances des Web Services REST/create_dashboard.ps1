# Script to create a Grafana dashboard via API
$grafanaUrl = "http://localhost:3001"
$username = "admin"
$password = "admin"

# Create credentials
$pair = "$($username):$($password)"
$encodedCreds = [System.Convert]::ToBase64String([System.Text.Encoding]::ASCII.GetBytes($pair))
$headers = @{
    "Authorization" = "Basic $encodedCreds"
    "Content-Type" = "application/json"
}

# Dashboard JSON
$dashboard = @{
    dashboard = @{
        title = "REST Services Performance Benchmark"
        tags = @("benchmark", "rest", "performance")
        timezone = "browser"
        schemaVersion = 16
        version = 0
        refresh = "5s"
        panels = @(
            # Panel 1: Heap Memory Usage
            @{
                id = 1
                title = "Heap Memory Usage"
                type = "timeseries"
                gridPos = @{
                    h = 8
                    w = 12
                    x = 0
                    y = 0
                }
                targets = @(
                    @{
                        expr = "jvm_memory_used_bytes{area=`"heap`"}"
                        legendFormat = "{{service}} - Used"
                        refId = "A"
                    }
                )
                fieldConfig = @{
                    defaults = @{
                        unit = "bytes"
                        color = @{
                            mode = "palette-classic"
                        }
                    }
                }
            },
            # Panel 2: Services Status
            @{
                id = 2
                title = "Services Status (UP=1, DOWN=0)"
                type = "stat"
                gridPos = @{
                    h = 8
                    w = 12
                    x = 12
                    y = 0
                }
                targets = @(
                    @{
                        expr = "up{job=~`"jersey|springmvc|springdata`"}"
                        legendFormat = "{{service}}"
                        refId = "A"
                    }
                )
                fieldConfig = @{
                    defaults = @{
                        color = @{
                            mode = "thresholds"
                        }
                        thresholds = @{
                            mode = "absolute"
                            steps = @(
                                @{ value = $null; color = "red" }
                                @{ value = 1; color = "green" }
                            )
                        }
                    }
                }
            },
            # Panel 3: HTTP Request Rate
            @{
                id = 3
                title = "HTTP Requests per Second"
                type = "timeseries"
                gridPos = @{
                    h = 8
                    w = 12
                    x = 0
                    y = 8
                }
                targets = @(
                    @{
                        expr = "rate(http_server_requests_seconds_count[1m])"
                        legendFormat = "{{service}} - {{uri}}"
                        refId = "A"
                    }
                )
                fieldConfig = @{
                    defaults = @{
                        unit = "reqps"
                        color = @{
                            mode = "palette-classic"
                        }
                    }
                }
            },
            # Panel 4: CPU Usage
            @{
                id = 4
                title = "CPU Usage"
                type = "timeseries"
                gridPos = @{
                    h = 8
                    w = 12
                    x = 12
                    y = 8
                }
                targets = @(
                    @{
                        expr = "process_cpu_usage"
                        legendFormat = "{{service}}"
                        refId = "A"
                    }
                )
                fieldConfig = @{
                    defaults = @{
                        unit = "percentunit"
                        min = 0
                        max = 1
                        color = @{
                            mode = "palette-classic"
                        }
                    }
                }
            },
            # Panel 5: HikariCP Active Connections
            @{
                id = 5
                title = "Database Connections (HikariCP)"
                type = "timeseries"
                gridPos = @{
                    h = 8
                    w = 12
                    x = 0
                    y = 16
                }
                targets = @(
                    @{
                        expr = "hikaricp_connections_active"
                        legendFormat = "{{service}} - Active"
                        refId = "A"
                    },
                    @{
                        expr = "hikaricp_connections_idle"
                        legendFormat = "{{service}} - Idle"
                        refId = "B"
                    }
                )
                fieldConfig = @{
                    defaults = @{
                        unit = "short"
                        color = @{
                            mode = "palette-classic"
                        }
                    }
                }
            },
            # Panel 6: GC Time
            @{
                id = 6
                title = "Garbage Collection Time"
                type = "timeseries"
                gridPos = @{
                    h = 8
                    w = 12
                    x = 12
                    y = 16
                }
                targets = @(
                    @{
                        expr = "rate(jvm_gc_pause_seconds_sum[1m])"
                        legendFormat = "{{service}} - {{action}}"
                        refId = "A"
                    }
                )
                fieldConfig = @{
                    defaults = @{
                        unit = "s"
                        color = @{
                            mode = "palette-classic"
                        }
                    }
                }
            },
            # Panel 7: Thread Count
            @{
                id = 7
                title = "JVM Threads"
                type = "timeseries"
                gridPos = @{
                    h = 8
                    w = 12
                    x = 0
                    y = 24
                }
                targets = @(
                    @{
                        expr = "jvm_threads_live_threads"
                        legendFormat = "{{service}} - Live"
                        refId = "A"
                    }
                )
                fieldConfig = @{
                    defaults = @{
                        unit = "short"
                        color = @{
                            mode = "palette-classic"
                        }
                    }
                }
            },
            # Panel 8: HTTP Response Time
            @{
                id = 8
                title = "HTTP Response Time (avg)"
                type = "timeseries"
                gridPos = @{
                    h = 8
                    w = 12
                    x = 12
                    y = 24
                }
                targets = @(
                    @{
                        expr = "rate(http_server_requests_seconds_sum[1m]) / rate(http_server_requests_seconds_count[1m])"
                        legendFormat = "{{service}} - {{uri}}"
                        refId = "A"
                    }
                )
                fieldConfig = @{
                    defaults = @{
                        unit = "s"
                        color = @{
                            mode = "palette-classic"
                        }
                    }
                }
            }
        )
    }
    overwrite = $true
} | ConvertTo-Json -Depth 20

Write-Host "Creating dashboard in Grafana..." -ForegroundColor Cyan

try {
    $response = Invoke-RestMethod -Uri "$grafanaUrl/api/dashboards/db" -Method Post -Headers $headers -Body $dashboard
    Write-Host "Dashboard created successfully!" -ForegroundColor Green
    Write-Host "Dashboard URL: $grafanaUrl$($response.url)" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Open this URL in your browser to see the dashboard:" -ForegroundColor Cyan
    Write-Host "$grafanaUrl$($response.url)" -ForegroundColor White
}
catch {
    Write-Host "Error creating dashboard: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Response: $($_.ErrorDetails.Message)" -ForegroundColor Red
}
