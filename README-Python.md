# Traffic Generator - Python Edition

Python implementation of the traffic generator. Cross-platform script that generates web traffic by visiting websites from a list.

**See also:** [README-PowerShell.md](README-PowerShell.md) for the PowerShell version with Windows-specific instructions.

## Features

- 📋 Load websites from a text file
- 🔄 Support for multiple cycles through the website list
- 🎲 Optional randomization of visit order
- ⏱️ Configurable delays between requests
- 📊 Detailed statistics and success/failure tracking
- 🔍 Verbose mode for debugging

## Installation

1. Clone or download this repository:
```bash
git clone <repository-url>
cd traffic_generator
```

2. Install dependencies:
```bash
pip install -r requirements.txt
```

3. Make the script executable (Linux/Mac):
```bash
chmod +x traffic.py
```

## Usage

### Basic Usage

Visit websites from a list (one cycle):
```bash
./traffic.py websites.txt
```

Or using Python directly:
```bash
python3 traffic.py websites.txt
```

### Advanced Options

**Verbose mode** - See detailed output for each visit:
```bash
./traffic.py websites.txt -v
```

**Multiple cycles** - Visit all sites multiple times:
```bash
./traffic.py websites.txt --cycles 5
```

**Randomize order** - Randomize website order each cycle:
```bash
./traffic.py websites.txt --randomize --cycles 3
```

**Custom delays** - Set min/max delay between requests:
```bash
./traffic.py websites.txt --delay-min 2.0 --delay-max 5.0
```

**Custom timeout** - Set request timeout (useful for slow or fast networks):
```bash
./traffic.py websites.txt --timeout 15
```

**Retry failed requests** - Automatically retry transient failures:
```bash
./traffic.py websites.txt --max-retries 3 --retry-delay 2.0
```

**Log to file** - Save structured logs for analysis (CSV or JSON):
```bash
# CSV format (default if no extension)
./traffic.py websites.txt --log-file traffic-log.csv

# JSON format
./traffic.py websites.txt --log-file traffic-log.json
```

**Combined options**:
```bash
./traffic.py websites.txt -v -c 10 -r --delay-min 1.5 --delay-max 4.0 --timeout 15 --max-retries 3 --log-file logs/traffic.csv
```

## Website List Format

Create a text file with one URL per line:

```
# Comments start with #
google.com
github.com
https://example.com

# URLs without http:// will automatically get https:// added
stackoverflow.com
```

## Command Line Options

```
usage: traffic.py [-h] [-v] [-c CYCLES] [-r] [--delay-min DELAY_MIN] 
                  [--delay-max DELAY_MAX] [--timeout TIMEOUT]
                  [--max-retries MAX_RETRIES] [--retry-delay RETRY_DELAY]
                  websites_file

positional arguments:
  websites_file         Text file containing list of websites (one per line)

optional arguments:
  -h, --help            show this help message and exit
  -v, --verbose         Show detailed output for each visit
  -c, --cycles CYCLES   Number of times to cycle through the website list (default: 1)
  -r, --randomize       Randomize the order of websites in each cycle
  --delay-min DELAY_MIN Minimum delay between requests in seconds (default: 1.0)
  --delay-max DELAY_MAX Maximum delay between requests in seconds (default: 3.0)
  --timeout TIMEOUT     Request timeout in seconds (default: 10)
  --max-retries MAX_RETRIES
                        Maximum number of retries for failed requests (default: 2)
  --retry-delay RETRY_DELAY
                        Initial delay between retries in seconds, doubles with each retry (default: 1.0)
  --log-file LOG_FILE   Log file path for structured logging (CSV or JSON format based on extension)
```

## Log File Format

When using `--log-file`, the script generates structured logs suitable for analysis and trending.

### CSV Format (`--log-file traffic.csv`)
```csv
timestamp,url,status_code,response_time_ms,bytes_received,success,error,retries
2025-12-04T09:36:19.849453,https://bbc.com,200,361.96,508146,True,,0
2025-12-04T09:36:21.746607,https://cnn.com,200,228.42,5354982,True,,0
2025-12-04T09:36:23.069266,https://reuters.com,401,300.39,771,True,,0
```

### JSON Format (`--log-file traffic.json`)
```json
[
  {
    "timestamp": "2025-12-04T09:37:02.331028",
    "url": "https://bbc.com",
    "status_code": 200,
    "response_time_ms": 121.29,
    "bytes_received": 508146,
    "success": true,
    "error": "",
    "retries": 0
  }
]
```

**Log Fields:**
- `timestamp` - ISO 8601 format timestamp
- `url` - Website visited
- `status_code` - HTTP status code (or "N/A" for connection failures)
- `response_time_ms` - Response time in milliseconds
- `bytes_received` - Size of response body
- `success` - Boolean success indicator
- `error` - Error message (empty if successful)
- `retries` - Number of retry attempts made

**Use cases:**
- Track performance over time
- Analyze success rates by site
- Debug scheduled runs
- Generate reports with spreadsheet tools or pandas

## Example Output

```
Starting traffic generation...
Websites: 9
Cycles: 1
Total visits: 9
------------------------------------------------------------
Visiting: https://bbc.com... ✓ Success (234567 bytes)
  Waiting 2.3s...
Visiting: https://cnn.com... ✓ Success (456789 bytes)
  Waiting 1.7s...
...
------------------------------------------------------------
Traffic generation complete!
✓ Successful: 8
✗ Failed: 1
Success rate: 88.9%
```

## Use Cases

- **Testing web analytics** - Generate traffic to verify tracking implementations
- **Load simulation** - Create realistic traffic patterns for testing
- **Site monitoring** - Regular health checks across multiple domains
- **Development testing** - Test proxy configurations, rate limiting, etc.

## Scheduling Automated Traffic Generation

### Linux/macOS - Cron Jobs

Schedule the script to run automatically using cron.

**Edit crontab:**
```bash
crontab -e
```

**Example schedules:**

```bash
# Run every hour at the top of the hour
0 * * * * /usr/bin/python3 /path/to/traffic.py /path/to/websites.txt

# Run every 2 hours with verbose output (log to file)
0 */2 * * * /usr/bin/python3 /path/to/traffic.py /path/to/websites.txt -v >> /path/to/logs/traffic.log 2>&1

# Run every day at 9 AM with randomization
0 9 * * * /usr/bin/python3 /path/to/traffic.py /path/to/websites.txt --cycles 5 --randomize

# Run every 30 minutes during work hours (8 AM - 6 PM), Monday-Friday
*/30 8-18 * * 1-5 /usr/bin/python3 /path/to/traffic.py /path/to/websites.txt

# Run every 15 minutes with timestamped logs
*/15 * * * * /usr/bin/python3 /path/to/traffic.py /path/to/websites.txt -v >> /path/to/logs/traffic-$(date +\%Y\%m\%d).log 2>&1
```

**Cron syntax reference:**
```
* * * * * command
│ │ │ │ │
│ │ │ │ └─── Day of week (0-7, Sunday = 0 or 7)
│ │ │ └───── Month (1-12)
│ │ └─────── Day of month (1-31)
│ └───────── Hour (0-23)
└─────────── Minute (0-59)
```

**View scheduled cron jobs:**
```bash
crontab -l
```

**Remove all cron jobs:**
```bash
crontab -r
```

### Linux - systemd Timer (Modern Alternative)

For more reliable scheduling on modern Linux systems:

**1. Create service file:** `/etc/systemd/system/traffic-generator.service`
```ini
[Unit]
Description=Traffic Generator Service
After=network.target

[Service]
Type=oneshot
User=yourusername
ExecStart=/usr/bin/python3 /path/to/traffic.py /path/to/websites.txt --cycles 3 --randomize
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
```

**2. Create timer file:** `/etc/systemd/system/traffic-generator.timer`
```ini
[Unit]
Description=Run Traffic Generator every 2 hours
Requires=traffic-generator.service

[Timer]
OnBootSec=5min
OnUnitActiveSec=2h
Persistent=true

[Install]
WantedBy=timers.target
```

**3. Enable and start:**
```bash
sudo systemctl daemon-reload
sudo systemctl enable traffic-generator.timer
sudo systemctl start traffic-generator.timer
```

**4. Check status:**
```bash
systemctl status traffic-generator.timer
systemctl list-timers --all
journalctl -u traffic-generator.service
```

### Windows - Task Scheduler (Python Version)

**Quick Setup:**

1. Open Task Scheduler (`Win + R` → `taskschd.msc`)
2. Create Basic Task → Name: "Python Traffic Generator"
3. Set trigger (Daily, Weekly, etc.)
4. Action: Start a program

**Program/script:**
```
C:\Python\python.exe
```
(Or wherever Python is installed - find with `where python` in cmd)

**Add arguments:**
```
"C:\Path\To\traffic.py" "C:\Path\To\websites.txt" --cycles 3 --randomize
```

**Start in:**
```
C:\Path\To\
```

**Advanced settings:**
- Run whether user is logged on or not
- Run with highest privileges (if needed)
- Configure for Windows 10/11

**With logging:**
```
"C:\Path\To\traffic.py" "C:\Path\To\websites.txt" -v > "C:\Path\To\logs\traffic-%date:~-4,4%%date:~-10,2%%date:~-7,2%.log" 2>&1
```

### Docker Container (Cross-Platform)

Run in a container for isolated, scheduled execution:

**Create Dockerfile:**
```dockerfile
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY traffic.py websites.txt ./
CMD ["python", "traffic.py", "websites.txt", "--cycles", "5", "--randomize"]
```

**Build and run:**
```bash
docker build -t traffic-generator .
docker run --rm traffic-generator
```

**Schedule with cron (run container hourly):**
```bash
0 * * * * docker run --rm traffic-generator >> /var/log/traffic.log 2>&1
```

## Troubleshooting

### "ModuleNotFoundError: No module named 'requests'"

**Problem:** Python can't find the requests library.

**Solution:**
```bash
# Install requests
pip install requests

# Or install from requirements.txt
pip install -r requirements.txt

# If using multiple Python versions
python3 -m pip install requests
```

### "Permission denied" when running ./traffic.py

**Problem:** Script isn't executable.

**Solution:**
```bash
chmod +x traffic.py
```

Or run with Python explicitly:
```bash
python3 traffic.py websites.txt
```

### Script runs but produces no output (cron jobs)

**Problem:** Cron has limited environment, output not captured.

**Solution:** Redirect output to log file:
```bash
0 * * * * /usr/bin/python3 /path/to/traffic.py /path/to/websites.txt -v >> /var/log/traffic.log 2>&1
```

### "No such file or directory" in cron

**Problem:** Cron uses different PATH or working directory.

**Solution:** Use absolute paths for everything:
```bash
# Find Python path
which python3

# Use full paths in crontab
0 * * * * /usr/bin/python3 /home/user/traffic.py /home/user/websites.txt
```

### SSL Certificate Verification Errors

**Problem:** SSL certificate verification fails for some sites.

**Solution:** The script should handle this, but if issues persist, you can disable SSL warnings:

Add to top of `traffic.py`:
```python
import urllib3
urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)
```

Or use environment variable:
```bash
export PYTHONWARNINGS="ignore:Unverified HTTPS request"
```

### "Connection timeout" or slow performance

**Problem:** Network issues or slow sites.

**Solution:**
- Increase timeout with `--timeout 20` (default is 10 seconds)
- Use longer delays: `--delay-min 3.0 --delay-max 7.0`
- Remove problematic sites from websites.txt
- For very fast local networks, you can decrease timeout: `--timeout 5`

### Cron job doesn't run

**Problem:** Cron service not running or syntax error.

**Solution:**
```bash
# Check if cron is running
systemctl status cron  # or crond on some systems

# Check cron logs
grep CRON /var/log/syslog
# or
journalctl -u cron

# Test cron syntax
# Run this to test every minute (then remove):
* * * * * /usr/bin/python3 /path/to/traffic.py /path/to/websites.txt >> /tmp/traffic-test.log 2>&1
```

### Virtual environment not activated in scheduled runs

**Problem:** Script uses wrong Python or can't find packages.

**Solution:** Activate virtual environment in command:
```bash
# Cron
0 * * * * source /path/to/venv/bin/activate && python /path/to/traffic.py /path/to/websites.txt

# Systemd service - use full path to venv Python
ExecStart=/path/to/venv/bin/python /path/to/traffic.py /path/to/websites.txt
```

### Logging not working

**Problem:** Can't write to log file.

**Solution:**
```bash
# Create log directory with proper permissions
mkdir -p /path/to/logs
chmod 755 /path/to/logs

# Test logging manually
python3 traffic.py websites.txt -v >> /path/to/logs/test.log 2>&1
```

### Different behavior when run via cron vs manually

**Problem:** Environment variables differ between interactive shell and cron.

**Solution:** Set environment in crontab:
```bash
# Add environment variables at top of crontab
PATH=/usr/local/bin:/usr/bin:/bin
PYTHONPATH=/path/to/modules

# Then your scheduled commands
0 * * * * /usr/bin/python3 /path/to/traffic.py /path/to/websites.txt
```

## Notes

- The script uses a realistic User-Agent string to avoid being blocked
- Respect website terms of service and rate limits
- Some sites may have anti-bot measures that could block requests
- Use reasonable delays to avoid overwhelming servers
- Always use absolute paths in scheduled tasks (cron, systemd, Task Scheduler)
- Test your scheduled command manually before automating
- Monitor logs regularly to ensure tasks are running successfully

## License

This project is open source and available for personal and educational use.
