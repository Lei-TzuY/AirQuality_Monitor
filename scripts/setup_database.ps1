# ========================================
# MySQL 資料庫自動建立腳本
# ========================================

Write-Host "=== AIoT 空氣品質資料庫建立工具 ===" -ForegroundColor Cyan
Write-Host ""

# MySQL 設定
$mysqlPath = "C:\xampp\mysql\bin\mysql.exe"  # XAMPP 預設路徑
# 其他常見路徑：
# $mysqlPath = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
# $mysqlPath = "mysql"  # 如果已加入系統環境變數

$sqlFile = Join-Path $PSScriptRoot "create_DB_Table.sql"
$dbName = "aiot_air"

# 檢查 SQL 檔案是否存在
if (-Not (Test-Path $sqlFile)) {
    Write-Host "❌ 找不到 create_DB_Table.sql 檔案！" -ForegroundColor Red
    Write-Host "請確認檔案位於腳本相同目錄" -ForegroundColor Yellow
    pause
    exit
}

Write-Host "✓ 找到 SQL 檔案: $sqlFile" -ForegroundColor Green

# 檢查 MySQL 是否可用
try {
    $mysqlCheck = Get-Command $mysqlPath -ErrorAction Stop
    Write-Host "✓ 找到 MySQL: $mysqlPath" -ForegroundColor Green
} catch {
    Write-Host "❌ 找不到 MySQL！" -ForegroundColor Red
    Write-Host "請確認 MySQL 已安裝，或修改腳本中的 mysqlPath 變數" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "如果使用 XAMPP，請確認路徑為：" -ForegroundColor Cyan
    Write-Host "C:\xampp\mysql\bin\mysql.exe" -ForegroundColor White
    Write-Host ""
    Write-Host "如果已安裝 MySQL 但未加入環境變數，請修改腳本第 8 行" -ForegroundColor Yellow
    pause
    exit
}

Write-Host ""
Write-Host "準備建立資料庫：$dbName" -ForegroundColor Cyan
Write-Host ""

# 輸入 MySQL 使用者資訊
$username = Read-Host "請輸入 MySQL 使用者名稱 (預設: root)"
if ([string]::IsNullOrWhiteSpace($username)) {
    $username = "root"
}

Write-Host "請輸入 MySQL 密碼 (如果沒有密碼直接按 Enter)" -ForegroundColor Yellow
$securePassword = Read-Host -AsSecureString
$password = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto(
    [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
)

Write-Host ""
Write-Host "▶ 正在執行 SQL 檔案..." -ForegroundColor Yellow

# 執行 SQL 檔案
try {
    if ([string]::IsNullOrWhiteSpace($password)) {
        # 沒有密碼
        $process = Start-Process -FilePath $mysqlPath `
            -ArgumentList "-u$username", "-e", "source $sqlFile" `
            -NoNewWindow -Wait -PassThru
    } else {
        # 有密碼
        $process = Start-Process -FilePath $mysqlPath `
            -ArgumentList "-u$username", "-p$password", "-e", "source $sqlFile" `
            -NoNewWindow -Wait -PassThru
    }
    
    if ($process.ExitCode -eq 0) {
        Write-Host "✓ 資料庫建立成功！" -ForegroundColor Green
        Write-Host ""
        
        # 驗證資料庫
        Write-Host "正在驗證資料庫..." -ForegroundColor Cyan
        
        if ([string]::IsNullOrWhiteSpace($password)) {
            $checkCmd = "SHOW DATABASES LIKE '$dbName'; USE $dbName; SHOW TABLES;"
            $output = & $mysqlPath -u$username -e $checkCmd 2>&1
        } else {
            $checkCmd = "SHOW DATABASES LIKE '$dbName'; USE $dbName; SHOW TABLES;"
            $output = & $mysqlPath -u$username -p$password -e $checkCmd 2>&1
        }
        
        if ($output -match "history") {
            Write-Host "✓ 資料表 'history' 已成功建立！" -ForegroundColor Green
            Write-Host ""
            Write-Host "=== 資料庫資訊 ===" -ForegroundColor Cyan
            Write-Host "資料庫名稱: aiot_air" -ForegroundColor White
            Write-Host "資料表名稱: history" -ForegroundColor White
            Write-Host "欄位:" -ForegroundColor White
            Write-Host "  - id (主鍵，自動遞增)" -ForegroundColor Gray
            Write-Host "  - temperature (溫度)" -ForegroundColor Gray
            Write-Host "  - humidity (濕度)" -ForegroundColor Gray
            Write-Host "  - tvoc (總揮發性有機化合物)" -ForegroundColor Gray
            Write-Host "  - co2 (二氧化碳)" -ForegroundColor Gray
            Write-Host "  - pm25 (PM2.5)" -ForegroundColor Gray
            Write-Host "  - hcho (甲醛)" -ForegroundColor Gray
            Write-Host "  - timestamp (時間戳)" -ForegroundColor Gray
            Write-Host "  - datetime (日期時間)" -ForegroundColor Gray
            Write-Host ""
            Write-Host "✓ 現在可以執行 Arduino 程式並上傳資料了！" -ForegroundColor Green
        }
    } else {
        Write-Host "❌ 執行失敗！錯誤代碼: $($process.ExitCode)" -ForegroundColor Red
        Write-Host "可能原因：" -ForegroundColor Yellow
        Write-Host "  1. MySQL 服務未啟動" -ForegroundColor White
        Write-Host "  2. 使用者名稱或密碼錯誤" -ForegroundColor White
        Write-Host "  3. 權限不足" -ForegroundColor White
    }
} catch {
    Write-Host "❌ 執行過程發生錯誤: $_" -ForegroundColor Red
}

Write-Host ""
Write-Host "按任意鍵退出..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
