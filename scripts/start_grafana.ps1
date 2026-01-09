# ========================================
# Grafana 自動啟動腳本
# ========================================

Write-Host "=== Grafana 自動啟動工具 ===" -ForegroundColor Cyan
Write-Host ""

# Grafana 設定
$GrafanaPath = "C:\Program Files\GrafanaLabs\grafana\bin\grafana-server.exe"  # 修改為你的 Grafana 安裝路徑
$GrafanaUrl = "http://localhost:3000"
$MaxWaitTime = 60  # 最長等待時間（秒）

# 檢查 Grafana 是否已安裝
if (-Not (Test-Path $GrafanaPath)) {
    Write-Host "❌ 找不到 Grafana！" -ForegroundColor Red
    Write-Host "請修改腳本中的 GrafanaPath 變數為正確的安裝路徑" -ForegroundColor Yellow
    Write-Host "目前設定路徑: $GrafanaPath" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "如果尚未安裝 Grafana，請執行以下命令安裝:" -ForegroundColor Cyan
    Write-Host "winget install GrafanaLabs.Grafana" -ForegroundColor Green
    pause
    exit
}

# 檢查 Grafana 是否已經在運行
$grafanaProcess = Get-Process grafana-server -ErrorAction SilentlyContinue

if ($grafanaProcess) {
    Write-Host "✓ Grafana 已在運行中 (PID: $($grafanaProcess.Id))" -ForegroundColor Green
} else {
    Write-Host "▶ 正在啟動 Grafana..." -ForegroundColor Yellow
    
    try {
        # 啟動 Grafana（在背景執行）
        Start-Process -FilePath $GrafanaPath -WindowStyle Hidden
        Write-Host "✓ Grafana 啟動命令已發送" -ForegroundColor Green
    } catch {
        Write-Host "❌ 啟動 Grafana 失敗: $_" -ForegroundColor Red
        pause
        exit
    }
    
    # 等待 Grafana 完全啟動
    Write-Host "⏳ 等待 Grafana 完全啟動..." -ForegroundColor Yellow
    
    $elapsed = 0
    $started = $false
    
    while ($elapsed -lt $MaxWaitTime) {
        try {
            $response = Invoke-WebRequest -Uri $GrafanaUrl -UseBasicParsing -TimeoutSec 2 -ErrorAction SilentlyContinue
            if ($response.StatusCode -eq 200) {
                $started = $true
                break
            }
        } catch {
            # Grafana 尚未準備好，繼續等待
        }
        
        Start-Sleep -Seconds 2
        $elapsed += 2
        Write-Host "." -NoNewline
    }
    
    Write-Host ""
    
    if ($started) {
        Write-Host "✓ Grafana 已成功啟動！" -ForegroundColor Green
    } else {
        Write-Host "⚠ Grafana 可能需要更長時間啟動" -ForegroundColor Yellow
        Write-Host "將繼續開啟瀏覽器..." -ForegroundColor Yellow
    }
}

# 開啟瀏覽器
Write-Host ""
Write-Host "🌐 開啟瀏覽器..." -ForegroundColor Cyan
Start-Sleep -Seconds 1

try {
    Start-Process $GrafanaUrl
    Write-Host "✓ 瀏覽器已開啟！" -ForegroundColor Green
} catch {
    Write-Host "❌ 開啟瀏覽器失敗: $_" -ForegroundColor Red
}

Write-Host ""
Write-Host "=== 完成 ===" -ForegroundColor Cyan
Write-Host "Grafana URL: $GrafanaUrl" -ForegroundColor White
Write-Host "預設登入帳號: admin" -ForegroundColor White
Write-Host "預設登入密碼: admin" -ForegroundColor White
Write-Host ""
Write-Host "提示: 首次登入後會要求更改密碼" -ForegroundColor Yellow
Write-Host ""

# 詢問是否要查看 Grafana 進程資訊
$showProcess = Read-Host "是否顯示 Grafana 進程資訊? (Y/N)"
if ($showProcess -eq 'Y' -or $showProcess -eq 'y') {
    Write-Host ""
    Get-Process grafana-server -ErrorAction SilentlyContinue | Format-Table Id, ProcessName, CPU, WorkingSet -AutoSize
}

Write-Host "按任意鍵退出..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
