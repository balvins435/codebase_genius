"""
DocGenie Agent
Generates comprehensive markdown documentation
"""

import:py from utils.diagram_utils { generate_class_diagram, generate_call_graph }
import:py os;

walker DocGenie {
    has output_dir: str = "./outputs";
    
    can generate_documentation with CodebaseProject entry {
        print("[DocGenie] Generating documentation");
        
        # Collect all data
        repo_name = here.repo_name;
        readme_summary = here.readme_summary;
        file_tree = here.file_tree;
        ccg = here.ccg;
        
        # Generate sections
        markdown = self.build_documentation(
            repo_name, readme_summary, file_tree, ccg
        );
        
        # Save to file
        output_path = self.save_documentation(repo_name, markdown);
        
        here.documentation = markdown;
        
        return {
            "documentation": markdown,
            "output_path": output_path
        };
    }
    
    can build_documentation(
        repo_name: str,
        readme_summary: str,
        file_tree: dict,
        ccg: dict
    ) -> str {
        """Build complete markdown document"""
        
        sections = [];
        
        # Title and Overview
        sections.append(f"# {repo_name} Documentation\n");
        sections.append(f"## Overview\n\n{readme_summary}\n");
        
        # Project Structure
        sections.append(self.generate_structure_section(file_tree));
        
        # API Reference
        sections.append(self.generate_api_section(ccg));
        
        # Class Diagrams
        sections.append(self.generate_diagram_section(ccg));
        
        # Installation and Usage
        sections.append(self.generate_usage_section());
        
        return "\n\n".join(sections);
    }
    
    can generate_structure_section(file_tree: dict) -> str {
        """Generate project structure section"""
        section = "## Project Structure\n\n";
        section += "```\n";
        
        # Create tree visualization
        for file in file_tree.get("files", [])[:20] {  # Limit to first 20
            section += f"{file}\n";
        }
        
        total = len(file_tree.get("files", []));
        if total > 20 {
            section += f"... and {total - 20} more files\n";
        }
        
        section += "```\n";
        return section;
    }
    
    can generate_api_section(ccg: dict) -> str {
        """Generate API reference section"""
        section = "## API Reference\n\n";
        
        # Functions
        if ccg.get("functions") {
            section += "### Functions\n\n";
            
            for func_name, func_data in ccg["functions"].items() {
                section += f"#### `{func_name}`\n\n";
                section += f"**File:** `{func_data.get('file_path', 'unknown')}`\n\n";
                
                params = func_data.get("parameters", []);
                if params {
                    section += f"**Parameters:** {', '.join(params)}\n\n";
                }
                
                docstring = func_data.get("docstring", "");
                if docstring {
                    section += f"{docstring}\n\n";
                }
            }
        }
        
        # Classes
        if ccg.get("classes") {
            section += "### Classes\n\n";
            
            for class_name, class_data in ccg["classes"].items() {
                section += f"#### `{class_name}`\n\n";
                section += f"**File:** `{class_data.get('file_path', 'unknown')}`\n\n";
                
                inherits = class_data.get("inherits_from", []);
                if inherits {
                    section += f"**Inherits:** {', '.join(inherits)}\n\n";
                }
                
                methods = class_data.get("methods", []);
                if methods {
                    section += f"**Methods:** {', '.join(methods)}\n\n";
                }
            }
        }
        
        return section;
    }
    
    can generate_diagram_section(ccg: dict) -> str {
        """Generate diagram section with Mermaid"""
        section = "## Architecture Diagrams\n\n";
        
        # Class diagram
        if ccg.get("classes") {
            class_diagram = generate_class_diagram(ccg);
            section += "### Class Diagram\n\n";
            section += "```mermaid\n";
            section += class_diagram;
            section += "\n```\n\n";
        }
        
        # Call graph (simplified)
        if ccg.get("relationships") {
            call_graph = generate_call_graph(ccg);
            section += "### Function Call Graph\n\n";
            section += "```mermaid\n";
            section += call_graph;
            section += "\n```\n\n";
        }
        
        return section;
    }
    
    can generate_usage_section() -> str {
        """Generate installation and usage section"""
        section = "## Installation\n\n";
        section += "```bash\n";
        section += "# Clone the repository\n";
        section += "git clone <repository-url>\n";
        section += "cd <repository-name>\n\n";
        section += "# Install dependencies\n";
        section += "pip install -r requirements.txt\n";
        section += "```\n\n";
        
        section += "## Usage\n\n";
        section += "Refer to the README for detailed usage instructions.\n";
        
        return section;
    }
    
    can save_documentation(repo_name: str, markdown: str) -> str {
        """Save documentation to file"""
        import:py os;
        
        # Create output directory
        output_dir = os.path.join(self.output_dir, repo_name);
        os.makedirs(output_dir, exist_ok=True);
        
        # Save markdown file
        output_path = os.path.join(output_dir, "documentation.md");
        
        with open(output_path, 'w') as f {
            f.write(markdown);
        }
        
        print(f"[DocGenie] Documentation saved to: {output_path}");
        return output_path;
    }
}