#!/bin/bash

missing_tools=$(mise ls -c -m)

if [ -z "$missing_tools" ]; then
    echo "No missing tools found"
    exit 0
fi

echo "Found missing tools:"
echo "$missing_tools"
echo "---"

# Parse and install each missing tool
echo "$missing_tools" | while IFS= read -r line; do
    if [ -n "$line" ]; then
        # Parse the line to extract tool name and version
        tool_name=$(echo "$line" | awk '{print $1}')
        version=$(echo "$line" | awk '{print $2}')
        
        # Skip if we couldn't parse properly
        if [ -z "$tool_name" ] || [ -z "$version" ]; then
            echo "⚠ Could not parse line: $line"
            continue
        fi
        
        tool_spec="$tool_name@$version"
        echo "Installing: $tool_spec"
        
        if mise install "$tool_spec"; then
            echo "✓ $tool_spec installed successfully"
        else
            echo "✗ Failed to install $tool_spec" >&2
        fi
        echo
    fi
done

echo "Installation process complete"
