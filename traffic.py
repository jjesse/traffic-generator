#!/usr/bin/env python3
"""
Traffic Generator - Visit websites from a list and generate traffic
"""

import sys
import time
import argparse
import random
from pathlib import Path
from typing import List
from urllib.parse import urlparse

try:
    import requests
    from requests.exceptions import RequestException
except ImportError:
    print("Error: 'requests' library not found. Install it with: pip install requests")
    sys.exit(1)


class TrafficGenerator:
    """Generate web traffic by visiting a list of websites"""
    
    def __init__(self, verbose: bool = False, delay_range: tuple = (1, 3), timeout: int = 10):
        self.verbose = verbose
        self.delay_range = delay_range
        self.timeout = timeout
        self.session = requests.Session()
        self.session.headers.update({
            'User-Agent': 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36'
        })
        
    def load_websites(self, filepath: str) -> List[str]:
        """Load website URLs from a text file"""
        try:
            with open(filepath, 'r') as f:
                websites = [line.strip() for line in f if line.strip() and not line.startswith('#')]
            
            # Validate and normalize URLs
            normalized = []
            for url in websites:
                if not url.startswith(('http://', 'https://')):
                    url = 'https://' + url
                normalized.append(url)
            
            return normalized
        except FileNotFoundError:
            print(f"Error: File '{filepath}' not found")
            sys.exit(1)
        except Exception as e:
            print(f"Error reading file: {e}")
            sys.exit(1)
    
    def visit_website(self, url: str) -> bool:
        """Visit a single website and return success status"""
        try:
            if self.verbose:
                print(f"Visiting: {url}...", end=' ')
            
            response = self.session.get(url, timeout=self.timeout, allow_redirects=True)
            
            if response.status_code == 200:
                if self.verbose:
                    print(f"✓ Success ({len(response.content)} bytes)")
                return True
            else:
                if self.verbose:
                    print(f"⚠ Status {response.status_code}")
                return False
                
        except RequestException as e:
            if self.verbose:
                print(f"✗ Failed: {str(e)}")
            return False
    
    def generate_traffic(self, websites: List[str], cycles: int = 1, randomize: bool = False):
        """Generate traffic by visiting all websites"""
        total_visits = len(websites) * cycles
        successful = 0
        failed = 0
        
        print(f"Starting traffic generation...")
        print(f"Websites: {len(websites)}")
        print(f"Cycles: {cycles}")
        print(f"Total visits: {total_visits}")
        print("-" * 60)
        
        for cycle in range(cycles):
            if cycles > 1:
                print(f"\nCycle {cycle + 1}/{cycles}")
            
            sites_to_visit = websites.copy()
            if randomize:
                random.shuffle(sites_to_visit)
            
            for url in sites_to_visit:
                if self.visit_website(url):
                    successful += 1
                else:
                    failed += 1
                
                # Random delay between requests
                if url != sites_to_visit[-1] or cycle < cycles - 1:
                    delay = random.uniform(*self.delay_range)
                    if self.verbose:
                        print(f"  Waiting {delay:.1f}s...")
                    time.sleep(delay)
        
        print("-" * 60)
        print(f"Traffic generation complete!")
        print(f"✓ Successful: {successful}")
        print(f"✗ Failed: {failed}")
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
    
    args = parser.parse_args()
    
    # Validate delay range
    if args.delay_min < 0 or args.delay_max < args.delay_min:
        print("Error: Invalid delay range")
        sys.exit(1)
    
    # Validate timeout
    if args.timeout <= 0:
        print("Error: Timeout must be greater than 0")
        sys.exit(1)
    
    # Create traffic generator
    generator = TrafficGenerator(
        verbose=args.verbose,
        delay_range=(args.delay_min, args.delay_max),
        timeout=args.timeout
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
