#!/bin/bash

echo "🔍 登录调试脚本"
echo "======================"

# 停止当前应用
echo "停止当前应用..."
xcrun simctl terminate booted com.qiangu.Qiangu 2>/dev/null

# 重新编译
echo "重新编译应用..."
cd /Users/xixi/inv-agent/Qiangu
xcodebuild -scheme Qiangu -destination 'platform=iOS Simulator,name=iPhone 16' clean build

# 重新安装
APP_PATH="/Users/xixi/Library/Developer/Xcode/DerivedData/Qiangu-fblkhtpxlxkhgqgtxbetghuiwrmj/Build/Products/Debug-iphonesimulator/Qiangu.app"
echo "重新安装应用..."
xcrun simctl install booted "$APP_PATH"

# 启动应用并捕获日志
echo "启动应用并捕获日志..."
echo "=========================================="
echo "应用日志输出:"
echo "=========================================="

# 启动应用
xcrun simctl launch --console booted com.qiangu.Qiangu 2>&1 | tee /tmp/qiangu_log.txt &

# 等待应用启动
sleep 3

echo ""
echo "=========================================="
echo "调试信息:"
echo "=========================================="
echo "1. 应用已启动，请查看模拟器屏幕"
echo "2. 点击 '测试登录（开发模式）' 按钮"
echo "3. 观察控制台输出（上面应该显示了）"
echo "4. 等待0.5秒后，应该跳转到Agent列表"
echo ""
echo "如果仍然有问题，请检查:"
echo "1. ContentView中的showLogin状态"
echo "2. LoginView中的isLoggedIn绑定"
echo "3. 延迟执行的代码是否正确执行"