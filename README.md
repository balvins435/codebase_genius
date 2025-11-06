# Codebase Genius

An AI-powered multi-agent system for automatic code documentation generation.

## Features

- 🔍 Automatic repository analysis
- 📊 Code Context Graph (CCG) generation
- 📝 High-quality markdown documentation
- 🎨 Automatic diagram generation
- 🤖 Multi-agent architecture using Jac

## Setup

### 1. Install Dependencies
```bash
# Create virtual environment
python3 -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install requirements
pip install -r requirements.txt

# Install Jac (if not already installed)
pip install jaclang
```

### 2. Configure Environment
```bash
# Copy and edit .env file
cp .env.example .env
# Add your OpenAI or Gemini API key
```

### 3. Run the System
```bash
# Start the Jac server
jac serve main.jac

# In another terminal, test the API
curl -X POST http://localhost:8000/analyze \
  -H "Content-Type: application/json" \
  -d '{"repo_url": "https://github.com/username/repo"}'
```

## Usage

### API Endpoints

- `POST /analyze` - Analyze a repository and generate documentation
  - Body: `{"repo_url": "https://github.com/username/repo"}`
  
- `GET /status/{job_id}` - Check analysis status
  
- `GET /download/{job_id}` - Download generated documentation

### Example
```python
import requests

response = requests.post('http://localhost:8000/analyze', 
    json={'repo_url': 'https://github.com/example/repo'})

job_id = response.json()['job_id']
print(f"Analysis started: {job_id}")
```

## Architecture

### Agents

1. **Code Genius (Supervisor)** - Orchestrates the workflow
2. **Repo Mapper** - Maps repository structure and summarizes README
3. **Code Analyzer** - Builds Code Context Graph using Tree-sitter
4. **DocGenie** - Generates final markdown documentation with diagrams

### Workflow