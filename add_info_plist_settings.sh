#!/bin/bash

# 这个脚本用于在构建后添加必要的Info.plist权限设置
# 由于Xcode自动生成Info.plist，我们需要在构建阶段添加权限描述

echo "添加Info.plist权限配置..."

# 创建Info.plist附加内容
INFO_PLIST_ADDITIONS=$(cat << 'EOF'
<key>NSMicrophoneUsageDescription</key>
<string>需要麦克风权限用于语音输入</string>
<key>NSSpeechRecognitionUsageDescription</key>
<string>需要语音识别权限用于语音转文字</string>
EOF
)

echo "$INFO_PLIST_ADDITIONS" > /tmp/info_plist_additions.txt
echo "权限配置已保存到临时文件"