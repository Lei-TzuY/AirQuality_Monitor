# ========================================
# COM 端口問題診斷與修復工具
# ========================================

Write-Host "=== COM 端口診斷工具 ===" -ForegroundColor Cyan
Write-Host ""

$comPort = "COM10"  # 修改為你的 COM 端口

Write-Host "【1】檢查 COM 端口狀態" -ForegroundColor Yellow
Write-Host "─────────────────────────────" -ForegroundColor Gray

# 檢查端口是否存在
$ports = [System.IO.Ports.SerialPort]::getportnames()
if ($ports -contains $comPort) {
    Write-Host "✓ 找到 $comPort" -ForegroundColor Green
} else {
    Write-Host "❌ 找不到 $comPort" -ForegroundColor Red
    Write-Host "可用的 COM 端口：" -ForegroundColor Yellow
    $ports | ForEach-Object { Write-Host "  - $_" -ForegroundColor White }
    Write-Host ""
    Write-Host "請檢查：" -ForegroundColor Cyan
    Write-Host "  1. ESP8266 是否已連接" -ForegroundColor White
    Write-Host "  2. USB 線是否正常" -ForegroundColor White
    Write-Host "  3. 驅動程式是否已安裝" -ForegroundColor White
    pause
    exit
}

Write-Host ""

Write-Host "【2】檢查佔用 $comPort 的程式" -ForegroundColor Yellow
Write-Host "─────────────────────────────" -ForegroundColor Gray

# 尋找可能佔用端口的程式
$suspectProcesses = @(
    "arduino",
    "ArduinoIDE",
    "java",
    "putty",
    "teraterm",
    "Serial Monitor",
    "python",
    "code"
)

$foundProcesses = @()

foreach ($processName in $suspectProcesses) {
    $processes = Get-Process -Name $processName -ErrorAction SilentlyContinue
    if ($processes) {
        foreach ($proc in $processes) {
            $foundProcesses += @{
                Name = $proc.ProcessName
                Id = $proc.Id
                Path = $proc.Path
            }
        }
    }
}

if ($foundProcesses.Count -gt 0) {
    Write-Host "⚠ 找到可能佔用端口的程式：" -ForegroundColor Yellow
    Write-Host ""
    
    $foundProcesses | ForEach-Object {
        Write-Host "  程式名稱: $($_.Name)" -ForegroundColor White
        Write-Host "  PID: $($_.Id)" -ForegroundColor Gray
        if ($_.Path) {
            Write-Host "  路徑: $($_.Path)" -ForegroundColor Gray
        }
        Write-Host ""
    }
    
    $kill = Read-Host "是否關閉這些程式? (Y/N)"
    if ($kill -eq 'Y' -or $kill -eq 'y') {
        foreach ($proc in $foundProcesses) {
            try {
                Stop-Process -Id $proc.Id -Force
                Write-Host "✓ 已關閉: $($proc.Name)" -ForegroundColor Green
            } catch {
                Write-Host "❌ 無法關閉: $($proc.Name)" -ForegroundColor Red
            }
        }
        Write-Host ""
        Write-Host "✓ 完成！請重新上傳程式" -ForegroundColor Green
    }
} else {
    Write-Host "✓ 沒有發現佔用端口的程式" -ForegroundColor Green
}

Write-Host ""

Write-Host "【3】其他解決方案" -ForegroundColor Yellow
Write-Host "─────────────────────────────" -ForegroundColor Gray
Write-Host ""
Write-Host "如果問題仍未解決，請嘗試：" -ForegroundColor Cyan
Write-Host ""
Write-Host "方法 1: 重新插拔 USB" -ForegroundColor White
Write-Host "  - 拔掉 USB 線" -ForegroundColor Gray
Write-Host "  - 等待 3 秒" -ForegroundColor Gray
Write-Host "  - 重新插入" -ForegroundColor Gray
Write-Host ""
Write-Host "方法 2: 重啟 Arduino IDE" -ForegroundColor White
Write-Host "  - 完全關閉 Arduino IDE" -ForegroundColor Gray
Write-Host "  - 重新開啟" -ForegroundColor Gray
Write-Host ""
Write-Host "方法 3: 檢查驅動程式" -ForegroundColor White
Write-Host "  - 開啟裝置管理員 (Win + X → 裝置管理員)" -ForegroundColor Gray
Write-Host "  - 找到「連接埠 (COM 和 LPT)」" -ForegroundColor Gray
Write-Host "  - 檢查是否有黃色驚嘆號" -ForegroundColor Gray
Write-Host "  - 如有問題，更新驅動程式" -ForegroundColor Gray
Write-Host ""
Write-Host "方法 4: 更改 COM 端口" -ForegroundColor White
Write-Host "  - Arduino IDE → 工具 → 序列埠" -ForegroundColor Gray
Write-Host "  - 選擇其他可用的 COM 端口" -ForegroundColor Gray
Write-Host ""
Write-Host "方法 5: 以系統管理員身份執行" -ForegroundColor White
Write-Host "  - 關閉 Arduino IDE" -ForegroundColor Gray
Write-Host "  - 右鍵點選 Arduino IDE" -ForegroundColor Gray
Write-Host "  - 選擇「以系統管理員身分執行」" -ForegroundColor Gray
Write-Host ""

Write-Host "【4】安裝 CH340 驅動程式（如果需要）" -ForegroundColor Yellow
Write-Host "─────────────────────────────" -ForegroundColor Gray
Write-Host ""
Write-Host "D1 mini 使用 CH340 USB 晶片，需要安裝驅動程式" -ForegroundColor Cyan
Write-Host ""
$installDriver = Read-Host "是否開啟驅動程式下載頁面? (Y/N)"
if ($installDriver -eq 'Y' -or $installDriver -eq 'y') {
    Start-Process "https://sparks.gogo.co.nz/ch340.html"
    Write-Host "✓ 已開啟下載頁面" -ForegroundColor Green
    Write-Host "下載並安裝驅動程式後，重新啟動電腦" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "按任意鍵退出..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
