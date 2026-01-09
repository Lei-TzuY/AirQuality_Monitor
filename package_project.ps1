# ST426 專案打包腳本
# 會將必要檔案打包成 ZIP 檔案

Write-Host "=== ST426 空氣品質監測系統 - 專案打包工具 ===" -ForegroundColor Cyan
Write-Host ""

# 設定路徑
$ProjectRoot = "c:\Users\User\Desktop\學校\AIoT\12月10日（第十四週）"
$OutputPath = "$ProjectRoot\ST426_AirQuality_Project.zip"
$TempDir = "$env:TEMP\ST426_Package"

# 清理暫存目錄
if (Test-Path $TempDir) {
    Remove-Item $TempDir -Recurse -Force
}
New-Item -ItemType Directory -Path $TempDir | Out-Null

Write-Host "正在收集專案檔案..." -ForegroundColor Yellow

# 複製 WebServer 資料夾
Write-Host "  [1/5] 複製 WebServer..." -ForegroundColor Gray
Copy-Item "$ProjectRoot\WebServer" "$TempDir\WebServer" -Recurse

# 複製 Arduino 程式碼
Write-Host "  [2/5] 複製 AirQuality_Monitor..." -ForegroundColor Gray
Copy-Item "$ProjectRoot\AirQuality_Monitor" "$TempDir\AirQuality_Monitor" -Recurse

# 複製 SQL 腳本
Write-Host "  [3/5] 複製資料庫腳本..." -ForegroundColor Gray
Copy-Item "$ProjectRoot\create_DB_Table.sql" "$TempDir\create_DB_Table.sql"

# 複製文件
Write-Host "  [4/5] 複製說明文件..." -ForegroundColor Gray
$docs = @(
    "README.md",
    "安裝手冊.md",
    "MQTT_使用說明.md",
    "Grafana_設定教學.md",
    "GRAFANA_使用說明.md"
)

foreach ($doc in $docs) {
    $docPath = "$ProjectRoot\$doc"
    if (Test-Path $docPath) {
        Copy-Item $docPath "$TempDir\$doc"
    }
}

# 複製 Datasheet（選用）
Write-Host "  [5/5] 複製 Datasheet..." -ForegroundColor Gray
if (Test-Path "$ProjectRoot\1141_10_Datasheet") {
    Copy-Item "$ProjectRoot\1141_10_Datasheet" "$TempDir\1141_10_Datasheet" -Recurse
}

# 建立 ZIP 檔案
Write-Host ""
Write-Host "正在壓縮檔案..." -ForegroundColor Yellow

# 刪除舊的 ZIP 檔案
if (Test-Path $OutputPath) {
    Remove-Item $OutputPath -Force
}

# 壓縮
Compress-Archive -Path "$TempDir\*" -DestinationPath $OutputPath -CompressionLevel Optimal

# 清理暫存目錄
Remove-Item $TempDir -Recurse -Force

# 顯示結果
Write-Host ""
Write-Host "=== 打包完成！ ===" -ForegroundColor Green
Write-Host ""

$zipInfo = Get-Item $OutputPath
Write-Host "檔案位置: $OutputPath" -ForegroundColor Cyan
Write-Host "檔案大小: $([math]::Round($zipInfo.Length / 1MB, 2)) MB" -ForegroundColor Cyan
Write-Host ""

Write-Host "打包內容:" -ForegroundColor Yellow
Write-Host "  📁 WebServer/          - 網站前後端程式" -ForegroundColor Gray
Write-Host "  📁 AirQuality_Monitor/ - Arduino 程式碼" -ForegroundColor Gray
Write-Host "  📁 1141_10_Datasheet/  - 感測器規格書" -ForegroundColor Gray
Write-Host "  📄 create_DB_Table.sql - 資料庫建立腳本" -ForegroundColor Gray
Write-Host "  📄 安裝手冊.md         - 完整安裝教學" -ForegroundColor Gray
Write-Host "  📄 其他說明文件" -ForegroundColor Gray
Write-Host ""

Write-Host "使用方式:" -ForegroundColor Yellow
Write-Host "  1. 將 ZIP 檔案複製到新電腦" -ForegroundColor White
Write-Host "  2. 解壓縮檔案" -ForegroundColor White
Write-Host "  3. 依照「安裝手冊.md」進行安裝" -ForegroundColor White
Write-Host ""

# 詢問是否開啟資料夾
$openFolder = Read-Host "是否開啟檔案所在資料夾? (Y/N)"
if ($openFolder -eq 'Y' -or $openFolder -eq 'y') {
    explorer.exe "/select,$OutputPath"
}
