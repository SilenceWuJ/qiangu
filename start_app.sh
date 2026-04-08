#!/bin/bash

echo "🚀 千古应用启动助手"
echo "======================"

# 检查Xcode是否安装
if ! command -v xcodebuild &> /dev/null; then
    echo "❌ Xcode未安装或未在PATH中"
    echo "请先安装Xcode: https://apps.apple.com/us/app/xcode/id497799835"
    exit 1
fi

echo "✅ Xcode已安装"

# 清理之前的构建
echo "🧹 清理构建缓存..."
xcodebuild clean -scheme Qiangu -quiet

# 编译项目
echo "🔨 编译项目..."
if xcodebuild -scheme Qiangu -destination 'platform=iOS Simulator,name=iPhone 16' build -quiet; then
    echo "✅ 编译成功！"
    
    # 获取应用路径
    APP_PATH=$(find /Users/xixi/Library/Developer/Xcode/DerivedData -name "Qiangu.app" -type d | head -1)
    
    if [ -n "$APP_PATH" ]; then
        echo "📱 应用路径: $APP_PATH"
        echo ""
        echo "🎯 下一步操作:"
        echo "1. 打开模拟器: open -a Simulator"
        echo "2. 安装应用: xcrun simctl install booted \"$APP_PATH\""
        echo "3. 启动应用: xcrun simctl launch booted com.qiangu.Qiangu"
        echo ""
        echo "📋 或直接在Xcode中点击 ▶️ 运行按钮"
    else
        echo "⚠️  未找到应用文件，但编译成功"
        echo "建议在Xcode中直接运行"
    fi
else
    echo "❌ 编译失败"
    echo "请在Xcode中查看详细错误信息"
fi

echo ""
echo "💡 提示: 最简单的方法是直接在Xcode中点击运行按钮 ▶️"