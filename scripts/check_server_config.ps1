# ========================================
# 伺服器設定自動檢測工具
# ========================================

Write-Host "=== AIoT 伺服器設定檢測工具 ===" -ForegroundColor Cyan
Write-Host ""

# 1. 檢測本機 IP 位址
Write-Host "【1】檢測本機 IP 位址" -ForegroundColor Yellow
Write-Host "─────────────────────────────" -ForegroundColor Gray

$ipAddress = Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -like "192.168.*" -or $_.IPAddress -like "10.*" } | Select-Object -First 1

if ($ipAddress) {
    $ip = $ipAddress.IPAddress
    Write-Host "✓ 找到本機 IP: $ip" -ForegroundColor Green
} else {
    Write-Host "⚠ 無法自動偵測 IP，請手動執行 ipconfig 查看" -ForegroundColor Yellow
    $ip = Read-Host "請輸入你的 IP 位址"
}

Write-Host ""

# 2. 檢測 XAMPP Apache 狀態
Write-Host "【2】檢測 XAMPP Apache 狀態" -ForegroundColor Yellow
Write-Host "─────────────────────────────" -ForegroundColor Gray

$apacheProcess = Get-Process httpd -ErrorAction SilentlyContinue

if ($apacheProcess) {
    Write-Host "✓ Apache 正在運行" -ForegroundColor Green
} else {
    Write-Host "❌ Apache 未運行" -ForegroundColor Red
    Write-Host "請開啟 XAMPP Control Panel 並啟動 Apache" -ForegroundColor Yellow
}

Write-Host ""

# 3. 檢測 MySQL 狀態
Write-Host "【3】檢測 MySQL 狀態" -ForegroundColor Yellow
Write-Host "─────────────────────────────" -ForegroundColor Gray

$mysqlProcess = Get-Process mysqld -ErrorAction SilentlyContinue

if ($mysqlProcess) {
    Write-Host "✓ MySQL 正在運行" -ForegroundColor Green
} else {
    Write-Host "❌ MySQL 未運行" -ForegroundColor Red
    Write-Host "請開啟 XAMPP Control Panel 並啟動 MySQL" -ForegroundColor Yellow
}

Write-Host ""

# 4. 檢查 WebServer 資料夾
Write-Host "【4】檢查 WebServer 資料夾" -ForegroundColor Yellow
Write-Host "─────────────────────────────" -ForegroundColor Gray

$webServerSource = Join-Path $PSScriptRoot "WebServer"
$webServerDest = "C:\xampp\htdocs\WebServer"

if (Test-Path $webServerSource) {
    Write-Host "✓ 找到 WebServer 資料夾: $webServerSource" -ForegroundColor Green
    
    if (Test-Path $webServerDest) {
        Write-Host "✓ WebServer 已經複製到 htdocs" -ForegroundColor Green
    } else {
        Write-Host "❌ WebServer 尚未複製到 htdocs" -ForegroundColor Red
        $copy = Read-Host "是否要自動複製? (Y/N)"
        if ($copy -eq 'Y' -or $copy -eq 'y') {
            try {
                Copy-Item -Path $webServerSource -Destination "C:\xampp\htdocs\" -Recurse -Force
                Write-Host "✓ 複製完成！" -ForegroundColor Green
            } catch {
                Write-Host "❌ 複製失敗: $($_.Exception.Message)" -ForegroundColor Red
            }
        }
    }
} else {
    Write-Host "❌ 找不到 WebServer 資料夾" -ForegroundColor Red
}

Write-Host ""

# 5. 產生 Arduino 設定
Write-Host "【5】Arduino 程式設定" -ForegroundColor Yellow
Write-Host "─────────────────────────────" -ForegroundColor Gray

$serverUrl = "http://$ip/WebServer/upload_data.php"

Write-Host ""
Write-Host "請將以下設定複製到 Arduino 程式第 19 行：" -ForegroundColor Cyan
Write-Host ""
Write-Host "String serverName = `"$serverUrl`";" -ForegroundColor Green
Write-Host ""

# 複製到剪貼簿
$arduinoLine = "String serverName = `"$serverUrl`";"
Set-Clipboard -Value $arduinoLine
Write-Host "✓ 已自動複製到剪貼簿！直接貼上即可" -ForegroundColor Green

Write-Host ""

# 6. WiFi 設定提醒
Write-Host "【6】WiFi 設定檢查" -ForegroundColor Yellow
Write-Host "─────────────────────────────" -ForegroundColor Gray
Write-Host ""
Write-Host "請確認 Arduino 程式第 16-17 行的 WiFi 設定：" -ForegroundColor Cyan
Write-Host ""
Write-Host "const char* ssid = `"Yi`";            // WiFi 名稱" -ForegroundColor White
Write-Host "const char* password = `"3023230232`"; // WiFi 密碼" -ForegroundColor White
Write-Host ""

# 7. 測試連接
Write-Host "【7】測試伺服器連接" -ForegroundColor Yellow
Write-Host "─────────────────────────────" -ForegroundColor Gray

if ($apacheProcess -and (Test-Path $webServerDest)) {
    $testUrl = "http://localhost/WebServer/index.html"
    Write-Host ""
    Write-Host "可以在瀏覽器開啟：" -ForegroundColor Cyan
    Write-Host "  $testUrl" -ForegroundColor Green
    Write-Host ""
    
    $openBrowser = Read-Host "是否要開啟瀏覽器測試? (Y/N)"
    if ($openBrowser -eq 'Y' -or $openBrowser -eq 'y') {
        Start-Process $testUrl
    }
} else {
    Write-Host ""
    Write-Host "⚠ 請先啟動 Apache 並複製 WebServer 資料夾" -ForegroundColor Yellow
}

Write-Host ""

# 8. 資料庫設定提醒
Write-Host "【8】資料庫設定" -ForegroundColor Yellow
Write-Host "─────────────────────────────" -ForegroundColor Gray
Write-Host ""
Write-Host "如果還沒建立資料庫，請執行：" -ForegroundColor Cyan
Write-Host "  setup_database.bat" -ForegroundColor Green
Write-Host ""

# 9. 完整步驟總結
Write-Host "【9】接下來的步驟" -ForegroundColor Yellow
Write-Host "─────────────────────────────" -ForegroundColor Gray
Write-Host ""
Write-Host "1️⃣  更新 Arduino 程式第 19 行（已複製到剪貼簿）" -ForegroundColor White
Write-Host "2️⃣  重新上傳程式到 ESP8266" -ForegroundColor White
Write-Host "3️⃣  開啟序列埠監控視窗（115200）檢查連線狀態" -ForegroundColor White
Write-Host "4️⃣  確認 XAMPP 的 Apache 和 MySQL 都在運行" -ForegroundColor White
Write-Host "5️⃣  執行 setup_database.bat 建立資料庫（如果還沒做）" -ForegroundColor White
Write-Host "6️⃣  開啟瀏覽器前往 http://localhost/WebServer/index.html" -ForegroundColor White
Write-Host ""

Write-Host "按任意鍵退出..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
