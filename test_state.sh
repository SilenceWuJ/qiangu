#!/bin/bash

echo "🔍 状态管理测试"
echo "======================"

# 重新编译
echo "重新编译应用..."
cd /Users/xixi/inv-agent/Qiangu
xcodebuild -scheme Qiangu -destination 'platform=iOS Simulator,name=iPhone 16' clean build

# 重新安装
APP_PATH="/Users/xixi/Library/Developer/Xcode/DerivedData/Qiangu-fblkhtpxlxkhgqgtxbetghuiwrmj/Build/Products/Debug-iphonesimulator/Qiangu.app"
echo "重新安装应用..."
xcrun simctl install booted "$APP_PATH"

# 启动应用
echo "启动应用..."
xcrun simctl launch booted com.qiangu.Qiangu

echo ""
echo "✅ 应用已启动"
echo ""
echo "📋 测试步骤:"
echo "   1. 查看模拟器，应该显示登录页面"
echo "   2. 点击'测试登录（开发模式）'按钮"
echo "   3. 应该立即跳转到Agent列表页面"
echo ""
echo "🔧 新系统特点:"
echo "   - 使用AppState环境对象管理全局状态"
echo "   - 登录状态自动保存到Keychain"
echo "   - 应用重启后自动恢复登录状态"
echo "   - 状态更新自动触发UI刷新"