# TODO - Traffic Generator

**Last Updated:** December 3, 2025

---

## 🔴 High Priority

### Functionality & Reliability

1. **Add Configurable Timeout** ✅ Both ✔️ **COMPLETED**
   - ~~Currently hardcoded to 10s in both implementations~~
   - ✔️ Added `--timeout` CLI argument (Python) and `-Timeout` parameter (PowerShell)
   - ✔️ Validates timeout > 0
   - ✔️ Default remains 10 seconds for backward compatibility
   - **Implementation:** Easy in both (argparse parameter / PowerShell parameter)

2. **Add Retry Logic** ✅ Both ✔️ **COMPLETED**
   - ~~Currently fails immediately on network errors~~
   - ✔️ Implemented configurable retry count (default: 2 retries with exponential backoff)
   - ✔️ Distinguishes between transient (timeout, connection errors) and permanent failures (4xx errors, invalid URLs)
   - ✔️ Added `--max-retries` and `--retry-delay` CLI options (Python) / `-MaxRetries` and `-RetryDelay` parameters (PowerShell)
   - ✔️ Exponential backoff: delay doubles with each retry attempt
   - **Implementation:** Easy in both (while loop with counter, `time.sleep()` / `Start-Sleep`)

3. **Logging to File** ✅ Both ✔️ **COMPLETED**
   - ✔️ Added `--log-file` option (Python) / `-LogFile` parameter (PowerShell)
   - ✔️ Supports CSV and JSON formats (auto-detected from file extension)
   - ✔️ Includes: timestamp, URL, status code, response time (ms), bytes received, success/failure, error message, retry count
   - ✔️ Logs written at end of run with summary message
   - ✔️ Verbose terminal output remains separate from machine-readable logs
   - **Implementation:** Easy in both (CSV with native libs, JSON with `json` / `ConvertTo-Json`)

4. **HTTP Status Code Handling** ✅ Both ✔️ **COMPLETED**
   - ✔️ Added `--accept-codes` option to specify acceptable status codes (e.g., 200,301,302)
   - ✔️ Logs final destination URL after redirects (new `final_url` field in logs)
   - ✔️ Distinguishes between client errors (4xx) and server errors (5xx) in statistics
   - ✔️ Verbose output shows redirect information and which codes are accepted
   - ✔️ Both Python and PowerShell versions support custom status code lists
   - **Implementation:** Easy in both (check `response.status_code` / `$response.StatusCode`)

### Testing & Quality

5. **Add Unit Tests** ⚠️ Python-focused
   - Create `tests/` directory with pytest suite
   - Test URL normalization, file parsing, error handling
   - Mock HTTP requests to test without network dependency
   - Add CI/CD pipeline (GitHub Actions) to run tests on push
   - **Implementation:** Python with pytest; PowerShell possible with Pester but less common
   - **Recommendation:** Focus on Python tests, manual testing for PowerShell

6. **Add Integration Tests** ⚠️ Python-focused
   - Test against local HTTP server (e.g., httpbin.org endpoints)
   - Verify actual request behavior (headers, redirects, timeouts)
   - Test scheduling scripts in containerized environment
   - **Implementation:** Python-focused (pytest + docker), PowerShell can use Pester
   - **Recommendation:** Python tests cover both implementations' HTTP behavior

---

## 🟡 Medium Priority

### Features

7. **Add Proxy Support** ✅ Both
   - Add `--proxy` option for HTTP/HTTPS/SOCKS5 proxies
   - Support rotating proxies from a list
   - Useful for testing geo-restrictions or load balancing
   - **Implementation:** Easy in both (`proxies=` parameter / `-Proxy` parameter)

8. **Custom Headers Per Site** ✅ Both
   - Extend `websites.txt` format to support JSON/YAML with per-URL configurations
   - Allow custom headers, methods (GET/POST), request bodies
   - Example: `{"url": "example.com", "headers": {"Authorization": "Bearer xxx"}}`
   - **Implementation:** Easy in both (native JSON parsing in both languages)

9. **Response Validation** ✅ Both
   - Add `--validate-content` option to check response contains expected text
   - Add `--validate-size` option to ensure response is within expected size range
   - Report validation failures separately from network failures
   - **Implementation:** Easy in both (string contains check, length comparison)

10. **Performance Metrics** ✅ Both
    - Track and report response times (min/max/avg/p95/p99)
    - Track bytes downloaded per site
    - Add `--benchmark` mode to focus on performance measurement
    - Output summary statistics at end
    - **Implementation:** Easy in both (`time.time()` / `Measure-Command`, statistics calculation)

11. **Cookie Persistence** ✅ Both
    - Add `--cookies-file` option to save/load session cookies between runs
    - Useful for maintaining authentication across scheduled runs
    - Support both Netscape and JSON cookie formats
    - **Implementation:** Moderate in both (cookies API in requests, `WebRequestSession` in PowerShell)

12. **Rate Limiting Awareness** ✅ Both
    - Add `--respect-retry-after` flag to honor HTTP 429 Retry-After headers
    - Implement per-domain rate limiting (max N requests per minute per domain)
    - Add `--rate-limit` option: e.g., `--rate-limit 10/minute`
    - **Implementation:** Moderate in both (parse headers, track timing per domain)

### Developer Experience

13. **Configuration File Support** ✅ Both
    - Add `--config` option to load settings from YAML/JSON file
    - Useful for complex setups with many options
    - Example: `config.yaml` with all parameters pre-configured
    - **Implementation:** Easy with JSON in both; YAML needs PyYAML (Python) or PowerShell-Yaml module

14. **Dry Run Mode** ✅ Both
    - Add `--dry-run` flag to validate configuration without making requests
    - Show what would be visited, in what order, with what delays
    - Useful for testing scheduling commands
    - **Implementation:** Easy in both (skip HTTP call, print intended actions)

15. **Progress Bar** ⚠️ Python-easier
    - Add optional progress bar for long-running operations (use `tqdm` in Python)
    - Show: current site, progress %, time elapsed, ETA
    - Make optional with `--progress` flag (don't show in verbose mode)
    - **Implementation:** Easy in Python (tqdm), harder in PowerShell (custom Write-Progress)

---

## 🟢 Low Priority

### Enhancements

16. **Multi-Threading Support** ✅ Both
    - Add `--threads` option for parallel requests
    - Default to sequential (current behavior) for safety
    - Use `concurrent.futures.ThreadPoolExecutor` (Python) or PowerShell Jobs
    - Respect `--delay` between batches, not individual requests
    - **Implementation:** Moderate in both (ThreadPoolExecutor / Start-Job with Runspaces)

17. **Headless Browser Support (Selenium)** ⚠️ Python-easier
    - Add `--use-browser` flag for JavaScript-heavy sites
    - Support Chrome/Firefox in headless mode
    - Captures rendered content and executes JS
    - Trade-off: Much slower, requires browser driver installation
    - **Implementation:** Easy in Python (Selenium), possible but harder in PowerShell
    - **Recommendation:** Python-only feature, document as limitation in PowerShell version

18. **Docker Compose Setup** 🐍 Python-only
    - Add `docker-compose.yml` for easy deployment
    - Include cron container for automated scheduling
    - Volume mounts for websites.txt and logs
    - Useful for production deployments
    - **Implementation:** Python-only (PowerShell in containers is uncommon)

19. **Statistics Dashboard** 🐍 Python-only
    - Create simple web dashboard to visualize traffic generation history
    - Parse log files to show graphs: success rate over time, response times, etc.
    - Flask/FastAPI app with basic charting (Chart.js)
    - **Implementation:** Python-only (web frameworks), but can parse logs from both versions

20. **Website List Management** ✅ Both
    - Add `--add-site` and `--remove-site` commands to edit websites.txt
    - Add `--validate-urls` command to check if all URLs are reachable before running
    - Support importing from sitemap.xml or CSV
    - **Implementation:** Easy in both (file I/O, CSV parsing native to both)

21. **Notifications** ✅ Both
    - Add webhook support (Slack/Discord/Teams) for run completion or failures
    - Email notifications for scheduled runs
    - Add `--notify-on` option: `success`, `failure`, `always`
    - **Implementation:** Easy in both (HTTP POST for webhooks, SMTP for email)

### Code Quality

22. **Type Hints & Mypy** 🐍 Python-only
    - Add complete type hints to all Python functions
    - Add mypy to CI/CD pipeline for static type checking
    - Improves code maintainability and IDE support
    - **Implementation:** Python-only (PowerShell has limited type system)

23. **Linting & Formatting** ✅ Both
    - Add `pyproject.toml` with black, ruff, isort configuration
    - Add PowerShell script analyzer (PSScriptAnalyzer) checks
    - Add pre-commit hooks to enforce style
    - Document code style in CONTRIBUTING.md
    - **Implementation:** Separate tooling for each (black/ruff vs PSScriptAnalyzer)

24. **Code Coverage** ⚠️ Python-focused
    - Add coverage reporting (pytest-cov)
    - Target 80%+ test coverage
    - Show coverage badge in README.md
    - **Implementation:** Python with pytest-cov; PowerShell with Pester coverage possible

### Documentation

25. **Add CHANGELOG.md** ✅ Both
    - Track version history and changes
    - Follow Keep a Changelog format
    - Link to semantic versioning strategy
    - **Implementation:** Single file documenting both versions

26. **Add CONTRIBUTING.md** ✅ Both
    - Guidelines for contributing (coding style, testing requirements)
    - How to maintain dual implementation parity
    - Pull request template
    - **Implementation:** Single file with guidance for both languages

27. **Video Tutorial** ✅ Both
    - Record screencast showing setup and basic usage
    - Windows and Linux examples
    - Scheduling setup walkthrough
    - **Implementation:** Demonstrate both versions in video

28. **Example Use Cases** ✅ Both
    - Add `examples/` directory with real-world scenarios
    - Web analytics testing workflow
    - Load testing setup
    - Monitoring setup with alerting
    - **Implementation:** Examples work with both versions

---

## 📋 Maintenance

### Ongoing Tasks

- Keep dependencies updated (especially `requests` library for security fixes)
- Test with new Python/PowerShell versions as released
- Monitor GitHub Issues/Discussions for user feedback
- Update documentation based on common user questions

### Known Limitations to Document

- No JavaScript execution in default mode (document when to use Selenium)
- WAF/Cloudflare detection limitations
- robots.txt not respected (document responsible usage)
- Session state not shared between script runs

---

## 🎯 Quick Wins (Easy Implementations)

Start here for high-impact, low-effort improvements:

1. **Configurable timeout** (~30 min) ✅ Both - Add CLI argument, pass to request
2. **HTTP status code acceptance** (~45 min) ✅ Both - Parse codes, check in condition
3. **Dry run mode** (~20 min) ✅ Both - Add flag, print actions without executing
4. **Add .gitignore for logs** (~5 min) ✅ Both - Already has *.log, just verify
5. **Progress bar** (~1 hour) ⚠️ Python-easier - Add tqdm dependency (Python), Write-Progress (PowerShell)

---

## 📊 Implementation Summary

### ✅ Fully Compatible (Both Python + PowerShell)
**High Priority:** Configurable timeout, Retry logic, Logging to file, HTTP status code handling  
**Medium Priority:** Proxy support, Custom headers, Response validation, Performance metrics, Cookie persistence, Rate limiting, Config files, Dry run mode  
**Low Priority:** Multi-threading, Website list management, Notifications, Linting, Documentation items

**Total: 23 items** - Maintain dual implementation parity

### ⚠️ Python-Easier (Possible in PowerShell but harder)
**High Priority:** Unit tests, Integration tests (use Pester for PowerShell)  
**Medium Priority:** Progress bar (tqdm vs Write-Progress)  
**Low Priority:** Headless browser (Selenium), Code coverage

**Total: 5 items** - Implement in both, but expect more effort for PowerShell

### 🐍 Python-Only (Not practical for PowerShell)
**Low Priority:** Docker Compose, Statistics dashboard (web app), Type hints & Mypy

**Total: 3 items** - Document as Python-exclusive features

---

## 🚀 Next Release Roadmap

### v1.1 (Next Minor Release)
- Configurable timeout
- Retry logic
- Logging to file
- Unit tests
- HTTP status code handling

### v1.2 (Future Release)
- Proxy support
- Configuration file support
- Response validation
- Performance metrics
- Cookie persistence

### v2.0 (Major Release)
- Multi-threading support
- Custom headers per site
- Statistics dashboard
- Headless browser support (optional)

---

**Notes:**
- Maintain dual implementation parity (Python + PowerShell) for all features
- Test on Linux, macOS, and Windows before release
- Update all three README files when adding features
- Keep single-file design unless complexity requires refactoring
