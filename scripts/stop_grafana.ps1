# ========================================
# Grafana 停止腳本
# ========================================

Write-Host "=== Grafana 停止工具 ===" -ForegroundColor Cyan
Write-Host ""

# 查找 Grafana 進程
$grafanaProcess = Get-Process grafana-server -ErrorAction SilentlyContinue

if ($grafanaProcess) {
    Write-Host "找到 Grafana 進程 (PID: $($grafanaProcess.Id))" -ForegroundColor Yellow
    Write-Host "正在停止 Grafana..." -ForegroundColor Yellow
    
    try {
        Stop-Process -Name grafana-server -Force
        Start-Sleep -Seconds 2
        
        # 確認是否已停止
        $check = Get-Process grafana-server -ErrorAction SilentlyContinue
        if (-Not $check) {
            Write-Host "✓ Grafana 已成功停止！" -ForegroundColor Green
        } else {
            Write-Host "⚠ Grafana 可能仍在運行" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "❌ 停止 Grafana 失敗: $_" -ForegroundColor Red
    }
} else {
    Write-Host "ℹ Grafana 目前未運行" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "按任意鍵退出..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
