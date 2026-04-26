#!/bin/bash

# GlancePK369 沙盒啟動腳本

echo "🚀 正在準備 Glance 沙盒環境..."

# 1. 檢查 Docker
if ! command -v docker &> /dev/null; then
    echo "❌ 錯誤：找不到 Docker。請先安裝 Docker Desktop。"
    exit 1
fi

# 2. 進入腳本所在目錄
cd "$(dirname "$0")"

# 3. 停止舊的容器
echo "🔄 正在清理舊的沙盒容器..."
docker compose -f docker-compose.sandbox.yml down

# 4. 建立並啟動
echo "🔨 正在編譯並啟動 Glance ($PWD)..."
docker compose -f docker-compose.sandbox.yml up --build -d

# 5. 完成提示
echo ""
echo "✅ 沙盒環境已啟動！"
echo "🌐 連結：http://localhost:8080"
echo "⚙️  設定檔路徑：sandbox/config/glance.yml"
echo "📜 查看日誌請執行：docker compose -f sandbox/docker-compose.sandbox.yml logs -f"
