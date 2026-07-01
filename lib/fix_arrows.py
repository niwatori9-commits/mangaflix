path = r"C:\Users\JUKK\Documents\Codex\2026-06-27\flutter-mvp-mvp-flutter-rss-cloud-2\manga_kuru\lib\ui\widgets\today_updates_section.dart"
with open(path, "r", encoding="utf-8") as f:
    lines = f.readlines()

# Find lines to modify
# 1. Add state variables after ScrollController
# 2. Add initState before dispose
# 3. Replace SizedBox child with Stack + arrows

new_lines = []
for i, line in enumerate(lines):
    # 1. After ScrollController, add arrow state vars
    if "final ScrollController _scrollController = ScrollController();" in line:
        new_lines.append(line)
        new_lines.append("  bool _showLeftArrow = false;\n")
        new_lines.append("  bool _showRightArrow = false;\n")
        continue

    # 2. Before dispose method, add initState and _onScroll
    if "@override\n  void dispose()" in lines[i] + lines[i+1] if i+1 < len(lines) else "":
        # Add initState and _onScroll
        new_lines.append("  @override\n")
        new_lines.append("  void initState() {\n")
        new_lines.append("    super.initState();\n")
        new_lines.append("    _scrollController.addListener(_onScroll);\n")
        new_lines.append("    WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());\n")
        new_lines.append("  }\n\n")
        new_lines.append("  void _onScroll() {\n")
        new_lines.append("    if (!_scrollController.hasClients) return;\n")
        new_lines.append("    setState(() {\n")
        new_lines.append("      _showLeftArrow = _scrollController.offset > 0;\n")
        new_lines.append("      _showRightArrow = _scrollController.offset < _scrollController.position.maxScrollExtent;\n")
        new_lines.append("    });\n")
        new_lines.append("  }\n\n")

    # 3. Replace SizedBox child wrapping with Stack
    # The SizedBox starts at line with "SizedBox("
    # We need to detect when we enter the SizedBox and rewrite its contents

    new_lines.append(line)

# Write back
with open(path, "w", encoding="utf-8") as f:
    f.writelines(new_lines)
print("Phase 1 done")
