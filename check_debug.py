with open("lib/data/source/giga_viewer_source.dart", encoding="utf-8") as f:
    content = f.read()

# Count debugResults occurrences
count = content.count("debugResults")
print(f"debugResults occurrences: {count}")

# Check if assignments are present
if "debugResults[site.publisher.displayName]" in content:
    print("assignments ARE present")
else:
    print("assignments ARE MISSING!")
    # Find the _log calls and add debugResults assignments
    lines = content.split("\n")
    changes = 0
    for i, line in enumerate(lines):
        stripped = line.strip()
        if stripped.startswith('_log("[GigaViewer] Fetching'):
            indent = line[:len(line) - len(line.lstrip())]
            lines[i] = indent + 'GigaViewerSource.debugResults[site.publisher.displayName] = "fetching...";'
            lines.insert(i+1, line)
            changes += 1
            print(f"Added at line {i+1}")
            break
    
    if changes == 0:
        print("WARNING: No _log calls found!")
    
    content = "\n".join(lines)
    with open("lib/data/source/giga_viewer_source.dart", "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Made {changes} changes")
