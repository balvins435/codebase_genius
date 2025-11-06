"""
Diagram generation utilities using Mermaid
"""

def generate_class_diagram(ccg: dict) -> str:
    """Generate Mermaid class diagram"""
    diagram = "classDiagram\n"
    
    classes = ccg.get("classes", {})
    
    for class_name, class_data in classes.items():
        # Add class with methods
        methods = class_data.get("methods", [])
        if methods:
            for method in methods[:5]:  # Limit to 5 methods
                diagram += f"    class {class_name} {{\n"
                diagram += f"        +{method}()\n"
                diagram += f"    }}\n"
        else:
            diagram += f"    class {class_name}\n"
        
        # Add inheritance relationships
        for parent in class_data.get("inherits_from", []):
            if parent in classes:
                diagram += f"    {parent} <|-- {class_name}\n"
    
    return diagram

def generate_call_graph(ccg: dict) -> str:
    """Generate simplified Mermaid flowchart for function calls"""
    diagram = "graph TD\n"
    
    relationships = ccg.get("relationships", [])
    functions = ccg.get("functions", {})
    
    # Limit to top-level relationships
    added = set()
    count = 0
    
    for rel in relationships:
        if count >= 20:  # Limit complexity
            break
            
        if rel["type"] == "calls":
            from_func = rel["from"]
            to_func = rel["to"]
            
            # Only include if both functions exist in CCG
            if from_func in functions and to_func in functions:
                edge = f"{from_func} --> {to_func}"
                if edge not in added:
                    diagram += f"    {edge}\n"
                    added.add(edge)
                    count += 1
    
    return diagram