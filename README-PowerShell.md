# Traffic Generator - PowerShell Edition

PowerShell implementation of the traffic generator for Windows users. Generates web traffic by visiting websites from a list.

## Features

- 📋 Load websites from a text file
- 🔄 Support for multiple cycles through the website list
- 🎲 Optional randomization of visit order
- ⏱️ Configurable delays between requests
- 🔁 Automatic retry logic with exponential backoff
- ✅ Configurable HTTP status code acceptance (e.g., accept 200, 301, 302)
- 🔗 Redirect tracking - logs final destination URLs
- 📊 Detailed statistics with 4xx/5xx error breakdown
- 📝 Structured logging to CSV or JSON formats
- 🔍 Verbose mode for debugging

## Prerequisites

- **PowerShell 5.1+** (included in Windows 10/11)
- **PowerShell 7+** recommended for cross-platform use

## Quick Start

### ⚠️ IMPORTANT: If Downloaded from Internet

If you downloaded this script, Windows marks it as potentially unsafe. You'll see a security warning when running it.

**Fix this FIRST (required for downloaded scripts):**

```powershell
# Navigate to the script directory
cd C:\Users\YourUsername\Downloads\traffic-generator-master

# Unblock the script (removes internet zone marker)
Unblock-File -Path .\traffic.ps1

# Verify it's unblocked
Get-Item .\traffic.ps1 | Unblock-File
```

**Alternative: Right-click method**
1. Right-click `traffic.ps1` → **Properties**
2. At the bottom, check **"Unblock"**
3. Click **OK**

### 1. Enable Script Execution

PowerShell has execution policies that restrict running scripts for security. You need to allow script execution.

#### Option A: RemoteSigned (Recommended)
Allows local scripts to run, requires downloaded scripts to be unblocked:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

#### Option B: Unrestricted (Less Secure but Easier)
Open PowerShell as Administrator and run:
```powershell
Set-ExecutionPolicy -ExecutionPolicy Unrestricted -Scope CurrentUser
```

#### Option C: Bypass for Single Session (No Permanent Changes)
Run scripts without changing system policy (temporary):
```powershell
powershell -ExecutionPolicy Bypass -File .\traffic.ps1 -WebsitesFile websites.txt
```

#### Check Current Policy
```powershell
Get-ExecutionPolicy -List
```

### 2. Run the Script

```powershell
.\traffic.ps1 -WebsitesFile websites.txt
```

## Usage Examples

### Basic Usage
```powershell
# Visit all websites once
.\traffic.ps1 -WebsitesFile websites.txt

# Verbose mode - see each visit
.\traffic.ps1 -WebsitesFile websites.txt -VerboseOutput
```

### Advanced Usage

**Multiple cycles:**
```powershell
.\traffic.ps1 -WebsitesFile websites.txt -Cycles 5
```

**Randomize order:**
```powershell
.\traffic.ps1 -WebsitesFile websites.txt -Randomize -Cycles 3
```

**Custom delays:**
```powershell
.\traffic.ps1 -WebsitesFile websites.txt -DelayMin 2.0 -DelayMax 5.0
```

**Custom timeout:**
```powershell
.\traffic.ps1 -WebsitesFile websites.txt -Timeout 15
```

**Retry failed requests:**
```powershell
.\traffic.ps1 -WebsitesFile websites.txt -MaxRetries 3 -RetryDelay 2.0
```

**Log to file:**
```powershell
# CSV format (default if no extension)
.\traffic.ps1 -WebsitesFile websites.txt -LogFile "traffic-log.csv"

# JSON format
.\traffic.ps1 -WebsitesFile websites.txt -LogFile "traffic-log.json"
```

**Accept specific status codes:**
```powershell
# Accept 200, 301, and 302 as successful responses
.\traffic.ps1 -WebsitesFile websites.txt -AcceptCodes "200,301,302"

# Accept any 2xx or 3xx status code
.\traffic.ps1 -WebsitesFile websites.txt -AcceptCodes "200,201,202,204,301,302,303,307,308"

# Useful for sites that always redirect
.\traffic.ps1 -WebsitesFile websites.txt -VerboseOutput -AcceptCodes "200,301,302,307" -LogFile "redirects.csv"
```

**Combined options:**
```powershell
.\traffic.ps1 -WebsitesFile websites.txt -VerboseOutput -Cycles 10 -Randomize -DelayMin 1.5 -DelayMax 4.0 -Timeout 15 -MaxRetries 3 -AcceptCodes "200,301,302" -LogFile "logs\traffic.csv"
```

## Parameters

| Parameter | Type | Required | Default | Description |
|-----------|------|----------|---------|-------------|
| `-WebsitesFile` | String | Yes | - | Path to text file with websites |
| `-VerboseOutput` | Switch | No | False | Show detailed output for each visit |
| `-Cycles` | Int | No | 1 | Number of times to cycle through list |
| `-Randomize` | Switch | No | False | Randomize website order each cycle |
| `-DelayMin` | Double | No | 1.0 | Minimum delay between requests (seconds) |
| `-DelayMax` | Double | No | 3.0 | Maximum delay between requests (seconds) |
| `-Timeout` | Int | No | 10 | Request timeout in seconds |
| `-MaxRetries` | Int | No | 2 | Maximum number of retries for failed requests |
| `-RetryDelay` | Double | No | 1.0 | Initial delay between retries (seconds), doubles each retry |
| `-LogFile` | String | No | null | Log file path for structured logging (CSV or JSON) |
| `-AcceptCodes` | String | No | "200" | Comma-separated list of acceptable HTTP status codes (e.g., "200,301,302") |

## Log File Format

When using `-LogFile`, the script generates structured logs suitable for analysis and trending. Log format is determined by file extension (.csv or .json).

**Log Fields:**
- `timestamp` - ISO 8601 format timestamp
- `url` - Original URL requested
- `final_url` - Final URL after redirects (same as url if no redirect)
- `status_code` - HTTP status code (or "N/A" for connection failures)
- `response_time_ms` - Response time in milliseconds
- `bytes_received` - Size of response body
- `success` - Boolean success indicator
- `error` - Error message (empty if successful)
- `retries` - Number of retry attempts made

**CSV Example:**
```csv
timestamp,url,final_url,status_code,response_time_ms,bytes_received,success,error,retries
2025-12-04T10:00:33,https://bbc.com,https://www.bbc.com/,200,467.99,507978,True,,0
```

**JSON Example:**
```json
[
  {
    "timestamp": "2025-12-04T10:00:33",
    "url": "https://bbc.com",
    "final_url": "https://www.bbc.com/",
    "status_code": 200,
    "response_time_ms": 467.99,
    "bytes_received": 507978,
    "success": true,
    "error": "",
    "retries": 0
  }
]
```

## PowerShell-Specific Features

### Get Help
```powershell
Get-Help .\traffic.ps1 -Detailed
Get-Help .\traffic.ps1 -Examples
```

### Tab Completion
PowerShell supports tab completion for parameters:
```powershell
.\traffic.ps1 -Web<TAB>  # Completes to -WebsitesFile
```

### Pipeline Support
```powershell
# Create custom website list on the fly
@("google.com", "github.com", "stackoverflow.com") | Out-File temp-sites.txt
.\traffic.ps1 -WebsitesFile temp-sites.txt
```

## Troubleshooting

### ⚠️ "Security warning - Do you want to run this script? [D] Do not run [R] Run once"
**Problem:** Script downloaded from internet is marked as unsafe by Windows.

**This is THE most common issue!**

**Solution:** Unblock the script file:
```powershell
# Method 1: Command line (fastest)
Unblock-File -Path .\traffic.ps1

# Method 2: Unblock all files in directory
Get-ChildItem -Path . -Recurse | Unblock-File

# Method 3: Properties dialog
# Right-click traffic.ps1 → Properties → Check "Unblock" → OK
```

**Why this happens:** Windows tags files downloaded from the internet with a "Zone.Identifier" alternate data stream. The `Unblock-File` command removes this tag.

**Verify it's unblocked:**
```powershell
Get-Item .\traffic.ps1 | Select-Object -ExpandProperty FullName | Get-Content -Stream Zone.Identifier -ErrorAction SilentlyContinue
# Should return nothing if unblocked successfully
```

### "Cannot be loaded because running scripts is disabled"
**Problem:** Execution policy is blocking scripts.

**Solution:** Run one of the execution policy commands from Step 1 above.

### "Is not digitally signed"
**Problem:** Script doesn't have a digital signature and policy requires it.

**Solution:** 
- Use `Set-ExecutionPolicy RemoteSigned` instead of `AllSigned`, OR
- Use `Unblock-File` command to remove the internet marker

### "Access to the path is denied"
**Problem:** Insufficient permissions.

**Solution:** Run PowerShell as Administrator or ensure you have write permissions to the directory.

### TLS/SSL Errors
**Problem:** Older systems may have TLS issues.

**Solution:** Add to top of script or run before script:
```powershell
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
```

## Website List Format

Same format as Python version:
```
# Comments start with #
google.com
github.com
https://example.com

# URLs without protocol get https:// added automatically
stackoverflow.com
```

## Example Output

```
Starting traffic generation...
Websites: 9
Cycles: 1
Total visits: 9
------------------------------------------------------------
Visiting: https://google.com... ✓ Success (15234 bytes)
  Waiting 2.3s...
Visiting: https://github.com... ✓ Success (89456 bytes)
  Waiting 1.7s...
------------------------------------------------------------
Traffic generation complete!
✓ Successful: 8
✗ Failed: 1
Success rate: 88.9%
```

## Scheduling with Task Scheduler (Windows 11)

Automate traffic generation to run on a schedule using Windows Task Scheduler.

### Quick Setup

**1. Open Task Scheduler**
- Press `Win + R`, type `taskschd.msc`, press Enter
- Or search for "Task Scheduler" in Start menu

**2. Create Basic Task**
- Click **"Create Basic Task..."** in right panel
- Name: `Traffic Generator`
- Description: `Generate web traffic hourly`
- Click **Next**

**3. Set Trigger (Schedule)**

Choose when to run:
- **Daily** - Run every day at specific time
- **Weekly** - Specific days of the week
- **When I log on** - Run at login
- **When the computer starts** - Run at boot

Example: Run every 2 hours
- Select **Daily**
- Start date/time: Today, 8:00 AM
- Recur every: 1 days
- Click **Next**

**4. Set Action**
- Select **"Start a program"**
- Click **Next**

**5. Configure Program**

**Program/script:**
```
powershell.exe
```

**Add arguments:**
```
-ExecutionPolicy Bypass -NoProfile -WindowStyle Hidden -File "C:\Path\To\traffic.ps1" -WebsitesFile "C:\Path\To\websites.txt"
```

**Start in (optional):**
```
C:\Path\To\
```

Replace `C:\Path\To\` with your actual path, e.g., `C:\Users\jjesse\Downloads\traffic-generator`

Click **Next**, then **Finish**

### Advanced Scheduling Options

After creating the task, double-click it to edit:

**General Tab:**
- ✅ Check **"Run whether user is logged on or not"** (runs in background)
- ✅ Check **"Run with highest privileges"** (if needed)
- Configure for: **Windows 10/11**

**Triggers Tab:**
Edit trigger and set **"Repeat task every:"**
- Every 1 hour for 12 hours
- Every 2 hours indefinitely
- Every 30 minutes

**Actions Tab:**
Edit and add verbose output or multiple cycles:
```
-ExecutionPolicy Bypass -NoProfile -File "C:\Path\To\traffic.ps1" -WebsitesFile "C:\Path\To\websites.txt" -Cycles 3 -Randomize
```

**Conditions Tab:**
- Uncheck **"Start the task only if the computer is on AC power"** (for laptops)
- Check **"Wake the computer to run this task"** (optional)

**Settings Tab:**
- ✅ Check **"Allow task to be run on demand"**
- ✅ Check **"Run task as soon as possible after a scheduled start is missed"**
- If task fails, restart every: **1 minute**, Attempt to restart up to: **3 times**

### Alternative: PowerShell Scheduled Job

Create scheduled job directly in PowerShell:

```powershell
# Create a daily job at 9 AM
$trigger = New-JobTrigger -Daily -At "9:00AM"
$options = New-ScheduledJobOption -RunElevated -StartIfOnBattery -ContinueIfGoingOnBattery

Register-ScheduledJob -Name "TrafficGenerator" `
    -FilePath "C:\Path\To\traffic.ps1" `
    -ArgumentList @("-WebsitesFile", "C:\Path\To\websites.txt", "-Cycles", "5") `
    -Trigger $trigger `
    -ScheduledJobOption $options
```

**View scheduled jobs:**
```powershell
Get-ScheduledJob
Get-Job  # See results after it runs
```

**Remove scheduled job:**
```powershell
Unregister-ScheduledJob -Name "TrafficGenerator"
```

### Example Schedules

**Generate traffic every 2 hours during work day:**
- Trigger: Daily at 8:00 AM
- Repeat every: 2 hours for 10 hours (8 AM - 6 PM)

**Generate traffic every hour, randomized:**
- Arguments: `-ExecutionPolicy Bypass -File "C:\...\traffic.ps1" -WebsitesFile "C:\...\websites.txt" -Cycles 3 -Randomize`
- Trigger: Daily at midnight
- Repeat every: 1 hour for 24 hours

**Multiple times per day with different websites:**

Create multiple tasks:
- Task 1: Morning traffic (8 AM) - `websites-morning.txt`
- Task 2: Afternoon traffic (2 PM) - `websites-afternoon.txt`
- Task 3: Evening traffic (8 PM) - `websites-evening.txt`

### Logging Output

To capture output to a log file, modify the arguments:

```powershell
-ExecutionPolicy Bypass -Command "& 'C:\Path\To\traffic.ps1' -WebsitesFile 'C:\Path\To\websites.txt' -VerboseOutput | Tee-Object -FilePath 'C:\Path\To\logs\traffic-$(Get-Date -Format yyyy-MM-dd-HHmm).log'"
```

### Testing Your Scheduled Task

**Run immediately (don't wait for schedule):**
1. Open Task Scheduler
2. Find your task
3. Right-click → **Run**
4. Check **History** tab for results

**Check if task ran successfully:**
- Task Scheduler → Select task → **History** tab
- Look for Event ID 200 (Success) or 103 (Failed)

### Troubleshooting Scheduled Tasks

**Task shows "Success" but nothing happens:**
- Check file paths are absolute (not relative)
- Verify execution policy allows scripts
- Test the command in PowerShell manually first

**"The system cannot find the file specified":**
- Use full paths for both script and websites file
- Ensure no spaces in path without quotes

**Task won't run when logged off:**
- Edit task → General tab → "Run whether user is logged on or not"
- Enter your password when prompted

**Script runs but fails silently:**
- Remove `-WindowStyle Hidden` to see errors
- Add logging to capture output (see Logging section above)

## Cross-Platform Notes

This script works on:
- ✅ Windows (PowerShell 5.1+)
- ✅ Linux (PowerShell 7+)
- ✅ macOS (PowerShell 7+)

Install PowerShell 7 from: https://github.com/PowerShell/PowerShell

## Security Best Practices

1. **Review scripts before running** - Always inspect scripts from unknown sources
2. **Use RemoteSigned policy** - Good balance of security and usability
3. **Limit scope** - Use `-Scope CurrentUser` instead of system-wide changes
4. **Unblock downloaded files** - Required for scripts from internet
5. **Consider signing** - For production environments, digitally sign your scripts

## Differences from Python Version

- Uses `Invoke-WebRequest` instead of `requests` library
- PowerShell-style parameter naming with dashes
- `-VerboseOutput` switch instead of `-v` flag
- Native Windows integration, no external dependencies
- Built-in help system (`Get-Help`)

## Additional Resources

- [About Execution Policies](https://docs.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_execution_policies)
- [Invoke-WebRequest Documentation](https://docs.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/invoke-webrequest)
- [PowerShell 7 Installation](https://github.com/PowerShell/PowerShell)
