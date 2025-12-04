<#
.SYNOPSIS
    Traffic Generator - Visit websites from a list and generate traffic

.DESCRIPTION
    PowerShell script to generate web traffic by visiting a list of websites.
    Useful for testing, analytics validation, or simulating user activity.

.PARAMETER WebsitesFile
    Path to text file containing list of websites (one per line)

.PARAMETER Verbose
    Show detailed output for each visit

.PARAMETER Cycles
    Number of times to cycle through the website list (default: 1)

.PARAMETER Randomize
    Randomize the order of websites in each cycle

.PARAMETER DelayMin
    Minimum delay between requests in seconds (default: 1.0)

.PARAMETER DelayMax
    Maximum delay between requests in seconds (default: 3.0)

.PARAMETER Timeout
    Request timeout in seconds (default: 10)

.PARAMETER MaxRetries
    Maximum number of retries for failed requests (default: 2)

.PARAMETER RetryDelay
    Initial delay between retries in seconds, doubles with each retry (default: 1.0)

.PARAMETER LogFile
    Log file path for structured logging (CSV or JSON format based on extension)

.EXAMPLE
    .\traffic.ps1 -WebsitesFile websites.txt

.EXAMPLE
    .\traffic.ps1 -WebsitesFile websites.txt -VerboseOutput -Cycles 5 -Randomize

.EXAMPLE
    .\traffic.ps1 -WebsitesFile websites.txt -MaxRetries 3 -RetryDelay 2.0

.EXAMPLE
    .\traffic.ps1 -WebsitesFile websites.txt -LogFile "traffic-log.csv"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$true, Position=0)]
    [string]$WebsitesFile,
    
    [Parameter(Mandatory=$false)]
    [switch]$VerboseOutput,
    
    [Parameter(Mandatory=$false)]
    [int]$Cycles = 1,
    
    [Parameter(Mandatory=$false)]
    [switch]$Randomize,
    
    [Parameter(Mandatory=$false)]
    [double]$DelayMin = 1.0,
    
    [Parameter(Mandatory=$false)]
    [double]$DelayMax = 3.0,
    
    [Parameter(Mandatory=$false)]
    [int]$Timeout = 10,
    
    [Parameter(Mandatory=$false)]
    [int]$MaxRetries = 2,
    
    [Parameter(Mandatory=$false)]
    [double]$RetryDelay = 1.0,
    
    [Parameter(Mandatory=$false)]
    [string]$LogFile = $null
)

# Class to manage traffic generation
class TrafficGenerator {
    [bool]$VerboseMode
    [double]$MinDelay
    [double]$MaxDelay
    [int]$Timeout
    [int]$MaxRetries
    [double]$RetryDelay
    [string]$LogFile
    [string]$LogFormat
    [System.Collections.ArrayList]$LogEntries
    [int]$Successful
    [int]$Failed
    
    TrafficGenerator([bool]$verbose, [double]$minDelay, [double]$maxDelay, [int]$timeout, [int]$maxRetries, [double]$retryDelay, [string]$logFile) {
        $this.VerboseMode = $verbose
        $this.MinDelay = $minDelay
        $this.MaxDelay = $maxDelay
        $this.Timeout = $timeout
        $this.MaxRetries = $maxRetries
        $this.RetryDelay = $retryDelay
        $this.LogFile = $logFile
        $this.LogEntries = [System.Collections.ArrayList]::new()
        $this.Successful = 0
        $this.Failed = 0
        
        # Determine log format from file extension
        if ($logFile) {
            if ($logFile.EndsWith('.json')) {
                $this.LogFormat = 'json'
            }
            elseif ($logFile.EndsWith('.csv')) {
                $this.LogFormat = 'csv'
            }
            else {
                # Default to CSV if no extension specified
                $this.LogFormat = 'csv'
                $this.LogFile = "$logFile.csv"
            }
        }
    }
    
    [string[]] LoadWebsites([string]$filepath) {
        if (-not (Test-Path $filepath)) {
            Write-Error "Error: File '$filepath' not found"
            exit 1
        }
        
        try {
            $websites = Get-Content $filepath | Where-Object {
                $_.Trim() -ne "" -and -not $_.StartsWith("#")
            }
            
            # Normalize URLs - add https:// if missing
            $normalized = @()
            foreach ($url in $websites) {
                $url = $url.Trim()
                if (-not ($url.StartsWith("http://") -or $url.StartsWith("https://"))) {
                    $url = "https://$url"
                }
                $normalized += $url
            }
            
            return $normalized
        }
        catch {
            Write-Error "Error reading file: $_"
            exit 1
        }
    }
    
    [bool] VisitWebsite([string]$url) {
        $attempt = 0
        $startTime = Get-Date
        
        while ($attempt -le $this.MaxRetries) {
            try {
                if ($this.VerboseMode) {
                    if ($attempt -gt 0) {
                        Write-Host "Visiting: $url... (retry $attempt/$($this.MaxRetries))" -NoNewline
                    }
                    else {
                        Write-Host "Visiting: $url..." -NoNewline
                    }
                }
                
                # Make web request
                $response = Invoke-WebRequest -Uri $url -TimeoutSec $this.Timeout -UseBasicParsing -MaximumRedirection 5 -ErrorAction Stop
                $responseTime = ((Get-Date) - $startTime).TotalMilliseconds
                $bytesReceived = $response.Content.Length
                
                # Log the visit
                $this.LogVisit($url, $response.StatusCode, $responseTime, $bytesReceived, $true, $null, $attempt)
                
                if ($response.StatusCode -eq 200) {
                    if ($this.VerboseMode) {
                        Write-Host " `u{2713} Success ($bytesReceived bytes)" -ForegroundColor Green
                    }
                    $this.Successful++
                    return $true
                }
                else {
                    if ($this.VerboseMode) {
                        Write-Host " `u{26A0} Status $($response.StatusCode)" -ForegroundColor Yellow
                    }
                    # Non-200 status codes are permanent failures, don't retry
                    $this.Failed++
                    return $false
                }
            }
            catch {
                # Determine if error is transient
                $isTransient = $this.IsTransientError($_.Exception)
                
                if ($attempt -lt $this.MaxRetries -and $isTransient) {
                    # Transient error - retry with exponential backoff
                    $backoffDelay = $this.RetryDelay * [Math]::Pow(2, $attempt)
                    if ($this.VerboseMode) {
                        Write-Host " `u{2717} Failed: $($_.Exception.Message)" -ForegroundColor Red
                        Write-Host "  Retrying in $([math]::Round($backoffDelay, 1))s..." -NoNewline -ForegroundColor Gray
                    }
                    Start-Sleep -Seconds $backoffDelay
                    $attempt++
                }
                else {
                    # Permanent failure or max retries exceeded
                    $responseTime = ((Get-Date) - $startTime).TotalMilliseconds
                    $errorMessage = $_.Exception.Message
                    
                    # Log the failed visit
                    $this.LogVisit($url, $null, $responseTime, 0, $false, $errorMessage, $attempt)
                    
                    if ($this.VerboseMode) {
                        if ($isTransient) {
                            Write-Host " `u{2717} Failed after $($attempt + 1) attempts: $errorMessage" -ForegroundColor Red
                        }
                        else {
                            Write-Host " `u{2717} Failed (permanent): $errorMessage" -ForegroundColor Red
                        }
                    }
                    $this.Failed++
                    return $false
                }
            }
        }
        
        $this.Failed++
        return $false
    }
    
    [void] LogVisit([string]$url, $statusCode, [double]$responseTimeMs, [int]$bytesReceived, [bool]$success, [string]$error, [int]$retries) {
        if (-not $this.LogFile) {
            return
        }
        
        $logEntry = [PSCustomObject]@{
            timestamp = (Get-Date).ToString("yyyy-MM-ddTHH:mm:ss.fffK")
            url = $url
            status_code = if ($statusCode) { $statusCode } else { "N/A" }
            response_time_ms = [math]::Round($responseTimeMs, 2)
            bytes_received = $bytesReceived
            success = $success
            error = if ($error) { $error } else { "" }
            retries = $retries
        }
        
        [void]$this.LogEntries.Add($logEntry)
    }
    
    [void] WriteLogs() {
        if (-not $this.LogFile -or $this.LogEntries.Count -eq 0) {
            return
        }
        
        try {
            if ($this.LogFormat -eq 'json') {
                $this.LogEntries | ConvertTo-Json | Out-File -FilePath $this.LogFile -Encoding UTF8
            }
            elseif ($this.LogFormat -eq 'csv') {
                $this.LogEntries | Export-Csv -Path $this.LogFile -NoTypeInformation -Encoding UTF8
            }
            
            if ($this.VerboseMode) {
                Write-Host "`nLogs written to: $($this.LogFile)"
            }
        }
        catch {
            Write-Warning "Failed to write logs to $($this.LogFile): $_"
        }
    }
    
    [bool] IsTransientError([System.Exception]$exception) {
        # Determine if an error is transient (should retry) or permanent (should skip)
        $transientPatterns = @(
            "timed out",
            "timeout",
            "connection",
            "network",
            "temporarily unavailable",
            "service unavailable",
            "502",
            "503",
            "504"
        )
        
        $permanentPatterns = @(
            "invalid url",
            "invalid uri",
            "not found",
            "404",
            "forbidden",
            "403",
            "unauthorized",
            "401"
        )
        
        $errorMessage = $exception.Message.ToLower()
        
        # Check for permanent errors first
        foreach ($pattern in $permanentPatterns) {
            if ($errorMessage -match $pattern) {
                return $false
            }
        }
        
        # Check for transient errors
        foreach ($pattern in $transientPatterns) {
            if ($errorMessage -match $pattern) {
                return $true
            }
        }
        
        # Check exception type
        $exceptionType = $exception.GetType().Name
        if ($exceptionType -match "WebException|IOException|SocketException") {
            return $true
        }
        
        # Default to transient for unknown errors
        return $true
    }
    
    [void] GenerateTraffic([string[]]$websites, [int]$cycles, [bool]$randomize) {
        $totalVisits = $websites.Count * $cycles
        
        Write-Host "Starting traffic generation..." -ForegroundColor Cyan
        Write-Host "Websites: $($websites.Count)"
        Write-Host "Cycles: $cycles"
        Write-Host "Total visits: $totalVisits"
        Write-Host ("-" * 60)
        
        for ($cycle = 0; $cycle -lt $cycles; $cycle++) {
            if ($cycles -gt 1) {
                Write-Host "`nCycle $($cycle + 1)/$cycles" -ForegroundColor Cyan
            }
            
            $sitesToVisit = $websites.Clone()
            if ($randomize) {
                $sitesToVisit = $sitesToVisit | Get-Random -Count $sitesToVisit.Count
            }
            
            for ($i = 0; $i -lt $sitesToVisit.Count; $i++) {
                $url = $sitesToVisit[$i]
                [void]$this.VisitWebsite($url)
                
                # Random delay between requests
                $isLastInCycle = ($i -eq ($sitesToVisit.Count - 1))
                $isLastCycle = ($cycle -eq ($cycles - 1))
                
                if (-not ($isLastInCycle -and $isLastCycle)) {
                    $delay = Get-Random -Minimum $this.MinDelay -Maximum $this.MaxDelay
                    if ($this.VerboseMode) {
                        Write-Host "  Waiting $([math]::Round($delay, 1))s..." -ForegroundColor Gray
                    }
                    Start-Sleep -Seconds $delay
                }
            }
        }
        
        # Write logs to file
        $this.WriteLogs()
        
        Write-Host ("-" * 60)
        Write-Host "Traffic generation complete!" -ForegroundColor Cyan
        Write-Host "`u{2713} Successful: $($this.Successful)" -ForegroundColor Green
        Write-Host "`u{2717} Failed: $($this.Failed)" -ForegroundColor Red
        
        $successRate = if ($totalVisits -gt 0) { ($this.Successful / $totalVisits) * 100 } else { 0 }
        Write-Host "Success rate: $([math]::Round($successRate, 1))%"
    }
}

# Main execution
function Main {
    # Validate delay range
    if ($DelayMin -lt 0 -or $DelayMax -lt $DelayMin) {
        Write-Error "Error: Invalid delay range"
        exit 1
    }
    
    # Validate timeout
    if ($Timeout -le 0) {
        Write-Error "Error: Timeout must be greater than 0"
        exit 1
    }
    
    # Validate retry parameters
    if ($MaxRetries -lt 0) {
        Write-Error "Error: Max retries must be 0 or greater"
        exit 1
    }
    
    if ($RetryDelay -le 0) {
        Write-Error "Error: Retry delay must be greater than 0"
        exit 1
    }
    
    # Create traffic generator
    $generator = [TrafficGenerator]::new($VerboseOutput, $DelayMin, $DelayMax, $Timeout, $MaxRetries, $RetryDelay, $LogFile)
    
    # Load websites
    $websites = $generator.LoadWebsites($WebsitesFile)
    
    if ($websites.Count -eq 0) {
        Write-Error "Error: No valid websites found in file"
        exit 1
    }
    
    # Generate traffic
    try {
        $generator.GenerateTraffic($websites, $Cycles, $Randomize)
    }
    catch {
        Write-Host "`n`nTraffic generation interrupted by user" -ForegroundColor Yellow
        exit 0
    }
}

# Run main function
Main
