# Copilot Instructions - Traffic Generator

## Project Overview
Dual-implementation web traffic generator (Python + PowerShell) that visits websites from a text file. Designed for testing web analytics, simulating user activity, and site monitoring.

## Architecture & Design Philosophy
- **Dual implementations**: Functionally identical Python (`traffic.py`) and PowerShell (`traffic.ps1`) versions
- **Single-file design**: Each implementation is self-contained with class + CLI in one file
- **Synchronous model**: Sequential HTTP requests with configurable delays (not async/parallel)
- **Session reuse**: Both use persistent sessions (`requests.Session()` / `Invoke-WebRequest` session)
- **User-Agent spoofing**: Mimics Chrome browser to avoid basic bot detection

## Key Components (Python)
- `TrafficGenerator` class: Core logic for loading URLs, visiting sites, tracking statistics (8 parameters including accept_codes)
- `load_websites()`: Parses text file, auto-prefixes URLs with https:// if missing, filters comments
- `visit_website()`: Makes GET request with configurable timeout, handles redirects, returns dict with detailed status
- `generate_traffic()`: Main loop supporting multiple cycles, randomization, delays, tracks error types (4xx/5xx/network)
- CLI uses `argparse` with sensible defaults (1 cycle, 1-3s delays, no randomization, accept 200 only)

## Key Components (PowerShell)
- `[TrafficGenerator]` class: PowerShell class matching Python functionality (includes AcceptCodes array, error counters)
- Methods mirror Python version: `LoadWebsites()`, `VisitWebsite()` (returns hashtable), `GenerateTraffic()`
- Uses `Invoke-WebRequest` instead of requests library (no external dependencies)
- CLI uses PowerShell parameters: `-WebsitesFile`, `-VerboseOutput`, `-Cycles`, `-Randomize`, `-DelayMin`, `-DelayMax`, `-AcceptCodes`

## Running the Tool

### Python version
```bash
./traffic.py websites.txt                        # Basic: visit all sites once
python3 traffic.py websites.txt -v               # Verbose mode (show each visit)
./traffic.py websites.txt -c 5 -r                # 5 cycles, randomized order
./traffic.py websites.txt --delay-min 3 --delay-max 7  # Custom delays
./traffic.py websites.txt --timeout 15           # Custom timeout (default: 10s)
./traffic.py websites.txt --accept-codes "200,301,302"  # Accept redirects as success
./traffic.py websites.txt --max-retries 3 --retry-delay 2.0  # Retry failed requests
./traffic.py websites.txt --log-file traffic.csv # Log to CSV or JSON
```

### PowerShell version
```powershell
.\traffic.ps1 -WebsitesFile websites.txt         # Basic usage
.\traffic.ps1 -WebsitesFile websites.txt -VerboseOutput -Cycles 5 -Randomize
.\traffic.ps1 -WebsitesFile websites.txt -DelayMin 3.0 -DelayMax 7.0
.\traffic.ps1 -WebsitesFile websites.txt -Timeout 15  # Custom timeout (default: 10s)
.\traffic.ps1 -WebsitesFile websites.txt -AcceptCodes "200,301,302"  # Accept redirects
.\traffic.ps1 -WebsitesFile websites.txt -MaxRetries 3 -RetryDelay 2.0  # Retry logic
.\traffic.ps1 -WebsitesFile websites.txt -LogFile "traffic.csv"  # Structured logging
```

### Setup
```bash
# Python
pip install -r requirements.txt        # Only dependency: requests>=2.31.0
chmod +x traffic.py                    # Make executable (Linux/Mac)

# PowerShell
Unblock-File -Path .\traffic.ps1       # Required if downloaded from internet
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser  # Enable script execution
```

## Website List Format
- One URL per line in plain text file (both versions use identical format)
- Lines starting with `#` are comments (ignored)
- URLs auto-normalized: `example.com` → `https://example.com`
- See `websites.txt` for example with categorized sites (news, tech, search engines)

## Code Patterns & Conventions
- **Error handling**: Graceful failures with try/except, prints error but continues to next site (never abort on single failure)
- **Statistics tracking**: Instance variables track successful/failed visits, calculate success rate at end
- **Progress reporting**: Verbose mode shows each visit, always shows summary statistics
- **Keyboard interrupt**: Catches Ctrl+C for clean exit mid-execution (both implementations)
- **Delay timing**: Random delay between requests (`random.uniform()` in Python, `Get-Random` in PowerShell), no delay after final visit
- **URL normalization**: Both implementations prepend `https://` if protocol missing

## Cross-Platform Considerations
- **Python**: Works on Linux/macOS/Windows identically, executable flag only on Unix
- **PowerShell**: Windows 5.1+ built-in, requires PowerShell 7 for Linux/macOS
- **Path handling**: Python uses `Path` from `pathlib`, PowerShell uses native path methods
- **Scheduling**: Python uses cron/systemd (Unix) or Task Scheduler (Windows), PowerShell uses Task Scheduler or `Register-ScheduledJob`

## Important Limitations
- No authentication or cookie handling (stateless visits, session not persisted between runs)
- No JavaScript execution: Only fetches HTML (doesn't render or interact with page)
- Rate limiting relies on delays only - no respect for robots.txt or API rate limits
- Some sites may still block: Cloudflare, WAFs can detect automated traffic despite User-Agent

## Scheduling & Automation Patterns
- **Cron (Linux/macOS)**: Use absolute paths for Python executable and script: `/usr/bin/python3 /path/to/traffic.py /path/to/websites.txt`
- **systemd timer**: Prefer over cron for modern Linux - see README-Python.md for service/timer file templates
- **Windows Task Scheduler**: PowerShell needs `-ExecutionPolicy Bypass` argument, use `-WindowStyle Hidden` for background
- **Docker**: See README-Python.md for Dockerfile example (container isolation)

## Testing & Debugging Workflows
```bash
# Verbose mode to see each request (both versions)
./traffic.py websites.txt -v
.\traffic.ps1 -WebsitesFile websites.txt -VerboseOutput

# Test with single cycle first, then increase
./traffic.py websites.txt -c 1 -v  # Debug one pass
./traffic.py websites.txt -c 10 -r # Production run

# Test scheduling command manually before automating
/usr/bin/python3 /full/path/to/traffic.py /full/path/to/websites.txt -v >> /tmp/test.log 2>&1
```

## Extension Points
When adding features, maintain dual implementation parity:
- **Multi-threading**: Use `concurrent.futures.ThreadPoolExecutor` (Python) or PowerShell Jobs/Runspaces (PowerShell)
- **Cookie persistence**: `session.cookies.save()/load()` (Python) or export/import session cookies (PowerShell)
- **Custom headers per site**: Extend website file parser to support JSON/CSV format with per-URL headers
- **Selenium integration**: For JS-heavy sites, requires browser driver (breaks single-file design)
- **Proxy support**: Add to session initialization, needs CLI argument
- **Response validation**: Can now accept custom status codes via --accept-codes/AcceptCodes, could add content checks

## Documentation Structure
- `README.md`: High-level overview, choose Python vs PowerShell
- `README-Python.md`: Python installation, usage, scheduling (cron/systemd/Docker), troubleshooting
- `README-PowerShell.md`: PowerShell setup, execution policy, Task Scheduler, Windows-specific issues
- `websites.txt`: Example website list with comments showing format
- `.github/copilot-instructions.md`: This file - AI agent guidance

## Common Issues & Solutions
- **"ModuleNotFoundError: requests"**: Run `pip install -r requirements.txt`, ensure using correct Python executable
- **"Execution policy" (PowerShell)**: Run `Set-ExecutionPolicy RemoteSigned -Scope CurrentUser`, or use `-ExecutionPolicy Bypass` flag
- **"Security warning" (PowerShell)**: Downloaded files need `Unblock-File -Path .\traffic.ps1` to remove Zone.Identifier
- **Cron not working**: Use absolute paths, redirect output to log file (`>> /path/to/log 2>&1`), check cron service running
- **Different behavior cron vs manual**: Cron has limited environment, set PATH/PYTHONPATH in crontab header

---
*Updated: December 3, 2025*
