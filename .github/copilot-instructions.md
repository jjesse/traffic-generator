# Copilot Instructions - Traffic Generator

## Project Overview
Simple Python CLI tool that generates web traffic by visiting websites from a text file. Designed for testing web analytics, simulating user activity, and site monitoring.

## Architecture
- **Single-file design**: `traffic.py` contains all logic (TrafficGenerator class + CLI)
- **Synchronous requests**: Uses `requests.Session()` for HTTP calls with connection reuse
- **User-Agent spoofing**: Mimics Chrome browser to avoid basic bot detection
- **Random delays**: Configurable random delays between 1-3s (default) to simulate human behavior

## Key Components
- `TrafficGenerator` class: Core logic for loading URLs, visiting sites, tracking statistics
- `load_websites()`: Parses text file, auto-prefixes URLs with https:// if missing
- `visit_website()`: Makes GET request with 10s timeout, handles redirects
- `generate_traffic()`: Main loop supporting multiple cycles and randomization

## Running the Tool

### Basic execution
```bash
./traffic.py websites.txt              # Visit all sites once
python3 traffic.py websites.txt -v     # Verbose mode (show each visit)
```

### Common workflows
```bash
# Multiple cycles with randomization (simulate realistic browsing)
./traffic.py websites.txt --cycles 5 --randomize

# Slower traffic with longer delays
./traffic.py websites.txt --delay-min 3.0 --delay-max 7.0

# Testing: verbose mode for debugging
./traffic.py websites.txt -v
```

### Setup
```bash
pip install -r requirements.txt        # Install requests library
chmod +x traffic.py                    # Make executable (Linux/Mac)
```

## Website List Format
- One URL per line in plain text file
- Lines starting with `#` are comments (ignored)
- URLs auto-normalized: `example.com` → `https://example.com`
- See `websites.txt` for example with categorized sites

## Code Patterns
- **Error handling**: Graceful failures with try/except, prints error but continues to next site
- **CLI arguments**: Uses argparse with sensible defaults (1 cycle, 1-3s delays, no randomization)
- **Statistics tracking**: Counts successful/failed visits, calculates success rate
- **Keyboard interrupt**: Catches Ctrl+C for clean exit mid-execution

## Dependencies
- `requests` library (only external dependency): HTTP client with session management
- Python 3.6+ required (f-strings, type hints)

## Important Notes
- No authentication or cookie handling (stateless visits)
- Uses persistent session but doesn't store cookies between script runs
- Rate limiting: Delays prevent overwhelming servers, but respect site policies
- Some sites may still block: Cloudflare, WAFs can detect automated traffic despite User-Agent
- No JavaScript execution: Only fetches HTML (doesn't render or interact with page)

## Extension Points
If adding features, consider:
- Multi-threading for parallel visits (use `concurrent.futures.ThreadPoolExecutor`)
- Cookie persistence (use `session.cookies.save()` / `load()`)
- Custom headers per site (add dict to websites.txt parsing)
- Selenium integration for JS-heavy sites (requires browser driver)

---
*Generated: December 1, 2025*
