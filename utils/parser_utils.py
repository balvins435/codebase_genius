"""
Tree-sitter parsing utilities
"""

from tree_sitter import Language, Parser
import tree_sitter_python as tspython

# Initialize parser
PY_LANGUAGE = Language(tspython.language())
parser = Parser(PY_LANGUAGE)

def parse_file(file_path: str):
    """Parse source file using Tree-sitter"""
    try:
        with open(file_path, 'rb') as f:
            code = f.read()
        
        tree = parser.parse(code)
        return tree.root_node
    except Exception as e:
        print(f"Error parsing {file_path}: {e}")
        return None

def extract_functions(node, file_path: str) -> list:
    """Extract function definitions"""
    functions = []
    
    def traverse(node):
        if node.type == 'function_definition':
            func_name = None
            params = []
            docstring = ""
            
            for child in node.children:
                if child.type == 'identifier':
                    func_name = child.text.decode('utf8')
                elif child.type == 'parameters':
                    params = [p.text.decode('utf8') for p in child.children 
                             if p.type == 'identifier']
                elif child.type == 'block':
                    # Try to extract docstring
                    if child.children and child.children[0].type == 'expression_statement':
                        first_stmt = child.children[0]
                        if first_stmt.children and first_stmt.children[0].type == 'string':
                            docstring = first_stmt.children[0].text.decode('utf8')
            
            if func_name:
                functions.append({
                    'name': func_name,
                    'file_path': file_path,
                    'line_number': node.start_point[0],
                    'parameters': params,
                    'docstring': docstring.strip('"\''),
                    'calls': []  # To be filled by call analysis
                })
        
        for child in node.children:
            traverse(child)
    
    if node:
        traverse(node)
    
    return functions

def extract_classes(node, file_path: str) -> list:
    """Extract class definitions"""
    classes = []
    
    def traverse(node):
        if node.type == 'class_definition':
            class_name = None
            methods = []
            bases = []
            
            for child in node.children:
                if child.type == 'identifier':
                    class_name = child.text.decode('utf8')
                elif child.type == 'argument_list':
                    bases = [b.text.decode('utf8') for b in child.children 
                            if b.type == 'identifier']
                elif child.type == 'block':
                    # Extract methods
                    methods = extract_functions(child, file_path)
            
            if class_name:
                classes.append({
                    'name': class_name,
                    'file_path': file_path,
                    'line_number': node.start_point[0],
                    'methods': [m['name'] for m in methods],
                    'inherits_from': bases,
                    'attributes': []
                })
        
        for child in node.children:
            traverse(child)
    
    if node:
        traverse(node)
    
    return classes