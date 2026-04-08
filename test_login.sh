#!/bin/bash

echo "🔧 登录模块测试脚本"
echo "======================"

# 应用信息
APP_PATH="/Users/xixi/Library/Developer/Xcode/DerivedData/Qiangu-fblkhtpxlxkhgqgtxbetghuiwrmj/Build/Products/Debug-iphonesimulator/Qiangu.app"
BUNDLE_ID="com.qiangu.Qiangu"

# 检查应用是否存在
if [ ! -d "$APP_PATH" ]; then
    echo "❌ 应用不存在，需要先编译"
    echo "正在编译..."
    cd /Users/xixi/inv-agent/Qiangu
    xcodebuild -scheme Qiangu -destination 'platform=iOS Simulator,name=iPhone 16' clean build
    APP_PATH="/Users/xixi/Library/Developer/Xcode/DerivedData/Qiangu-fblkhtpxlxkhgqgtxbetghuiwrmj/Build/Products/Debug-iphonesimulator/Qiangu.app"
fi

if [ -d "$APP_PATH" ]; then
    echo "✅ 应用已找到: $APP_PATH"
    
    # 检查模拟器
    echo "📱 检查模拟器..."
    SIMULATOR_STATUS=$(xcrun simctl list devices | grep -c "(Booted)")
    
    if [ "$SIMULATOR_STATUS" -eq 0 ]; then
        echo "启动模拟器..."
        open -a Simulator
        sleep 5
    fi
    
    # 重新安装应用
    echo "🔄 重新安装应用..."
    xcrun simctl install booted "$APP_PATH" 2>/dev/null
    
    # 启动应用
    echo "🚀 启动应用..."
    PID=$(xcrun simctl launch booted "$BUNDLE_ID" 2>/dev/null)
    
    if [ -n "$PID" ]; then
        echo "✅ 应用已启动，进程ID: $PID"
        echo ""
        echo "🎯 测试步骤:"
        echo "   1. 查看模拟器屏幕"
        echo "   2. 您应该看到登录页面"
        echo "   3. 点击 '使用 Apple 登录' 按钮"
        echo "   4. 在模拟器上会自动使用测试登录"
        echo "   5. 或者点击 '测试登录（开发模式）' 按钮"
        echo "   6. 登录成功后应该跳转到Agent列表"
        echo ""
        echo "📝 注意:"
        echo "   - 在模拟器上，Apple登录会自动转为测试登录"
        echo "   - 测试登录会生成随机用户ID"
        echo "   - 登录状态会保存在Keychain中"
        echo "   - 下次启动应用时，如果检测到已登录，会直接进入主界面"
    else
        echo "❌ 启动失败"
    fi
else
    echo "❌ 无法找到应用文件"
fi

echo ""
echo "🔍 调试信息:"
echo "   编译配置: DEBUG模式（启用测试登录按钮）"
echo "   运行环境: iOS模拟器"
echo "   登录方式: Apple登录（模拟器自动转为测试登录）"
echo "   错误处理: 已完善各种错误情况的处理"