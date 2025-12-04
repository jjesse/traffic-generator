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

.EXAMPLE
    .\traffic.ps1 -WebsitesFile websites.txt

.EXAMPLE
    .\traffic.ps1 -WebsitesFile websites.txt -Verbose -Cycles 5 -Randomize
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
    [int]$Timeout = 10
)

# Class to manage traffic generation
class TrafficGenerator {
    [bool]$VerboseMode
    [double]$MinDelay
    [double]$MaxDelay
    [int]$Timeout
    [int]$Successful
    [int]$Failed
    
    TrafficGenerator([bool]$verbose, [double]$minDelay, [double]$maxDelay, [int]$timeout) {
        $this.VerboseMode = $verbose
        $this.MinDelay = $minDelay
        $this.MaxDelay = $maxDelay
        $this.Timeout = $timeout
        $this.Successful = 0
        $this.Failed = 0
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
        try {
            if ($this.VerboseMode) {
                Write-Host "Visiting: $url..." -NoNewline
            }
            
            # Make web request
            $response = Invoke-WebRequest -Uri $url -TimeoutSec $this.Timeout -UseBasicParsing -MaximumRedirection 5 -ErrorAction Stop
            
            if ($response.StatusCode -eq 200) {
                if ($this.VerboseMode) {
                    $size = $response.Content.Length
                    Write-Host " `u{2713} Success ($size bytes)" -ForegroundColor Green
                }
                $this.Successful++
                return $true
            }
            else {
                if ($this.VerboseMode) {
                    Write-Host " `u{26A0} Status $($response.StatusCode)" -ForegroundColor Yellow
                }
                $this.Failed++
                return $false
            }
        }
        catch {
            if ($this.VerboseMode) {
                Write-Host " `u{2717} Failed: $($_.Exception.Message)" -ForegroundColor Red
            }
            $this.Failed++
            return $false
        }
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
    
    # Create traffic generator
    $generator = [TrafficGenerator]::new($VerboseOutput, $DelayMin, $DelayMax, $Timeout)
    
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
