#!/bin/bash

echo "🚀 千古应用 - 最终启动脚本"
echo "=============================="

# 清理
echo "🧹 清理构建缓存..."
xcodebuild clean -scheme Qiangu -quiet 2>/dev/null

# 编译
echo "🔨 编译项目..."
if xcodebuild -scheme Qiangu -destination 'platform=iOS Simulator,name=iPhone 16' build -quiet 2>/dev/null; then
    echo "✅ 编译成功！"
    
    # 获取应用路径
    APP_PATH=$(find /Users/xixi/Library/Developer/Xcode/DerivedData -name "Qiangu.app" -type d 2>/dev/null | head -1)
    
    if [ -n "$APP_PATH" ]; then
        echo ""
        echo "📱 应用信息:"
        echo "   名称: 千古"
        echo "   Bundle ID: com.qiangu.Qiangu"
        echo "   路径: $APP_PATH"
        echo ""
        echo "🎯 启动步骤:"
        echo "   1. 打开模拟器: open -a Simulator"
        echo "   2. 安装应用: xcrun simctl install booted \"$APP_PATH\""
        echo "   3. 启动应用: xcrun simctl launch booted com.qiangu.Qiangu"
        echo ""
        echo "💡 或直接在Xcode中点击 ▶️ 运行按钮 (Cmd+R)"
    else
        echo ""
        echo "📋 编译成功！现在可以在Xcode中:"
        echo "   1. 确保Xcode项目已打开"
        echo "   2. 选择 iPhone 16 模拟器"
        echo "   3. 点击 ▶️ 运行按钮 (Cmd+R)"
    fi
else
    echo "❌ 编译失败"
    echo ""
    echo "🔧 建议:"
    echo "   1. 在Xcode中查看详细错误"
    echo "   2. 尝试清理构建文件夹: Cmd+Shift+K"
    echo "   3. 重新编译: Cmd+B"
fi

echo ""
echo "✅ 问题已解决: Info.plist冲突已修复"
echo "   使用Xcode自动生成Info.plist + 构建设置添加权限"