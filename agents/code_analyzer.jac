"""
Code Analyzer Agent
Parses source code and builds Code Context Graph (CCG)
"""

import:py from utils.parser_utils { parse_file, extract_functions, extract_classes }

node CodeContextGraph {
    has functions: dict = {};
    has classes: dict = {};
    has modules: dict = {};
    has relationships: list = [];
}

node FunctionNode {
    has name: str;
    has file_path: str;
    has line_number: int;
    has parameters: list;
    has calls: list = [];  # Functions this calls
    has called_by: list = [];  # Functions that call this
    has docstring: str = "";
}

node ClassNode {
    has name: str;
    has file_path: str;
    has line_number: int;
    has methods: list = [];
    has inherits_from: list = [];
    has attributes: list = [];
    has docstring: str = "";
}

walker CodeAnalyzer {
    has repo_path: str;
    has file_list: list;
    has priority_files: list = [];
    
    can analyze_code with CodebaseProject entry {
        print("[CodeAnalyzer] Starting code analysis");
        
        # Get file list from project
        files = here.file_tree.get("files", []);
        
        # Filter Python and Jac files
        source_files = [f for f in files if f.endswith(('.py', '.jac'))];
        
        # Prioritize entry points
        self.priority_files = self.prioritize_files(source_files, here.entry_points);
        
        # Build CCG
        ccg = self.build_ccg(self.repo_path, self.priority_files);
        
        # Update project node
        here.ccg = ccg;
        
        return ccg;
    }
    
    can prioritize_files(source_files: list, entry_points: list) -> list {
        """Prioritize entry points, then utility modules"""
        priority = [];
        
        # First: entry points
        for entry in entry_points {
            if entry in source_files {
                priority.append(entry);
                source_files.remove(entry);
            }
        }
        
        # Second: files in root directory
        root_files = [f for f in source_files if '/' not in f];
        priority.extend(root_files);
        
        # Third: remaining files
        priority.extend([f for f in source_files if f not in priority]);
        
        return priority;
    }
    
    can build_ccg(repo_path: str, files: list) -> dict {
        """Build Code Context Graph from source files"""
        import:py os;
        
        ccg = {
            "functions": {},
            "classes": {},
            "modules": {},
            "relationships": []
        };
        
        for file_path in files {
            full_path = os.path.join(repo_path, file_path);
            
            if not os.path.exists(full_path) {
                continue;
            }
            
            # Parse file
            ast_data = parse_file(full_path);
            
            if ast_data {
                # Extract functions
                functions = extract_functions(ast_data, file_path);
                for func in functions {
                    ccg["functions"][func["name"]] = func;
                }
                
                # Extract classes
                classes = extract_classes(ast_data, file_path);
                for cls in classes {
                    ccg["classes"][cls["name"]] = cls;
                }
                
                # Track module
                ccg["modules"][file_path] = {
                    "functions": [f["name"] for f in functions],
                    "classes": [c["name"] for c in classes]
                };
            }
        }
        
        # Build relationships
        ccg["relationships"] = self.build_relationships(ccg);
        
        return ccg;
    }
    
    can build_relationships(ccg: dict) -> list {
        """Extract function call relationships"""
        relationships = [];
        
        for func_name, func_data in ccg["functions"].items() {
            for call in func_data.get("calls", []) {
                relationships.append({
                    "type": "calls",
                    "from": func_name,
                    "to": call
                });
            }
        }
        
        for class_name, class_data in ccg["classes"].items() {
            for parent in class_data.get("inherits_from", []) {
                relationships.append({
                    "type": "inherits",
                    "from": class_name,
                    "to": parent
                });
            }
        }
        
        return relationships;
    }
    
    can query_ccg(query: str, ccg: dict) -> dict by llm(
        "You are a code analysis expert. Answer questions about code relationships "
        "based on the Code Context Graph provided. Query: {query}, CCG: {ccg}"
    );
}