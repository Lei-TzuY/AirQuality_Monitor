# 🌱 AirQuality Monitor - 物聯網室內空氣品質監測系統

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Arduino](https://img.shields.io/badge/Arduino-ESP8266-00979D?logo=arduino)](https://www.arduino.cc/)
[![Platform](https://img.shields.io/badge/Platform-ESP8266-blue.svg)](https://github.com/esp8266/Arduino)

> 基於 ESP8266 的智慧空氣品質監測系統，支援多種感測器整合、即時資料上傳、Web 視覺化儀表板及 MQTT 通訊協定

## 📝 專案簡介

本專案使用 **ESP8266 D1 mini** 微控制器搭配多種環境感測器，建立完整的室內空氣品質監測系統。系統可即時監測：
- 🌡️ 溫度與濕度 (SHT31)
- 💨 TVOC 與 eCO2 (SGP30)
- 🌫️ PM2.5 懸浮微粒 (PMS5003)
- 💧 HCHO 甲醛濃度

資料透過 **WiFi** 上傳至伺服器，並提供精美的 Web 儀表板介面進行即時監控與歷史資料分析。

## ✨ 主要功能

- ✅ 多感測器整合 (溫濕度、空氣品質、PM2.5)
- ✅ 即時資料上傳 (HTTP + MQTT)
- ✅ Web 視覺化儀表板
- ✅ 歷史資料趨勢圖表
- ✅ 空氣品質狀態指示
- ✅ 超標警報提醒
- ✅ MySQL 資料庫儲存
- ✅ Grafana 整合支援

## 🔧 硬體需求

### 主控板
- **ESP8266 D1 mini** (或相容板)

### 感測器模組
| 感測器 | 功能 | 介面 |
|--------|------|------|
| **SHT31** | 溫濕度感測器 | I2C |
| **SGP30** | TVOC/eCO2 感測器 | I2C |
| **PMS5003** | PM2.5 懸浮微粒感測器 | UART |

### 📌 接線說明

#### SHT31 溫濕度感測器 (I2C)
```
VCC → 3.3V
GND → GND
SDA → D2 (GPIO4)
SCL → D1 (GPIO5)
```

#### SGP30 空氣品質感測器 (I2C)
```
VCC → 3.3V
GND → GND
SDA → D2 (GPIO4)
SCL → D1 (GPIO5)
```

#### PMS5003 PM2.5 感測器 (UART)
```
VCC → 5V
GND → GND
RX  → D6 (GPIO12)
TX  → D5 (GPIO14)
```

> ⚠️ **注意**：SHT31 和 SGP30 共用 I2C 匯流排，只需接一組 SDA/SCL

## 📦 軟體需求

### Arduino IDE 與程式庫
在 Arduino IDE 中安裝以下程式庫：

**必要程式庫**：
```
1. ESP8266WiFi (內建)
2. ESP8266HTTPClient (內建)
3. PubSubClient (MQTT 客戶端)
4. Wire (I2C 通訊，內建)
5. Adafruit SHT31 Library
6. Adafruit SGP30 Sensor
7. SoftwareSerial (內建)
```

**安裝方式**：
1. 開啟 Arduino IDE
2. 工具 → 管理程式庫
3. 搜尋並安裝上述程式庫

### 伺服器環境需求
- **Web Server**: Apache / Nginx
- **PHP**: 7.0 或以上
- **Database**: MySQL 5.7+ / MariaDB 10.0+
- **MQTT Broker** (選用): Mosquitto

**推薦使用 XAMPP** (Windows) 或 **LAMP Stack** (Linux)

## 🚀 快速開始

### 步驟 1：資料庫設定

#### 自動安裝 (Windows)
```bash
cd scripts
.\setup_database.bat
```

#### 手動安裝
在 MySQL 中執行資料庫建立腳本：
```bash
mysql -u root -p < database/create_DB_Table.sql
```

資料庫結構：
- **資料庫名稱**：`aiot_air`
- **資料表**：`history`
- **欄位**：id, temperature, humidity, tvoc, co2, pm25, hcho, timestamp, datetime

---

### 步驟 2：Arduino 程式設定

1. **開啟專案**
   ```
   開啟 AirQuality_Monitor/AirQuality_Monitor.ino
   ```

2. **修改 WiFi 設定** (第 16-17 行)
   ```cpp
   const char* ssid = "你的WiFi名稱";
   const char* password = "你的WiFi密碼";
   ```

3. **修改伺服器位址** (第 20 行)
   ```cpp
   const char* serverName = "http://你的伺服器IP/WebServer/upload_data.php";
   ```
   
   > 💡 **提示**：執行 `scripts\check_server_config.bat` 可自動偵測你的 IP

4. **修改 MQTT 設定** (第 23-26 行，選用)
   ```cpp
   const char* mqtt_server = "你的MQTT Broker IP";
   const char* mqtt_user = "使用者名稱";
   const char* mqtt_password = "密碼";
   const char* mqtt_topic = "你的主題";
   ```

5. **上傳程式到 ESP8266**
   - 選擇開發板：工具 → 開發板 → ESP8266 Boards → LOLIN(WEMOS) D1 R2 & mini
   - 選擇 COM Port
   - 點擊上傳

---

### 步驟 3：Web 伺服器設定

1. **複製檔案**
   ```
   將 WebServer 資料夾複製到網頁伺服器根目錄
   Windows XAMPP: C:\xampp\htdocs\
   Linux: /var/www/html/
   ```

2. **修改資料庫連接設定**
   編輯所有 PHP 檔案中的資料庫連接參數：
   ```php
   $servername = "localhost";
   $username = "root";
   $password = "你的密碼";
   $dbname = "aiot_air";
   ```

3. **啟動服務**
   - Windows: 開啟 XAMPP → 啟動 Apache 和 MySQL
   - Linux: 
     ```bash
     sudo systemctl start apache2
     sudo systemctl start mysql
     ```

---

### 步驟 4：測試系統

1. **檢查 ESP8266 運作**
   - 開啟 Arduino IDE 序列埠監控視窗 (Ctrl+Shift+M)
   - 鮑率設為 **115200**
   - 應看到感測器讀值與上傳狀態

2. **訪問 Web 介面**
   ```
   http://localhost/WebServer/index.html
   或
   http://你的伺服器IP/WebServer/index.html
   ```

3. **驗證資料**
   - 即時數據應每 5-60 秒更新
   - 歷史圖表應顯示趨勢
   - 檢查資料庫是否有記錄

---

## 📂 專案結構

```
AirQuality_Monitor/
├── AirQuality_Monitor/          # Arduino 主程式
│   └── AirQuality_Monitor.ino
├── WebServer/                   # Web 介面
│   ├── index.html              # 主頁面
│   ├── upload_data.php         # 資料上傳 API
│   ├── get_latest_data.php     # 即時資料 API
│   └── get_history_data.php    # 歷史資料 API
├── database/                    # 資料庫腳本
│   └── create_DB_Table.sql
├── scripts/                     # 工具腳本
│   ├── setup_database.bat      # 資料庫安裝
│   ├── check_server_config.bat # 伺服器檢查
│   ├── start_grafana.bat       # 啟動 Grafana
│   └── mqtt_subscriber.bat     # MQTT 訂閱工具
├── libraries/                   # 第三方函式庫
│   └── Blinker_PMSX003ST/
├── docs/                        # 文檔
│   ├── MQTT_使用說明.md
│   ├── GRAFANA_使用說明.md
│   └── 完成步驟清單.md
├── .gitignore
└── README.md
```

---

## 🎨 Web 介面功能

- 📊 **即時資料監控**：顯示最新感測器數值
- 📈 **歷史趨勢圖表**：使用 Chart.js 繪製時間序列圖
- 🎯 **空氣品質指標**：視覺化顯示空氣品質等級
- ⚠️ **智慧警報系統**：超標時自動提醒
- 🌙 **暗色主題設計**：舒適的視覺體驗
- 📱 **響應式設計**：支援手機、平板、電腦

---

## 🛠️ 工具腳本說明

| 腳本 | 功能 |
|------|------|
| `setup_database.bat` | 自動建立資料庫與資料表 |
| `check_server_config.bat` | 檢測伺服器 IP 位址 |
| `start_grafana.bat` | 啟動 Grafana 服務 |
| `mqtt_subscriber.bat` | MQTT 訂閱工具 |
| `fix_com_port.bat` | 修復 COM Port 問題 |

> 💡 所有腳本都有對應的 `.ps1` PowerShell 版本

---

## 📊 資料庫結構

```sql
CREATE TABLE `history` (
  `id` int(11) NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `temperature` double NOT NULL,      -- 溫度 (°C)
  `humidity` double NOT NULL,         -- 濕度 (%)
  `tvoc` int(11) NOT NULL,           -- TVOC (ppb)
  `co2` int(11) NOT NULL,            -- CO2 (ppm)
  `pm25` int(11) NOT NULL,           -- PM2.5 (μg/m³)
  `hcho` double NOT NULL,            -- 甲醛 (mg/m³)
  `timestamp` int(11) NOT NULL,      -- Unix 時間戳
  `datetime` datetime NOT NULL       -- 日期時間
);
```

---

## 📊 空氣品質參考標準

| 項目 | 良好 | 警告 | 危險 |
|------|------|------|------|
| **溫度** | 18-28°C | <18 或 >28°C | - |
| **濕度** | 30-70% | <30 或 >70% | - |
| **TVOC** | <220 ppb | 220-660 ppb | >660 ppb |
| **CO2** | <1000 ppm | 1000-2000 ppm | >2000 ppm |
| **PM2.5** | <35 μg/m³ | 35-75 μg/m³ | >75 μg/m³ |
| **HCHO** | <0.08 mg/m³ | 0.08-0.1 mg/m³ | >0.1 mg/m³ |

---

## 📊 Grafana 整合 (選用)

如需使用 Grafana 建立專業儀表板：

1. 執行 `scripts\start_grafana.bat`
2. 訪問 `http://localhost:3000`
3. 預設帳密：admin / admin
4. 設定 MySQL 資料來源
5. 匯入儀表板範本

詳細說明請參考：[docs/GRAFANA_使用說明.md](docs/GRAFANA_使用說明.md)

---

## 📡 MQTT 支援

系統支援透過 MQTT 協定發布感測器資料，便於整合其他 IoT 平台。

**預設設定**：
- Broker: `140.128.99.71:1883`
- Topic: `ST426/sensors`
- QoS: 0

詳細說明請參考：[docs/MQTT_使用說明.md](docs/MQTT_使用說明.md)

---

## 🔍 故障排除

### ESP8266 無法連接 WiFi
- 檢查 SSID 和密碼是否正確
- 確認 WiFi 是 2.4GHz（ESP8266 不支援 5GHz）
- 檢查路由器是否啟用 MAC 過濾

### 資料無法上傳
- 確認伺服器 IP 位址正確
- 檢查防火牆設定
- 驗證 Apache 和 MySQL 服務是否運行
- 查看 Arduino 序列埠輸出的錯誤訊息

### 感測器讀取失敗
- 檢查接線是否正確
- 確認 I2C 位址（SHT31: 0x44, SGP30: 0x58）
- 重新啟動 ESP8266

### Web 介面無資料顯示
- 檢查資料庫連接設定
- 確認資料表是否正確建立
- 查看瀏覽器開發者工具 Console

---

## 📌 技術規格

| 項目 | 規格 |
|------|------|
| **微控制器** | ESP8266 (80MHz, 4MB Flash) |
| **工作電壓** | 3.3V (USB 供電 5V) |
| **WiFi** | 802.11 b/g/n (2.4GHz) |
| **取樣頻率** | 5-60 秒可調 |
| **資料傳輸** | HTTP POST + MQTT |
| **資料格式** | JSON |
| **資料庫** | MySQL 5.7+ |
| **前端** | HTML5 + CSS3 + JavaScript |
| **圖表庫** | Chart.js 3.x |

---

## 🤝 貢獻

歡迎提交 Issue 或 Pull Request！

### 開發建議
1. Fork 本專案
2. 建立功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交變更 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 開啟 Pull Request

---

## 📄 授權

本專案採用 MIT License 授權 - 詳見 [LICENSE](LICENSE) 檔案

---

## 📧 聯絡方式

- GitHub: [@Lei-TzuY](https://github.com/Lei-TzuY)
- 專案連結: [https://github.com/Lei-TzuY/AirQuality_Monitor](https://github.com/Lei-TzuY/AirQuality_Monitor)

---

## 🙏 致謝

- [ESP8266 Arduino Core](https://github.com/esp8266/Arduino)
- [Adafruit Sensor Libraries](https://github.com/adafruit)
- [Chart.js](https://www.chartjs.org/)
- [PubSubClient](https://github.com/knolleary/pubsubclient)

---

**⭐ 如果這個專案對你有幫助，請給個 Star！**
