"""
Repo Mapper Agent
Clones repository and creates structural map
"""

import:py from utils.github_utils { clone_repo, validate_url }
import:py os;

node RepositoryMap {
    has file_tree: dict;
    has readme_content: str;
    has readme_summary: str;
    has entry_points: list;
    has total_files: int;
    has languages: dict;
}

walker RepoMapper {
    has repo_url: str;
    has temp_dir: str = "./temp_repos";
    
    can map_repository with CodebaseProject entry {
        print(f"[RepoMapper] Mapping repository: {self.repo_url}");
        
        # Step 1: Validate URL
        if not validate_url(self.repo_url) {
            return {"error": "Invalid repository URL"};
        }
        
        # Step 2: Clone repository
        repo_path = clone_repo(self.repo_url, self.temp_dir);
        
        # Step 3: Build file tree
        file_tree = self.build_file_tree(repo_path);
        
        # Step 4: Find and summarize README
        readme_info = self.process_readme(repo_path);
        
        # Step 5: Identify entry points
        entry_points = self.find_entry_points(repo_path);
        
        # Update project node
        here.file_tree = file_tree;
        here.readme_summary = readme_info["summary"];
        
        # Create repository map node
        map_node = RepositoryMap(
            file_tree=file_tree,
            readme_content=readme_info["content"],
            readme_summary=readme_info["summary"],
            entry_points=entry_points,
            total_files=len(file_tree.get("files", [])),
            languages=self.detect_languages(file_tree)
        );
        
        return map_node;
    }
    
    can build_file_tree(repo_path: str) -> dict {
        """Build hierarchical file tree, ignoring irrelevant directories"""
        ignore_dirs = {".git", "node_modules", "__pycache__", "venv", 
                       ".venv", "build", "dist", ".idea", ".vscode"};
        ignore_files = {".DS_Store", ".gitignore", "*.pyc"};
        
        tree = {
            "root": repo_path,
            "files": [],
            "structure": {}
        };
        
        # Use Python's os.walk via py module
        import:py os.walk as walk;
        
        for root, dirs, files in walk(repo_path) {
            # Filter out ignored directories
            dirs[:] = [d for d in dirs if d not in ignore_dirs];
            
            for file in files {
                if file not in ignore_files {
                    full_path = os.path.join(root, file);
                    rel_path = os.path.relpath(full_path, repo_path);
                    tree["files"].append(rel_path);
                }
            }
        }
        
        return tree;
    }
    
    can process_readme(repo_path: str) -> dict {
        """Find and summarize README file"""
        import:py os.path;
        
        readme_files = ["README.md", "readme.md", "README.txt", "README"];
        readme_content = "";
        
        for readme in readme_files {
            readme_path = os.path.join(repo_path, readme);
            if os.path.exists(readme_path) {
                with open(readme_path, 'r') as f {
                    readme_content = f.read();
                    break;
                }
            }
        }
        
        # Summarize using LLM ability
        if readme_content {
            summary = can summarize_text(readme_content);
        } else {
            summary = "No README found";
        }
        
        return {
            "content": readme_content,
            "summary": summary
        };
    }
    
    can find_entry_points(repo_path: str) -> list {
        """Identify main entry point files"""
        import:py os;
        
        entry_patterns = [
            "main.py", "app.py", "__main__.py", "main.jac",
            "index.py", "run.py", "server.py", "cli.py"
        ];
        
        entry_points = [];
        
        for pattern in entry_patterns {
            for root, dirs, files in os.walk(repo_path) {
                if pattern in files {
                    entry_points.append(
                        os.path.relpath(os.path.join(root, pattern), repo_path)
                    );
                }
            }
        }
        
        return entry_points if entry_points else ["No entry points found"];
    }
    
    can detect_languages(file_tree: dict) -> dict {
        """Detect programming languages in repository"""
        extensions = {};
        
        for file in file_tree.get("files", []) {
            ext = os.path.splitext(file)[1];
            if ext {
                extensions[ext] = extensions.get(ext, 0) + 1;
            }
        }
        
        return extensions;
    }
}

# LLM Ability for summarization
can summarize_text(text: str) -> str by llm(
    "You are a technical documentation expert. "
    "Summarize the following README content in 2-3 concise sentences, "
    "highlighting the project's purpose and key features."
);