#!/usr/bin/env python3
"""
修复Xcode项目文件，确保Info.plist不在Copy Bundle Resources中
"""

import re
import sys

def fix_project_file(file_path):
    with open(file_path, 'r') as f:
        content = f.read()
    
    # 查找Resources构建阶段
    pattern = r'(4E9A5A372F84B5E800841CAC /\* Resources \*/ = \{[\s\S]*?files = \([\s\S]*?\);[\s\S]*?\};)'
    
    def replace_resources(match):
        resources_section = match.group(0)
        # 确保files数组是空的
        if 'Info.plist' in resources_section:
            # 移除Info.plist引用
            resources_section = re.sub(r'files = \(\s*[^)]*Info\.plist[^)]*\s*\);', 'files = (\n\t\t\t);', resources_section)
        return resources_section
    
    new_content = re.sub(pattern, replace_resources, content)
    
    if new_content != content:
        with open(file_path, 'w') as f:
            f.write(new_content)
        print("✅ 已修复项目文件")
        return True
    else:
        print("✅ 项目文件无需修复")
        return False

if __name__ == "__main__":
    project_file = "/Users/xixi/inv-agent/Qiangu/Qiangu.xcodeproj/project.pbxproj"
    fix_project_file(project_file)