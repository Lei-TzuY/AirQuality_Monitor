# 🎨 Grafana 設定教學 - AIoT 空氣品質監測

Grafana 網址已自動開啟：http://localhost:3000

---

## 步驟 1️⃣：登入 Grafana

**預設帳號密碼：**
- Username: `admin`
- Password: `admin`

首次登入會要求修改密碼，可以：
- 設定新密碼
- 或點選 **Skip** 跳過

---

## 步驟 2️⃣：新增 MySQL 資料源

### 2.1 進入設定頁面
1. 點選左側選單的 **⚙️ Configuration** (齒輪圖示)
2. 選擇 **Data sources**
3. 點選 **Add data source** (新增資料源)

### 2.2 選擇 MySQL
1. 搜尋框輸入 `mysql`
2. 點選 **MySQL**

### 2.3 設定連接參數

填入以下資訊：

```
Name: AIoT MySQL
Host: localhost:3306
Database: aiot_air
User: root
Password: (留空，除非你有設定密碼)
```

**詳細設定：**
- **Name**: `AIoT MySQL` (可自訂)
- **Host**: `localhost:3306`
- **Database**: `aiot_air`
- **User**: `root`
- **Password**: 留空（XAMPP 預設沒密碼）
- **TLS/SSL Mode**: 選擇 `Disabled`

### 2.4 測試連接
1. 點選最下方的 **Save & test** 按鈕
2. 應該會看到綠色訊息：**Database Connection OK**

---

## 步驟 3️⃣：建立儀表板

### 3.1 新增儀表板
1. 點選左側選單的 **➕ Create** (加號)
2. 選擇 **Dashboard**
3. 點選 **Add new panel** (新增面板)

---

## 步驟 4️⃣：建立溫濕度圖表

### 4.1 設定資料查詢

在下方的 **Query** 區域：

1. **資料源**: 選擇 `AIoT MySQL`
2. 切換到 **Code** 模式（右上角的 Code 按鈕）
3. 貼上以下 SQL：

```sql
SELECT
  UNIX_TIMESTAMP(datetime) AS time,
  temperature AS "溫度 (°C)",
  humidity AS "濕度 (%)"
FROM history
WHERE $__timeFilter(datetime)
ORDER BY datetime
```

### 4.2 設定圖表樣式

在右側面板：

**Panel options:**
- **Title**: `溫度與濕度變化`

**Graph styles:**
- **Style**: Line
- **Line width**: 2
- **Fill opacity**: 10

**Axes:**
- **Left Y**: 
  - Unit: `Celsius (°C)` (溫度)
- **Right Y**:
  - Unit: `Percent (0-100)` (濕度)

### 4.3 儲存面板
點選右上角的 **Apply** 按鈕

---

## 步驟 5️⃣：新增 CO2 與 TVOC 圖表

### 5.1 新增面板
點選右上角的 **Add panel** → **Add new panel**

### 5.2 設定查詢
```sql
SELECT
  UNIX_TIMESTAMP(datetime) AS time,
  co2 AS "CO2 (ppm)",
  tvoc AS "TVOC (ppb)"
FROM history
WHERE $__timeFilter(datetime)
ORDER BY datetime
```

**Panel options:**
- **Title**: `CO2 與 TVOC 濃度`

點選 **Apply** 儲存

---

## 步驟 6️⃣：新增 PM2.5 圖表

### 6.1 新增面板
點選右上角的 **Add panel** → **Add new panel**

### 6.2 設定查詢
```sql
SELECT
  UNIX_TIMESTAMP(datetime) AS time,
  pm25 AS "PM2.5 (μg/m³)",
  hcho AS "HCHO (mg/m³)"
FROM history
WHERE $__timeFilter(datetime)
ORDER BY datetime
```

**Panel options:**
- **Title**: `PM2.5 與甲醛濃度`

點選 **Apply** 儲存

---

## 步驟 7️⃣：新增即時數值顯示

### 7.1 新增 Stat 面板
點選 **Add panel** → **Add new panel**

### 7.2 改變視覺化類型
在右側找到 **Visualization**，選擇 **Stat**

### 7.3 設定查詢（最新溫度）
```sql
SELECT
  temperature AS "溫度"
FROM history
ORDER BY datetime DESC
LIMIT 1
```

**Panel options:**
- **Title**: `目前溫度`
- **Unit**: Celsius (°C)
- **Color scheme**: From thresholds
- **Thresholds**: 
  - Green: 0
  - Yellow: 28
  - Red: 32

重複此步驟建立其他即時數值：
- 濕度 (humidity)
- CO2 (co2) - 閾值：Green 0, Yellow 800, Red 1000
- TVOC (tvoc) - 閾值：Green 0, Yellow 220, Red 500
- PM2.5 (pm25) - 閾值：Green 0, Yellow 35, Red 75

---

## 步驟 8️⃣：儲存儀表板

1. 點選右上角的 **💾 Save dashboard** (磁碟圖示)
2. 輸入名稱：`AIoT 室內空氣品質監測`
3. 點選 **Save**

---

## 步驟 9️⃣：設定自動更新

1. 點選右上角的時鐘圖示 (Refresh)
2. 選擇更新頻率：`5s`, `10s`, `30s`, 或 `1m`
3. 設定時間範圍：**Last 1 hour** 或 **Last 6 hours**

---

## 🎨 進階美化

### 面板排列
拖曳面板調整位置和大小，建議佈局：
```
┌─────────────┬─────────────┬─────────────┬─────────────┐
│  目前溫度    │   目前濕度   │   CO2      │   PM2.5    │
│   (Stat)    │   (Stat)    │  (Stat)    │  (Stat)    │
├─────────────┴─────────────┴─────────────┴─────────────┤
│              溫度與濕度變化 (Line Chart)                │
├───────────────────────────────────────────────────────┤
│              CO2 與 TVOC 濃度 (Line Chart)             │
├───────────────────────────────────────────────────────┤
│              PM2.5 與甲醛濃度 (Line Chart)              │
└───────────────────────────────────────────────────────┘
```

### 顏色主題
- 點選右上角的 **⚙️ Dashboard settings**
- **General** → **Theme**: 選擇 Light 或 Dark

---

## 🔧 常見問題

### Q: 看不到資料？
**A:** 
1. 確認 MySQL 正在運行
2. 檢查資料庫有資料：執行 `SELECT * FROM history LIMIT 10`
3. 確認時間範圍設定正確（右上角）

### Q: 圖表顯示錯誤？
**A:** 
1. 檢查 SQL 語法是否正確
2. 確認資料源連接正常（Data sources → Test）
3. 檢查時間欄位格式

### Q: 如何分享儀表板？
**A:**
1. 點選右上角的 **Share** 圖示
2. 選擇 **Snapshot** 或 **Export**
3. 或直接複製 URL 分享

---

## 📊 完成！

現在你的 Grafana 儀表板已經設定完成，可以即時監控空氣品質數據了！

每 60 秒 ESP8266 會傳送新資料，圖表會自動更新。

**快速連結：**
- Grafana: http://localhost:3000
- 資料儀表板: http://localhost/WebServer/index.html
- phpMyAdmin: http://localhost/phpmyadmin (查看原始資料)
