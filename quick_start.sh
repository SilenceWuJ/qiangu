#!/bin/bash

echo "🚀 千古应用快速启动器"
echo "======================"

# 应用信息
APP_NAME="千古"
BUNDLE_ID="com.qiangu.Qiangu"
SIMULATOR_ID="10CE29DA-52EA-40E5-967C-A6E62367127F"  # iPhone 16 Plus
APP_PATH="/Users/xixi/Library/Developer/Xcode/DerivedData/Qiangu-fblkhtpxlxkhgqgtxbetghuiwrmj/Build/Products/Debug-iphonesimulator/Qiangu.app"

# 检查应用文件
if [ ! -d "$APP_PATH" ]; then
    echo "❌ 应用文件不存在，需要先编译"
    echo "正在编译..."
    cd /Users/xixi/inv-agent/Qiangu
    xcodebuild -scheme Qiangu -destination 'platform=iOS Simulator,name=iPhone 16' clean build
    APP_PATH="/Users/xixi/Library/Developer/Xcode/DerivedData/Qiangu-fblkhtpxlxkhgqgtxbetghuiwrmj/Build/Products/Debug-iphonesimulator/Qiangu.app"
    
    if [ ! -d "$APP_PATH" ]; then
        echo "❌ 编译失败，请检查错误信息"
        exit 1
    fi
fi

echo "✅ 找到应用文件: $APP_PATH"

# 检查模拟器状态
echo "📱 检查模拟器..."
SIMULATOR_STATUS=$(xcrun simctl list devices | grep "$SIMULATOR_ID" | grep -c "(Booted)")

if [ "$SIMULATOR_STATUS" -eq 0 ]; then
    echo "启动模拟器..."
    xcrun simctl boot "$SIMULATOR_ID"
    sleep 3  # 等待模拟器启动
fi

# 停止当前运行的应用
echo "停止当前应用..."
xcrun simctl terminate booted "$BUNDLE_ID" 2>/dev/null

# 安装应用
echo "📦 安装应用到模拟器..."
xcrun simctl install booted "$APP_PATH"

# 启动应用
echo "🎯 启动应用..."
PID=$(xcrun simctl launch booted "$BUNDLE_ID")

if [ -n "$PID" ]; then
    echo "✅ 应用已启动！进程ID: $PID"
    echo ""
    echo "📱 应用信息:"
    echo "   名称: $APP_NAME"
    echo "   Bundle ID: $BUNDLE_ID"
    echo "   模拟器: iPhone 16 Plus"
    echo ""
    echo "👀 请查看模拟器屏幕，应用应该正在运行"
    echo ""
    echo "🎯 测试步骤:"
    echo "   1. 点击'测试登录（开发模式）'按钮"
    echo "   2. 登录成功后进入Agent列表"
    echo "   3. 选择任意Agent进入聊天"
    echo "   4. 测试返回按钮功能"
else
    echo "❌ 启动失败"
    echo "尝试打开模拟器界面..."
    open -a Simulator
fi

echo ""
echo "💡 快捷命令:"
echo "   重新启动: ./quick_start.sh"
echo "   查看日志: xcrun simctl spawn booted log stream --predicate 'process == \"Qiangu\"'"
echo "   停止应用: xcrun simctl terminate booted $BUNDLE_ID"
echo "   卸载应用: xcrun simctl uninstall booted $BUNDLE_ID"