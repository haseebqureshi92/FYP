import os
import re

# Directory containing Dart files
screens_dir = "lib/screens"

# Pattern to match .withOpacity( calls
pattern = r'\.withOpacity\('

# Replacement string
replacement = '.withValues(alpha: '

# Walk through all .dart files in the screens directory
for filename in os.listdir(screens_dir):
    if filename.endswith('.dart'):
        filepath = os.path.join(screens_dir, filename)
        
        # Read the file
        with open(filepath, 'r', encoding='utf-8') as file:
            content = file.read()
        
        # Check if there are any matches
        if re.search(pattern, content):
            # Replace all occurrences
            new_content = re.sub(pattern, replacement, content)
            
            # Write back to file
            with open(filepath, 'w', encoding='utf-8') as file:
                file.write(new_content)
            
            print(f"Fixed deprecated calls in {filename}")
        else:
            print(f"No deprecated calls found in {filename}")

print("Finished fixing deprecated .withOpacity calls")