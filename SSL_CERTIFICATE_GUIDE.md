# SSL Certificate Handling Guide

## Overview
Both the Python and PowerShell traffic generator scripts now support skipping SSL certificate verification for specific websites. This is useful for:
- Local development servers with self-signed certificates
- Internal corporate sites with custom CAs
- Testing environments without proper SSL setup

## How to Use

### Method 1: Using the [insecure] Flag (Recommended)
Add the `[insecure]` flag after any URL in your `websites.txt` file:

```
# Local development sites
localhost:8443 [insecure]
dev.internal.com [insecure]
192.168.1.100:8443 [insecure]

# Regular sites with valid SSL
google.com
github.com
```

The flag is **case-insensitive**, so `[INSECURE]` or `[Insecure]` will also work.

### Supported URL Formats
All of these formats work correctly:

```
# With protocol and flag
https://localhost:8443 [insecure]

# Without protocol (https:// will be added automatically)
localhost:8443 [insecure]

# IP addresses
192.168.1.100:8443 [insecure]

# Domains
dev.myapp.local [insecure]
test.example.com [insecure]
```

## Implementation Details

### Python (`traffic.py`)
- Uses `verify=False` parameter in `requests.get()`
- Automatically suppresses `InsecureRequestWarning` to keep output clean
- Each URL is tracked individually with its SSL verification setting

### PowerShell (`traffic.ps1`)
- **PowerShell 6+**: Uses `-SkipCertificateCheck` parameter (preferred method)
- **PowerShell 5.1**: Falls back to setting `ServerCertificateValidationCallback` globally
  - Note: In PS 5.1, this affects all requests in the session, not just flagged ones
  - Recommendation: Use PowerShell 7+ for better isolation

## Security Considerations

⚠️ **Warning**: Disabling SSL verification reduces security!

**Only use `[insecure]` for:**
- ✅ Local development/testing environments
- ✅ Internal networks you control
- ✅ Temporary testing scenarios

**Do NOT use for:**
- ❌ Production monitoring
- ❌ Public internet sites
- ❌ Sites with sensitive data

## Examples

### Example 1: Mixed Environment
```
# websites.txt
# Production sites (verify SSL)
https://api.mycompany.com
https://www.mycompany.com

# Local dev environment (skip SSL verification)
localhost:3000 [insecure]
localhost:8443 [insecure]

# Staging with self-signed cert
staging.mycompany.local [insecure]
```

### Example 2: All Local Development
```
# websites.txt
# Local microservices with self-signed certs
localhost:8080 [insecure]
localhost:8081 [insecure]
localhost:8082 [insecure]
api.dev.local [insecure]
web.dev.local [insecure]
```

## Running the Scripts

Both scripts automatically detect and handle the `[insecure]` flag:

**Python:**
```bash
./traffic.py websites.txt -v
```

**PowerShell:**
```powershell
.\traffic.ps1 -WebsitesFile websites.txt -VerboseOutput
```

## Troubleshooting

### Python: "SSL: CERTIFICATE_VERIFY_FAILED"
If you see this error even with `[insecure]` flag:
1. Verify the flag is spelled correctly: `[insecure]`
2. Check that the URL has the flag on the same line
3. Make sure there are no extra spaces inside the brackets

### PowerShell 5.1: Certificate errors persist
If PowerShell 5.1 still shows certificate errors:
1. The global callback should handle it, but may need admin rights
2. Consider upgrading to PowerShell 7+ for better support
3. Check that the URL is correctly parsed (enable `-VerboseOutput`)

### PowerShell 7+: "SkipCertificateCheck not recognized"
If you see this error:
1. Verify you're running PowerShell 7 or later: `$PSVersionTable.PSVersion`
2. Update to the latest PowerShell version

## Technical Notes

### Python Implementation
```python
# Loads URLs with verification status
websites = [
    ("https://google.com", True),      # Verify SSL
    ("https://localhost:8443", False)  # Skip verification
]

# Passes verify_ssl to request
response = self.session.get(url, verify=verify_ssl)
```

### PowerShell Implementation
```powershell
# Loads URLs as hashtables
$websites = @(
    @{ URL = "https://google.com"; VerifySSL = $true },
    @{ URL = "https://localhost:8443"; VerifySSL = $false }
)

# Adds SkipCertificateCheck parameter when needed (PS 6+)
if (-not $verifySSL -and $PSVersionTable.PSVersion.Major -ge 6) {
    $requestParams['SkipCertificateCheck'] = $true
}
```

## Version History
- **December 17, 2025**: Initial SSL certificate handling feature added
  - Added `[insecure]` flag support to both Python and PowerShell
  - Maintained dual implementation parity
  - Added comprehensive documentation
