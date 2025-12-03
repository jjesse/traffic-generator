# Traffic Generator - PowerShell Edition

PowerShell implementation of the traffic generator for Windows users. Generates web traffic by visiting websites from a list.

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

**Combined options:**
```powershell
.\traffic.ps1 -WebsitesFile websites.txt -VerboseOutput -Cycles 10 -Randomize -DelayMin 1.5 -DelayMax 4.0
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
