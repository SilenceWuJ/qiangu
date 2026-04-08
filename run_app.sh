#!/bin/bash

echo "🚀 千古应用启动器"
echo "======================"

# 应用信息
BUNDLE_ID="com.qiangu.Qiangu"
APP_NAME="千古"

# 检查模拟器是否运行
echo "📱 检查模拟器状态..."
SIMULATOR_STATUS=$(xcrun simctl list devices | grep -c "(Booted)")

if [ "$SIMULATOR_STATUS" -eq 0 ]; then
    echo "❌ 没有运行中的模拟器"
    echo "正在启动iPhone 16模拟器..."
    open -a Simulator --args -CurrentDeviceUDID 10CE29DA-52EA-40E5-967C-A6E62367127F
    sleep 5
fi

# 查找最新编译的应用
echo "🔍 查找应用文件..."
APP_PATH=$(find /Users/xixi/Library/Developer/Xcode/DerivedData -name "Qiangu.app" -type d -path "*/Debug-iphonesimulator/*" 2>/dev/null | head -1)

if [ -z "$APP_PATH" ]; then
    echo "❌ 未找到应用文件，需要先编译"
    echo "正在编译..."
    cd /Users/xixi/inv-agent/Qiangu
    xcodebuild -scheme Qiangu -destination 'platform=iOS Simulator,name=iPhone 16' clean build
    APP_PATH=$(find /Users/xixi/Library/Developer/Xcode/DerivedData -name "Qiangu.app" -type d -path "*/Debug-iphonesimulator/*" 2>/dev/null | head -1)
fi

if [ -n "$APP_PATH" ]; then
    echo "✅ 找到应用: $APP_PATH"
    
    # 检查Info.plist
    if [ -f "$APP_PATH/Info.plist" ]; then
        echo "✅ Info.plist存在"
        BUNDLE_ID_FROM_PLIST=$(plutil -extract CFBundleIdentifier raw "$APP_PATH/Info.plist" 2>/dev/null || echo "")
        if [ -n "$BUNDLE_ID_FROM_PLIST" ]; then
            BUNDLE_ID="$BUNDLE_ID_FROM_PLIST"
        fi
    else
        echo "⚠️  Info.plist不存在，使用默认Bundle ID"
    fi
    
    # 安装应用
    echo "📦 安装应用到模拟器..."
    if xcrun simctl install booted "$APP_PATH" 2>/dev/null; then
        echo "✅ 安装成功"
    else
        echo "⚠️  安装可能失败或应用已存在"
    fi
    
    # 启动应用
    echo "🎯 启动应用..."
    PID=$(xcrun simctl launch booted "$BUNDLE_ID" 2>/dev/null)
    
    if [ -n "$PID" ]; then
        echo "✅ 应用已启动！进程ID: $PID"
        echo ""
        echo "📱 应用信息:"
        echo "   名称: $APP_NAME"
        echo "   Bundle ID: $BUNDLE_ID"
        echo "   路径: $APP_PATH"
        echo ""
        echo "👀 查看模拟器屏幕，应用应该正在运行"
    else
        echo "❌ 启动失败"
        echo "尝试强制启动..."
        xcrun simctl launch --console booted "$BUNDLE_ID"
    fi
else
    echo "❌ 无法找到或编译应用"
    echo "请在Xcode中手动编译和运行"
fi

echo ""
echo "💡 提示:"
echo "   1. 查看模拟器屏幕确认应用运行"
echo "   2. 如需重新编译: 在Xcode中按 Cmd+B"
echo "   3. 如需重新运行: 在Xcode中按 Cmd+R"
echo "   4. 或再次运行此脚本: ./run_app.sh"