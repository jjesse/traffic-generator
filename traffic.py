#!/usr/bin/env python3
"""
Traffic Generator - Visit websites from a list and generate traffic
"""

import sys
import time
import argparse
import random
import csv
import json
from datetime import datetime
from pathlib import Path
from typing import List, Optional, Dict, Any
from urllib.parse import urlparse

try:
    import requests
    from requests.exceptions import RequestException
    import urllib3
    urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)
except ImportError:
    print("Error: 'requests' library not found. Install it with: pip install requests")
    sys.exit(1)


class TrafficGenerator:
    """Generate web traffic by visiting a list of websites"""
    
    def __init__(self, verbose: bool = False, delay_range: tuple = (1, 3), timeout: int = 10, max_retries: int = 2, retry_delay: float = 1.0, log_file: Optional[str] = None, accept_codes: List[int] = None):
        self.verbose = verbose
        self.delay_range = delay_range
        self.timeout = timeout
        self.max_retries = max_retries
        self.retry_delay = retry_delay
        self.log_file = log_file
        self.accept_codes = accept_codes if accept_codes else [200]
        self.log_format = None
        self.log_entries = []
        
        # Determine log format from file extension
        if log_file:
            if log_file.endswith('.json'):
                self.log_format = 'json'
            elif log_file.endswith('.csv'):
                self.log_format = 'csv'
            else:
                # Default to CSV if no extension specified
                self.log_format = 'csv'
                self.log_file = log_file + '.csv'
        
        self.session = requests.Session()
        self.session.headers.update({
            'User-Agent': 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36'
        })
        
    def load_websites(self, filepath: str) -> List[tuple]:
        """Load website URLs from a text file
        
        Returns list of tuples: (url, verify_ssl)
        URLs can be marked with [insecure] flag to skip SSL verification:
        example.com [insecure]
        """
        try:
            with open(filepath, 'r') as f:
                websites = [line.strip() for line in f if line.strip() and not line.startswith('#')]
            
            # Validate and normalize URLs, check for [insecure] flag
            normalized = []
            for line in websites:
                verify_ssl = True
                url = line
                
                # Check for [insecure] flag
                if '[insecure]' in line.lower():
                    url = line.lower().replace('[insecure]', '').strip()
                    verify_ssl = False
                
                # Normalize URL
                if not url.startswith(('http://', 'https://')):
                    url = 'https://' + url
                
                normalized.append((url, verify_ssl))
            
            return normalized
        except FileNotFoundError:
            print(f"Error: File '{filepath}' not found")
            sys.exit(1)
        except Exception as e:
            print(f"Error reading file: {e}")
            sys.exit(1)
    
    def visit_website(self, url: str, verify_ssl: bool = True) -> Dict[str, Any]:
        """Visit a single website with retry logic and return detailed status
        
        Args:
            url: Website URL to visit
            verify_ssl: Whether to verify SSL certificates (False for self-signed certs)
        """
        attempt = 0
        start_time = time.time()
        
        while attempt <= self.max_retries:
            try:
                if self.verbose:
                    if attempt > 0:
                        print(f"Visiting: {url}... (retry {attempt}/{self.max_retries})", end=' ')
                    else:
                        print(f"Visiting: {url}...", end=' ')
                
                response = self.session.get(url, timeout=self.timeout, allow_redirects=True, verify=verify_ssl)
                response_time = time.time() - start_time
                bytes_received = len(response.content)
                
                # Get final URL after redirects
                final_url = response.url if response.url != url else None
                
                # Check if status code is acceptable
                is_success = response.status_code in self.accept_codes
                
                # Log the visit
                self._log_visit(url, response.status_code, response_time, bytes_received, is_success, None, attempt, final_url)
                
                if is_success:
                    if self.verbose:
                        redirect_info = f" -> {final_url}" if final_url else ""
                        print(f"✓ Success ({bytes_received} bytes){redirect_info}")
                    return {'success': True, 'status_code': response.status_code}
                else:
                    if self.verbose:
                        print(f"⚠ Status {response.status_code} (not in accepted codes: {self.accept_codes})")
                    # Non-accepted status codes are permanent failures, don't retry
                    error_type = 'client_error' if 400 <= response.status_code < 500 else 'server_error' if 500 <= response.status_code < 600 else 'other'
                    return {'success': False, 'status_code': response.status_code, 'error_type': error_type}
                    
            except RequestException as e:
                # Distinguish between transient and permanent failures
                is_transient = self._is_transient_error(e)
                
                if attempt < self.max_retries and is_transient:
                    # Transient error - retry with exponential backoff
                    backoff_delay = self.retry_delay * (2 ** attempt)
                    if self.verbose:
                        print(f"✗ Failed: {str(e)}")
                        print(f"  Retrying in {backoff_delay:.1f}s...", end=' ')
                    time.sleep(backoff_delay)
                    attempt += 1
                else:
                    # Permanent failure or max retries exceeded
                    response_time = time.time() - start_time
                    error_message = str(e)
                    
                    # Log the failed visit
                    self._log_visit(url, None, response_time, 0, False, error_message, attempt)
                    
                    if self.verbose:
                        if is_transient:
                            print(f"✗ Failed after {attempt + 1} attempts: {error_message}")
                        else:
                            print(f"✗ Failed (permanent): {error_message}")
                    return {'success': False, 'error_type': 'network_error', 'error_message': error_message}
        
        return {'success': False, 'error_type': 'network_error'}
    
    def _is_transient_error(self, exception: RequestException) -> bool:
        """Determine if an error is transient (should retry) or permanent (should skip)"""
        import requests.exceptions as req_exc
        
        # Transient errors that warrant retry
        transient_errors = (
            req_exc.ConnectionError,
            req_exc.Timeout,
            req_exc.ConnectTimeout,
            req_exc.ReadTimeout,
        )
        
        # Permanent errors that should not be retried
        permanent_errors = (
            req_exc.InvalidURL,
            req_exc.InvalidSchema,
            req_exc.MissingSchema,
        )
        
        if isinstance(exception, permanent_errors):
            return False
        
        if isinstance(exception, transient_errors):
            return True
        
        # HTTPError - check status code
        if isinstance(exception, req_exc.HTTPError):
            if hasattr(exception, 'response') and exception.response is not None:
                # 5xx errors are transient (server issues), 4xx are permanent (client issues)
                return 500 <= exception.response.status_code < 600
        
        # Default to transient for unknown errors
        return True
    
    def _log_visit(self, url: str, status_code: Optional[int], response_time: float, bytes_received: int, success: bool, error: Optional[str], retries: int, final_url: Optional[str] = None):
        """Log a visit to file if logging is enabled"""
        if not self.log_file:
            return
        
        log_entry = {
            'timestamp': datetime.now().isoformat(),
            'url': url,
            'final_url': final_url if final_url else url,
            'status_code': status_code if status_code else 'N/A',
            'response_time_ms': round(response_time * 1000, 2),
            'bytes_received': bytes_received,
            'success': success,
            'error_message': error if error else '',
            'retries': retries
        }
        
        self.log_entries.append(log_entry)
    
    def _write_logs(self):
        """Write accumulated logs to file"""
        if not self.log_file or not self.log_entries:
            return
        
        try:
            if self.log_format == 'json':
                with open(self.log_file, 'w') as f:
                    json.dump(self.log_entries, f, indent=2)
            elif self.log_format == 'csv':
                with open(self.log_file, 'w', newline='') as f:
                    fieldnames = ['timestamp', 'url', 'final_url', 'status_code', 'response_time_ms', 'bytes_received', 'success', 'error_message', 'retries']
                    writer = csv.DictWriter(f, fieldnames=fieldnames)
                    writer.writeheader()
                    writer.writerows(self.log_entries)
            
            if self.verbose:
                print(f"\nLogs written to: {self.log_file}")
        except Exception as e:
            print(f"Warning: Failed to write logs to {self.log_file}: {e}")
    
    def generate_traffic(self, websites: List[str], cycles: int = 1, randomize: bool = False):
        """Generate traffic by visiting all websites"""
        total_visits = len(websites) * cycles
        successful = 0
        failed = 0
        client_errors = 0  # 4xx errors
        server_errors = 0  # 5xx errors
        network_errors = 0  # Connection/timeout errors
        
        print(f"Starting traffic generation...")
        print(f"Websites: {len(websites)}")
        print(f"Cycles: {cycles}")
        print(f"Total visits: {total_visits}")
        print(f"Accepted status codes: {self.accept_codes}")
        print("-" * 60)
        
        for cycle in range(cycles):
            if cycles > 1:
                print(f"\nCycle {cycle + 1}/{cycles}")
            
            sites_to_visit = websites.copy()
            if randomize:
                random.shuffle(sites_to_visit)
            
            for url_data in sites_to_visit:
                url, verify_ssl = url_data
                result = self.visit_website(url, verify_ssl)
                if result['success']:
                    successful += 1
                else:
                    failed += 1
                    # Track error types for statistics
                    error_type = result.get('error_type', 'other')
                    if error_type == 'client_error':
                        client_errors += 1
                    elif error_type == 'server_error':
                        server_errors += 1
                    elif error_type == 'network_error':
                        network_errors += 1
                
                # Random delay between requests
                if url_data != sites_to_visit[-1] or cycle < cycles - 1:
                    delay = random.uniform(*self.delay_range)
                    if self.verbose:
                        print(f"  Waiting {delay:.1f}s...")
                    time.sleep(delay)
        
        # Write logs to file
        self._write_logs()
        
        print("-" * 60)
        print(f"Traffic generation complete!")
        print(f"✓ Successful: {successful}")
        print(f"✗ Failed: {failed}")
        if failed > 0:
            print(f"  - Client errors (4xx): {client_errors}")
            print(f"  - Server errors (5xx): {server_errors}")
            print(f"  - Network errors: {network_errors}")
        print(f"Success rate: {(successful/total_visits*100):.1f}%")


def main():
    parser = argparse.ArgumentParser(
        description='Generate web traffic by visiting websites from a list',
        epilog='Example: ./traffic.py websites.txt'
    )
    parser.add_argument(
        'websites_file',
        help='Text file containing list of websites (one per line)'
    )
    parser.add_argument(
        '-v', '--verbose',
        action='store_true',
        help='Show detailed output for each visit'
    )
    parser.add_argument(
        '-c', '--cycles',
        type=int,
        default=1,
        help='Number of times to cycle through the website list (default: 1)'
    )
    parser.add_argument(
        '-r', '--randomize',
        action='store_true',
        help='Randomize the order of websites in each cycle'
    )
    parser.add_argument(
        '--delay-min',
        type=float,
        default=1.0,
        help='Minimum delay between requests in seconds (default: 1.0)'
    )
    parser.add_argument(
        '--delay-max',
        type=float,
        default=3.0,
        help='Maximum delay between requests in seconds (default: 3.0)'
    )
    parser.add_argument(
        '--timeout',
        type=int,
        default=10,
        help='Request timeout in seconds (default: 10)'
    )
    parser.add_argument(
        '--max-retries',
        type=int,
        default=2,
        help='Maximum number of retries for failed requests (default: 2)'
    )
    parser.add_argument(
        '--retry-delay',
        type=float,
        default=1.0,
        help='Initial delay between retries in seconds, doubles with each retry (default: 1.0)'
    )
    parser.add_argument(
        '--log-file',
        type=str,
        default=None,
        help='Log file path for structured logging (CSV or JSON format based on extension)'
    )
    parser.add_argument(
        '--accept-codes',
        type=str,
        default='200',
        help='Comma-separated list of acceptable HTTP status codes (default: 200). Example: 200,301,302'
    )
    
    args = parser.parse_args()
    
    # Validate delay range
    if args.delay_min < 0 or args.delay_max < args.delay_min:
        print("Error: Invalid delay range")
        sys.exit(1)
    
    # Validate timeout
    if args.timeout <= 0:
        print("Error: Timeout must be greater than 0")
        sys.exit(1)
    
    # Validate retry parameters
    if args.max_retries < 0:
        print("Error: Max retries must be 0 or greater")
        sys.exit(1)
    
    if args.retry_delay <= 0:
        print("Error: Retry delay must be greater than 0")
        sys.exit(1)
    
    # Parse accept codes
    try:
        accept_codes = [int(code.strip()) for code in args.accept_codes.split(',')]
        for code in accept_codes:
            if code < 100 or code >= 600:
                print(f"Error: Invalid HTTP status code: {code}")
                sys.exit(1)
    except ValueError:
        print("Error: Invalid accept-codes format. Use comma-separated integers (e.g., 200,301,302)")
        sys.exit(1)
    
    # Create traffic generator
    generator = TrafficGenerator(
        verbose=args.verbose,
        delay_range=(args.delay_min, args.delay_max),
        timeout=args.timeout,
        max_retries=args.max_retries,
        retry_delay=args.retry_delay,
        log_file=args.log_file,
        accept_codes=accept_codes
    )
    
    # Load websites
    websites = generator.load_websites(args.websites_file)
    
    if not websites:
        print("Error: No valid websites found in file")
        sys.exit(1)
    
    # Generate traffic
    try:
        generator.generate_traffic(websites, cycles=args.cycles, randomize=args.randomize)
    except KeyboardInterrupt:
        print("\n\nTraffic generation interrupted by user")
        sys.exit(0)


if __name__ == '__main__':
    main()
