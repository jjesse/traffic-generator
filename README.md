# Traffic Generator

A simple script to generate web traffic by visiting a list of websites. Useful for testing, analytics validation, or simulating user activity.

**Available in two versions:**
- 🐍 **Python** (`traffic.py`) - Cross-platform, requires Python 3.6+
- 💻 **PowerShell** (`traffic.ps1`) - Native Windows support, no dependencies

See [README-PowerShell.md](README-PowerShell.md) for PowerShell-specific instructions.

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

**Combined options**:
```bash
./traffic.py websites.txt -v -c 10 -r --delay-min 1.5 --delay-max 4.0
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
                  [--delay-max DELAY_MAX] websites_file

positional arguments:
  websites_file         Text file containing list of websites (one per line)

optional arguments:
  -h, --help            show this help message and exit
  -v, --verbose         Show detailed output for each visit
  -c, --cycles CYCLES   Number of times to cycle through the website list (default: 1)
  -r, --randomize       Randomize the order of websites in each cycle
  --delay-min DELAY_MIN Minimum delay between requests in seconds (default: 1.0)
  --delay-max DELAY_MAX Maximum delay between requests in seconds (default: 3.0)
```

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

## Notes

- The script uses a realistic User-Agent string to avoid being blocked
- Respect website terms of service and rate limits
- Some sites may have anti-bot measures that could block requests
- Use reasonable delays to avoid overwhelming servers

## License

This project is open source and available for personal and educational use.
