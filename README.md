# Traffic Generator

Simple scripts to generate web traffic by visiting websites from a list. Useful for testing web analytics, simulating user activity, and site monitoring.

## 📦 Two Versions Available

Choose the version that works best for your environment:

### 🐍 Python Version
**File:** `traffic.py` | **Documentation:** [README-Python.md](README-Python.md)

- ✅ Cross-platform (Linux, macOS, Windows)
- ✅ Requires Python 3.6+
- ✅ Single dependency (requests library)
- ✅ Easily scheduled with cron, systemd, or Task Scheduler

**Quick start:**
```bash
pip install -r requirements.txt
./traffic.py websites.txt
./traffic.py websites.txt --timeout 15  # Custom timeout
```

### 💻 PowerShell Version
**File:** `traffic.ps1` | **Documentation:** [README-PowerShell.md](README-PowerShell.md)

- ✅ Native Windows support (PowerShell 5.1+)
- ✅ No external dependencies
- ✅ Works on Linux/macOS with PowerShell 7+
- ✅ Easy scheduling with Windows Task Scheduler

**Quick start:**
```powershell
Unblock-File -Path .\traffic.ps1
.\traffic.ps1 -WebsitesFile websites.txt
.\traffic.ps1 -WebsitesFile websites.txt -Timeout 15  # Custom timeout
```

## 🚀 Features

- 📋 Load websites from a text file
- 🔄 Multiple cycles through the website list
- 🎲 Optional randomization of visit order
- ⏱️ Configurable delays between requests (simulate human behavior)
- 📊 Detailed statistics and success/failure tracking
- 🔍 Verbose mode for debugging
- ⏰ Easy to schedule for automated traffic generation
- 🔓 **SSL certificate control** - Skip verification for self-signed certs (NEW!)
- 🔁 Retry logic with exponential backoff
- 📝 Structured logging (CSV/JSON)

## 📝 Website List Format

Both versions use the same text file format:

```
# Comments start with #
google.com
github.com
https://example.com

# URLs without http:// will automatically get https:// added
stackoverflow.com

# Skip SSL verification for self-signed certificates
localhost:8443 [insecure]
dev.internal.com [insecure]
```

See `websites.txt` for a complete example.

**SSL Certificate Control:** Add `[insecure]` after any URL to skip SSL certificate verification. This is useful for local development servers with self-signed certificates. See [SSL_CERTIFICATE_GUIDE.md](SSL_CERTIFICATE_GUIDE.md) for details.

## 🎯 Common Use Cases

- **Web Analytics Testing** - Verify tracking implementations
- **Load Simulation** - Create realistic traffic patterns
- **Site Monitoring** - Regular health checks across domains
- **Development Testing** - Test proxies, rate limiting, caching

## 📚 Documentation

- **[README-Python.md](README-Python.md)** - Python version installation, usage, scheduling (cron/systemd), troubleshooting
- **[README-PowerShell.md](README-PowerShell.md)** - PowerShell version setup, Windows Task Scheduler, troubleshooting
- **[SSL_CERTIFICATE_GUIDE.md](SSL_CERTIFICATE_GUIDE.md)** - SSL certificate handling for self-signed certs
- **[.github/copilot-instructions.md](.github/copilot-instructions.md)** - AI agent guidance for development

## ⚙️ Scheduling

Both versions can be easily scheduled:

| Platform | Python | PowerShell |
|----------|---------|------------|
| **Linux** | cron, systemd timer | PowerShell 7 + cron |
| **macOS** | cron, launchd | PowerShell 7 + cron |
| **Windows** | Task Scheduler | Task Scheduler |

See respective README files for detailed scheduling instructions.

## 🔒 Security & Best Practices

- Review scripts before running
- Use reasonable delays to avoid overwhelming servers
- Respect website terms of service and rate limits
- Some sites may block automated traffic despite User-Agent spoofing
- Always test scheduling commands manually first

## 📄 License

This project is open source and available for personal and educational use.

---

**Choose your version:**
- 🐍 [Python Documentation →](README-Python.md)
- 💻 [PowerShell Documentation →](README-PowerShell.md)
