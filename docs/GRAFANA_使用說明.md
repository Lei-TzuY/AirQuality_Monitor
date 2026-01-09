# Grafana 自動啟動腳本使用說明

## 📁 檔案說明

- **start_grafana.ps1** - PowerShell 啟動腳本（主要腳本）
- **start_grafana.bat** - 批次檔（雙擊執行用）
- **stop_grafana.ps1** - PowerShell 停止腳本
- **GRAFANA_使用說明.md** - 本說明文件

## 🚀 快速開始

### 方法 1：雙擊執行（最簡單）
直接雙擊 `start_grafana.bat` 即可啟動

### 方法 2：PowerShell 執行
```powershell
.\start_grafana.ps1
```

## ⚙️ 首次使用設定

1. **安裝 Grafana**（如果尚未安裝）
   ```powershell
   winget install GrafanaLabs.Grafana
   ```

2. **修改腳本中的 Grafana 路徑**（如果安裝位置不同）
   - 開啟 `start_grafana.ps1`
   - 修改第 8 行的路徑：
     ```powershell
     $GrafanaPath = "你的Grafana安裝路徑\bin\grafana-server.exe"
     ```

   常見安裝路徑：
   - `C:\Program Files\GrafanaLabs\grafana\bin\grafana-server.exe`
   - `C:\grafana\bin\grafana-server.exe`

## 🔧 功能說明

### start_grafana.ps1 功能
- ✅ 自動檢查 Grafana 是否已安裝
- ✅ 檢查 Grafana 是否已在運行
- ✅ 如未運行，自動啟動 Grafana
- ✅ 等待 Grafana 完全啟動（最多 60 秒）
- ✅ 自動開啟預設瀏覽器訪問 Grafana
- ✅ 顯示進程資訊（可選）

### stop_grafana.ps1 功能
- ✅ 優雅地停止 Grafana 服務
- ✅ 確認停止狀態

## 🌐 Grafana 資訊

- **預設網址**: http://localhost:3000
- **預設帳號**: admin
- **預設密碼**: admin
- **首次登入**: 系統會要求更改密碼

## 🔍 常見問題

### Q1: 執行腳本時出現「無法執行」錯誤
**A**: 需要調整 PowerShell 執行原則
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Q2: 找不到 Grafana
**A**: 檢查並修改腳本中的 `$GrafanaPath` 路徑

### Q3: Grafana 啟動失敗
**A**: 
1. 確認 Grafana 已正確安裝
2. 檢查 3000 端口是否被佔用
3. 以管理員身份執行腳本

### Q4: 瀏覽器沒有自動開啟
**A**: 手動開啟瀏覽器訪問 http://localhost:3000

### Q5: 如何停止 Grafana？
**A**: 執行 `stop_grafana.ps1` 或在工作管理員中結束 grafana-server 進程

## 📊 整合到 AIoT 專案

### 設定 MySQL 資料源

1. 登入 Grafana
2. 點選左側選單 → Configuration → Data Sources
3. 點選 "Add data source"
4. 選擇 "MySQL"
5. 設定連接資訊：
   - **Host**: localhost:3306
   - **Database**: aiot_air
   - **User**: root
   - **Password**: 你的資料庫密碼

### 建立儀表板

1. 點選左側選單 → Create → Dashboard
2. 新增 Panel
3. 選擇資料源：MySQL
4. 編寫 SQL 查詢：

**溫度趨勢圖**
```sql
SELECT
  datetime as time,
  temperature as value
FROM history
WHERE datetime > NOW() - INTERVAL 1 HOUR
ORDER BY datetime
```

**PM2.5 趨勢圖**
```sql
SELECT
  datetime as time,
  pm25 as value
FROM history
WHERE datetime > NOW() - INTERVAL 1 HOUR
ORDER BY datetime
```

**最新數據表格**
```sql
SELECT
  datetime,
  temperature,
  humidity,
  tvoc,
  co2,
  pm25,
  hcho
FROM history
ORDER BY id DESC
LIMIT 10
```

## 🔄 自動啟動（開機自動執行）

### 方法 1：工作排程器
1. Win + R → `taskschd.msc`
2. 建立基本工作
3. 觸發程序：登入時
4. 動作：啟動程式
5. 程式：`powershell.exe`
6. 引數：`-ExecutionPolicy Bypass -File "完整路徑\start_grafana.ps1"`

### 方法 2：啟動資料夾
將 `start_grafana.bat` 的捷徑放到：
```
C:\Users\你的使用者名稱\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup
```

## 📝 進階設定

### 修改等待時間
編輯 `start_grafana.ps1` 第 10 行：
```powershell
$MaxWaitTime = 60  # 改為你想要的秒數
```

### 修改 Grafana 端口
如果 Grafana 使用其他端口，修改第 9 行：
```powershell
$GrafanaUrl = "http://localhost:端口號"
```

## 🎯 實用技巧

### 檢查 Grafana 狀態
```powershell
Get-Process grafana-server
```

### 查看 Grafana 日誌
日誌位置（預設）：
```
C:\Program Files\GrafanaLabs\grafana\data\log\grafana.log
```

### 重啟 Grafana
```powershell
.\stop_grafana.ps1
.\start_grafana.ps1
```

## 📞 需要幫助？

如果遇到問題：
1. 檢查 Grafana 是否正確安裝
2. 確認路徑設定正確
3. 查看 Windows 事件檢視器
4. 檢查防火牆設定

## 🔗 相關連結

- [Grafana 官方文件](https://grafana.com/docs/)
- [Grafana MySQL 資料源](https://grafana.com/docs/grafana/latest/datasources/mysql/)
- [Grafana 儀表板教學](https://grafana.com/docs/grafana/latest/dashboards/)
