# MQTT 訂閱查看器 - ST426/sensors

Write-Host "=== MQTT 訂閱工具 ===" -ForegroundColor Cyan
Write-Host ""

Write-Host "【方法 1】使用線上 MQTT 客戶端（最簡單）" -ForegroundColor Yellow
Write-Host "即將開啟 HiveMQ WebSocket Client..." -ForegroundColor Cyan
Start-Process "http://www.hivemq.com/demos/websocket-client/"

Write-Host ""
Write-Host "在網頁中操作：" -ForegroundColor White
Write-Host "1. 點選 'Connect' 連接到 broker.hivemq.com" -ForegroundColor Gray
Write-Host "2. 在 'Subscriptions' 區域輸入主題: ST426/sensors" -ForegroundColor Green
Write-Host "3. 點選 'Subscribe'" -ForegroundColor Gray
Write-Host "4. 等待 ESP8266 發送資料（每 20 秒一次）" -ForegroundColor Gray
Write-Host ""

Write-Host "【方法 2】使用 MQTT Explorer（推薦）" -ForegroundColor Yellow
Write-Host "即將開啟下載頁面..." -ForegroundColor Cyan
Start-Process "https://mqtt-explorer.com/"

Write-Host ""
Write-Host "安裝後：" -ForegroundColor White
Write-Host "1. 開啟 MQTT Explorer" -ForegroundColor Gray
Write-Host "2. 連接設定：" -ForegroundColor Gray
Write-Host "   Host: broker.hivemq.com" -ForegroundColor Cyan
Write-Host "   Port: 1883" -ForegroundColor Cyan
Write-Host "3. 點選 'CONNECT'" -ForegroundColor Gray
Write-Host "4. 在左側樹狀圖找到 'ST426' → 'sensors'" -ForegroundColor Green
Write-Host ""

Write-Host "【方法 3】使用 PowerShell + Mosquitto（進階）" -ForegroundColor Yellow
Write-Host ""
$mosquitto = "C:\Program Files\mosquitto\mosquitto_sub.exe"

if (Test-Path $mosquitto) {
    Write-Host "✓ 找到 Mosquitto！" -ForegroundColor Green
    Write-Host ""
    Write-Host "執行以下指令開始訂閱：" -ForegroundColor Cyan
    Write-Host "& `"$mosquitto`" -h broker.hivemq.com -t ST426/sensors -v" -ForegroundColor White
    Write-Host ""
    
    $subscribe = Read-Host "是否現在開始訂閱? (Y/N)"
    if ($subscribe -eq 'Y' -or $subscribe -eq 'y') {
        Write-Host ""
        Write-Host "開始監聽 ST426/sensors..." -ForegroundColor Green
        Write-Host "按 Ctrl+C 停止" -ForegroundColor Yellow
        Write-Host ""
        & $mosquitto -h broker.hivemq.com -t "ST426/sensors" -v
    }
} else {
    Write-Host "❌ 未安裝 Mosquitto" -ForegroundColor Red
    Write-Host "請使用方法 1 或 2" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "提示：" -ForegroundColor Cyan
Write-Host "- ESP8266 每 20 秒發送一次資料" -ForegroundColor White
Write-Host "- 訊息格式: {`"Temperature`":19.60,`"Humidity`":38.56,`"TVOC`":127,`"eCO2`":400}" -ForegroundColor Gray
Write-Host "- 主題: ST426/sensors" -ForegroundColor Green
Write-Host ""

Write-Host "按任意鍵退出..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
