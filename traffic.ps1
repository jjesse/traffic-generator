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

.PARAMETER AcceptCodes
    Comma-separated list of acceptable HTTP status codes (default: 200). Example: 200,301,302

.EXAMPLE
    .\traffic.ps1 -WebsitesFile websites.txt

.EXAMPLE
    .\traffic.ps1 -WebsitesFile websites.txt -VerboseOutput -Cycles 5 -Randomize

.EXAMPLE
    .\traffic.ps1 -WebsitesFile websites.txt -MaxRetries 3 -RetryDelay 2.0

.EXAMPLE
    .\traffic.ps1 -WebsitesFile websites.txt -LogFile "traffic-log.csv"

.EXAMPLE
    .\traffic.ps1 -WebsitesFile websites.txt -AcceptCodes "200,301,302"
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
    [string]$LogFile = $null,
    
    [Parameter(Mandatory=$false)]
    [string]$AcceptCodes = "200"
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
    [int[]]$AcceptCodes
    [System.Collections.ArrayList]$LogEntries
    [int]$Successful
    [int]$Failed
    [int]$ClientErrors
    [int]$ServerErrors
    [int]$NetworkErrors
    
    TrafficGenerator([bool]$verbose, [double]$minDelay, [double]$maxDelay, [int]$timeout, [int]$maxRetries, [double]$retryDelay, [string]$logFile, [int[]]$acceptCodes) {
        $this.VerboseMode = $verbose
        $this.MinDelay = $minDelay
        $this.MaxDelay = $maxDelay
        $this.Timeout = $timeout
        $this.MaxRetries = $maxRetries
        $this.RetryDelay = $retryDelay
        $this.LogFile = $logFile
        $this.AcceptCodes = $acceptCodes
        $this.LogEntries = [System.Collections.ArrayList]::new()
        $this.Successful = 0
        $this.Failed = 0
        $this.ClientErrors = 0
        $this.ServerErrors = 0
        $this.NetworkErrors = 0
        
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
    
    [hashtable[]] LoadWebsites([string]$filepath) {
        <#
        .SYNOPSIS
        Load websites from file with optional [insecure] flag for SSL verification control
        
        .DESCRIPTION
        Returns array of hashtables with URL and VerifySSL properties
        URLs can be marked with [insecure] flag to skip SSL verification:
        example.com [insecure]
        #>
        if (-not (Test-Path $filepath)) {
            Write-Error "Error: File '$filepath' not found"
            exit 1
        }
        
        try {
            $websites = Get-Content $filepath | Where-Object {
                $_.Trim() -ne "" -and -not $_.StartsWith("#")
            }
            
            # Normalize URLs and check for [insecure] flag
            $normalized = @()
            foreach ($line in $websites) {
                $verifySSL = $true
                $url = $line.Trim()
                
                # Check for [insecure] flag (case-insensitive)
                if ($url -match '\[insecure\]') {
                    $url = $url -replace '\[insecure\]', '' -replace '\s+', ' '
                    $url = $url.Trim()
                    $verifySSL = $false
                }
                
                # Normalize URL - add https:// if missing
                if (-not ($url.StartsWith("http://") -or $url.StartsWith("https://"))) {
                    $url = "https://$url"
                }
                
                $normalized += @{
                    URL = $url
                    VerifySSL = $verifySSL
                }
            }
            
            return $normalized
        }
        catch {
            Write-Error "Error reading file: $_"
            exit 1
        }
    }
    
    [hashtable] VisitWebsite([string]$url, [bool]$verifySSL = $true) {
        <#
        .SYNOPSIS
        Visit a website with optional SSL verification control
        
        .PARAMETER url
        Website URL to visit
        
        .PARAMETER verifySSL
        Whether to verify SSL certificates (False for self-signed certs)
        #>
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
                
                # Make web request with optional SSL verification skip
                $requestParams = @{
                    Uri = $url
                    TimeoutSec = $this.Timeout
                    UseBasicParsing = $true
                    MaximumRedirection = 5
                    ErrorAction = 'Stop'
                }
                
                # Add SkipCertificateCheck for PowerShell 6+ when SSL verification is disabled
                if (-not $verifySSL) {
                    # Check PowerShell version - use Get-Variable to access PSVersionTable in class context
                    $psVersion = (Get-Variable -Name PSVersionTable -ValueOnly).PSVersion.Major
                    if ($psVersion -ge 6) {
                        $requestParams['SkipCertificateCheck'] = $true
                    }
                    else {
                        # For PowerShell 5.1, disable certificate validation globally (less secure)
                        [System.Net.ServicePointManager]::ServerCertificateValidationCallback = {$true}
                    }
                }
                
                $response = Invoke-WebRequest @requestParams
                $responseTime = ((Get-Date) - $startTime).TotalMilliseconds
                $bytesReceived = $response.Content.Length
                
                # Get final URL after redirects
                $finalUrl = if ($response.BaseResponse.ResponseUri.AbsoluteUri -ne $url) { $response.BaseResponse.ResponseUri.AbsoluteUri } else { $null }
                
                # Check if status code is acceptable
                $isSuccess = $this.AcceptCodes -contains $response.StatusCode
                
                # Log the visit
                $this.LogVisit($url, $response.StatusCode, $responseTime, $bytesReceived, $isSuccess, $null, $attempt, $finalUrl)
                
                if ($isSuccess) {
                    if ($this.VerboseMode) {
                        $redirectInfo = if ($finalUrl) { " -> $finalUrl" } else { "" }
                        Write-Host " `u{2713} Success ($bytesReceived bytes)$redirectInfo" -ForegroundColor Green
                    }
                    $this.Successful++
                    return @{ success = $true; status_code = $response.StatusCode }
                }
                else {
                    if ($this.VerboseMode) {
                        Write-Host " `u{26A0} Status $($response.StatusCode) (not in accepted codes: $($this.AcceptCodes -join ','))" -ForegroundColor Yellow
                    }
                    # Non-accepted status codes are permanent failures, don't retry
                    $this.Failed++
                    $errorType = if ($response.StatusCode -ge 400 -and $response.StatusCode -lt 500) { 'client_error' } elseif ($response.StatusCode -ge 500 -and $response.StatusCode -lt 600) { 'server_error' } else { 'other' }
                    return @{ success = $false; status_code = $response.StatusCode; error_type = $errorType }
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
                    $this.LogVisit($url, $null, $responseTime, 0, $false, $errorMessage, $attempt, $null)
                    
                    if ($this.VerboseMode) {
                        if ($isTransient) {
                            Write-Host " `u{2717} Failed after $($attempt + 1) attempts: $errorMessage" -ForegroundColor Red
                        }
                        else {
                            Write-Host " `u{2717} Failed (permanent): $errorMessage" -ForegroundColor Red
                        }
                    }
                    $this.Failed++
                    return @{ success = $false; error_type = 'network_error'; error_message = $errorMessage }
                }
            }
        }
        
        $this.Failed++
        return @{ success = $false; error_type = 'network_error' }
    }
    
    [void] LogVisit([string]$url, $statusCode, [double]$responseTimeMs, [int]$bytesReceived, [bool]$success, [string]$errorMsg, [int]$retries, [string]$finalUrl) {
        if (-not $this.LogFile) {
            return
        }
        
        $logEntry = [PSCustomObject]@{
            timestamp = (Get-Date).ToString("yyyy-MM-ddTHH:mm:ss.fffK")
            url = $url
            final_url = if ($finalUrl) { $finalUrl } else { $url }
            status_code = if ($statusCode) { $statusCode } else { "N/A" }
            response_time_ms = [math]::Round($responseTimeMs, 2)
            bytes_received = $bytesReceived
            success = $success
            error_message = if ($errorMsg) { $errorMsg } else { "" }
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
    
    [void] GenerateTraffic([hashtable[]]$websites, [int]$cycles, [bool]$randomize) {
        $totalVisits = $websites.Count * $cycles
        
        Write-Host "Starting traffic generation..." -ForegroundColor Cyan
        Write-Host "Websites: $($websites.Count)"
        Write-Host "Cycles: $cycles"
        Write-Host "Total visits: $totalVisits"
        Write-Host "Accepted status codes: $($this.AcceptCodes -join ',')"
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
                $urlData = $sitesToVisit[$i]
                $url = $urlData.URL
                $verifySSL = $urlData.VerifySSL
                $result = $this.VisitWebsite($url, $verifySSL)
                
                # Track error types for statistics
                if (-not $result.success) {
                    $errorType = $result.error_type
                    if ($errorType -eq 'client_error') {
                        $this.ClientErrors++
                    }
                    elseif ($errorType -eq 'server_error') {
                        $this.ServerErrors++
                    }
                    elseif ($errorType -eq 'network_error') {
                        $this.NetworkErrors++
                    }
                }
                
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
        if ($this.Failed -gt 0) {
            Write-Host "  - Client errors (4xx): $($this.ClientErrors)"
            Write-Host "  - Server errors (5xx): $($this.ServerErrors)"
            Write-Host "  - Network errors: $($this.NetworkErrors)"
        }
        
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
    
    # Parse accept codes
    try {
        $acceptCodesArray = $AcceptCodes.Split(',') | ForEach-Object { [int]$_.Trim() }
        foreach ($code in $acceptCodesArray) {
            if ($code -lt 100 -or $code -ge 600) {
                Write-Error "Error: Invalid HTTP status code: $code"
                exit 1
            }
        }
    }
    catch {
        Write-Error "Error: Invalid accept-codes format. Use comma-separated integers (e.g., 200,301,302)"
        exit 1
    }
    
    # Create traffic generator
    $generator = [TrafficGenerator]::new($VerboseOutput, $DelayMin, $DelayMax, $Timeout, $MaxRetries, $RetryDelay, $LogFile, $acceptCodesArray)
    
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
