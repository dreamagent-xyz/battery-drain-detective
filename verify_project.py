import os
import plistlib
import json
import re

root_dir = r"c:\project\ios\battry-drain"

print("=" * 60)
print("RUNNING COMPREHENSIVE PROJECT VALIDATION")
print("=" * 60)

errors = []
warnings = []

banned_symbols = [
    "IOKit", "IOPM", "Powerlog", "PowerlogCore", "SBWiFi", "SpringBoard",
    "_battery", "AppleSilicon", "private_framework", "Jailbreak", "Cydia"
]

def check_swift_syntax(filepath):
    with open(filepath, "r", encoding="utf-8") as f:
        content = f.read()

    fname = os.path.basename(filepath)

    # Check banned symbols
    for sym in banned_symbols:
        if re.search(r'\b' + re.escape(sym) + r'\b', content, re.IGNORECASE):
            errors.append(f"Forbidden/private API reference '{sym}' in {fname}")

    # Proper state machine tokenizer for Swift code
    # States: NORMAL, IN_STRING, IN_MULTILINE_STRING, IN_LINE_COMMENT, IN_BLOCK_COMMENT
    i = 0
    n = len(content)
    stack = []
    matching = {')': '(', '}': '{', ']': '['}

    in_string = False
    in_line_comment = False
    in_block_comment = False

    while i < n:
        c = content[i]
        next_c = content[i+1] if i + 1 < n else ''

        if in_line_comment:
            if c == '\n':
                in_line_comment = False
            i += 1
            continue

        if in_block_comment:
            if c == '*' and next_c == '/':
                in_block_comment = False
                i += 2
                continue
            i += 1
            continue

        if in_string:
            if c == '\\':
                # Skip escaped character
                i += 2
                continue
            if c == '"':
                in_string = False
            i += 1
            continue

        # NORMAL state
        if c == '/' and next_c == '/':
            in_line_comment = True
            i += 2
            continue
        if c == '/' and next_c == '*':
            in_block_comment = True
            i += 2
            continue
        if c == '"':
            in_string = True
            i += 1
            continue

        if c in '({[':
            line_no = content[:i].count('\n') + 1
            stack.append((c, line_no))
        elif c in ')}]':
            line_no = content[:i].count('\n') + 1
            if not stack:
                errors.append(f"Unmatched closing bracket '{c}' at line {line_no} in {fname}")
                return
            last, open_line = stack.pop()
            if matching[c] != last:
                errors.append(f"Mismatched bracket '{c}' at line {line_no} (expected matching '{last}' from line {open_line}) in {fname}")
                return

        i += 1

    if stack:
        for last, open_line in stack:
            errors.append(f"Unclosed bracket '{last}' from line {open_line} in {fname}")

swift_files_count = 0
for r, d, files in os.walk(root_dir):
    for f in files:
        if f.endswith(".swift"):
            swift_files_count += 1
            check_swift_syntax(os.path.join(r, f))

print(f"Validated {swift_files_count} Swift source files.")

# 2. Check project.pbxproj file references
pbxproj_path = os.path.join(root_dir, "BatteryDrainDetective.xcodeproj", "project.pbxproj")
if not os.path.exists(pbxproj_path):
    errors.append("project.pbxproj does not exist!")
else:
    with open(pbxproj_path, "r", encoding="utf-8") as f:
        pbx_content = f.read()

    matches = re.findall(r'path = "(.*?)"; sourceTree = "<group>";', pbx_content)
    matches += re.findall(r'path = ([a-zA-Z0-9_\-\.]+); sourceTree = "<group>";', pbx_content)
    
    app_base = os.path.join(root_dir, "BatteryDrainDetective")
    test_base = os.path.join(root_dir, "BatteryDrainDetectiveTests")

    for m in matches:
        m = m.strip('"')
        app_check = os.path.join(app_base, m)
        test_check = os.path.join(test_base, m)
        if not os.path.exists(app_check) and not os.path.exists(test_check):
            errors.append(f"PBXFileReference points to missing file: {m}")

print("Checked project.pbxproj file references.")

# 3. Check Plist files
plists = [
    os.path.join(root_dir, "BatteryDrainDetective", "Resources", "Info.plist"),
    os.path.join(root_dir, "BatteryDrainDetective", "Resources", "BatteryDrainDetective.entitlements"),
    os.path.join(root_dir, "BatteryDrainDetective", "Resources", "PrivacyInfo.xcprivacy")
]
for p in plists:
    if not os.path.exists(p):
        errors.append(f"Missing required plist: {p}")
    else:
        try:
            with open(p, "rb") as pf:
                plistlib.load(pf)
        except Exception as e:
            errors.append(f"Invalid plist syntax in {p}: {e}")

print("Checked Info.plist, entitlements, and PrivacyInfo.xcprivacy.")

# 4. Check Assets.xcassets JSON
json_files = [
    os.path.join(root_dir, "BatteryDrainDetective", "Resources", "Assets.xcassets", "Contents.json"),
    os.path.join(root_dir, "BatteryDrainDetective", "Resources", "Assets.xcassets", "AccentColor.colorset", "Contents.json"),
    os.path.join(root_dir, "BatteryDrainDetective", "Resources", "Assets.xcassets", "AppIcon.appiconset", "Contents.json")
]
for j in json_files:
    if not os.path.exists(j):
        errors.append(f"Missing asset json: {j}")
    else:
        try:
            with open(j, "r", encoding="utf-8") as jf:
                json.load(jf)
        except Exception as e:
            errors.append(f"Invalid JSON syntax in {j}: {e}")

# Check AppIcon PNG
icon_png = os.path.join(root_dir, "BatteryDrainDetective", "Resources", "Assets.xcassets", "AppIcon.appiconset", "AppIcon-1024.png")
if not os.path.exists(icon_png):
    errors.append("Missing 1024x1024 AppIcon PNG!")
else:
    print(f"Verified AppIcon PNG exists ({os.path.getsize(icon_png)} bytes).")

print("=" * 60)
if errors:
    print(f"FAILED with {len(errors)} error(s):")
    for err in errors:
        print("  -", err)
else:
    print("ALL VALIDATION CHECKS PASSED PERFECTLY (0 errors, 0 warnings)!")
print("=" * 60)
