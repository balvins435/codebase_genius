"""
Codebase Genius - Main Entry Point
Supervisor agent that orchestrates the documentation pipeline
"""

import:py requests;
import:py os;
import:py from dotenv { load_dotenv }

# Load environment variables
load_dotenv();

# Node definitions
node CodebaseProject {
    has repo_url: str;
    has repo_name: str;
    has status: str = "pending";
    has file_tree: dict = {};
    has readme_summary: str = "";
    has ccg: dict = {};
    has documentation: str = "";
}

# Walker: Code Genius Supervisor
walker CodeGeniusSupervisor {
    has repo_url: str;
    has job_id: str;
    
    can analyze with CodebaseProject entry {
        # Step 1: Validate and clone repository
        print(f"Starting analysis for: {self.repo_url}");
        
        # TODO: Call RepoMapper walker
        # TODO: Call CodeAnalyzer walker
        # TODO: Call DocGenie walker
        
        here.status = "completed";
        return here;
    }
}

# API Walker for HTTP endpoints
walker APIHandler {
    has action: str;
    has data: dict;
    
    can serve with `root entry {
        if self.action == "analyze" {
            repo_url = self.data.get("repo_url");
            
            # Create project node
            project_node = CodebaseProject(
                repo_url=repo_url,
                repo_name=repo_url.split("/")[-1]
            );
            
            # Spawn supervisor
            supervisor = spawn CodeGeniusSupervisor(
                repo_url=repo_url,
                job_id="job_123"
            );
            
            result = supervisor visit project_node;
            
            return {
                "status": "success",
                "job_id": "job_123",
                "message": "Analysis started"
            };
        }
    }
}

# Main entry point
with entry {
    print("Codebase Genius Server Started");
    print("Visit http://localhost:8000/docs for API documentation");
}