"""
Test script for Codebase Genius
"""

import requests
import time
import sys

def test_analysis(repo_url):
    """Test the analysis endpoint"""
    print(f"\nTesting Codebase Genius with: {repo_url}")
    print("=" * 60)
    
    # Start analysis
    response = requests.post(
        'http://localhost:8000/analyze',
        json={'repo_url': repo_url}
    )
    
    if response.status_code == 200:
        result = response.json()
        print(f"✓ Analysis started: {result}")
    else:
        print(f"✗ Error: {response.status_code}")
        print(response.text)

if __name__ == "__main__":
    if len(sys.argv) > 1:
        test_repo = sys.argv[1]
    else:
        # Default test repository
        test_repo = "https://github.com/pallets/flask"
    
    test_analysis(test_repo)