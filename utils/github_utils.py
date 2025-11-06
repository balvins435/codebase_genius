"""
GitHub utilities for cloning and validating repositories
"""

import os
import re
import shutil
from git import Repo
from urllib.parse import urlparse

def validate_url(url: str) -> bool:
    """Validate GitHub URL format"""
    pattern = r'https://github\.com/[\w-]+/[\w.-]+/?'
    return bool(re.match(pattern, url))

def clone_repo(repo_url: str, temp_dir: str) -> str:
    """Clone repository to temporary directory"""
    # Extract repo name
    repo_name = repo_url.rstrip('/').split('/')[-1]
    if repo_name.endswith('.git'):
        repo_name = repo_name[:-4]
    
    # Create temp directory
    os.makedirs(temp_dir, exist_ok=True)
    repo_path = os.path.join(temp_dir, repo_name)
    
    # Remove if exists
    if os.path.exists(repo_path):
        shutil.rmtree(repo_path)
    
    # Clone repository
    print(f"Cloning {repo_url} to {repo_path}...")
    Repo.clone_from(repo_url, repo_path, depth=1)
    
    return repo_path

def get_repo_info(repo_url: str) -> dict:
    """Extract repository information from URL"""
    parsed = urlparse(repo_url)
    parts = parsed.path.strip('/').split('/')
    
    return {
        'owner': parts[0] if len(parts) > 0 else None,
        'name': parts[1] if len(parts) > 1 else None,
        'full_name': '/'.join(parts[:2]) if len(parts) > 1 else None
    }