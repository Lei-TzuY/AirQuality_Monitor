# 📡 MQTT 設定完整指南

## ✅ 已完成的修改

1. **Arduino 程式已加入 MQTT 功能**
   - 使用公開 MQTT Broker: `broker.hivemq.com`
   - 主題: `ST426/sensors`
   - 每 20 秒發布一次資料

2. **訊息格式（JSON）**
   ```json
   {
     "Temperature": 19.60,
     "Humidity": 38.56,
     "TVOC": 127,
     "eCO2": 400
   }
   ```

---

## 🚀 立即開始

### 步驟 1：安裝 MQTT 函式庫

**在 Arduino IDE 中：**
1. 點選 **工具 → 管理程式庫**
2. 搜尋：`PubSubClient`
3. 安裝 **PubSubClient by Nick O'Leary**

### 步驟 2：上傳程式到 ESP8266

1. 確認已安裝 PubSubClient 函式庫
2. 點選 **上傳** 按鈕
3. 等待上傳完成

### 步驟 3：查看 MQTT 訊息

**選擇以下任一方法：**

#### 方法 A：線上 MQTT 客戶端（最簡單）⭐⭐⭐⭐⭐

1. 開啟：http://www.hivemq.com/demos/websocket-client/
2. 點選 **Connect** 連接到 broker.hivemq.com
3. 在 **Subscriptions** 區域：
   - Topic: `ST426/sensors`
   - 點選 **Subscribe**
4. 等待訊息出現（每 20 秒一次）

#### 方法 B：MQTT Explorer（推薦）⭐⭐⭐⭐⭐

1. 下載並安裝：https://mqtt-explorer.com/
2. 開啟 MQTT Explorer
3. 新增連接：
   - Name: `HiveMQ Public`
   - Host: `broker.hivemq.com`
   - Port: `1883`
4. 點選 **CONNECT**
5. 在左側樹狀圖找到：**ST426 → sensors**
6. 點選 sensors 查看即時資料

#### 方法 C：使用腳本（自動化）⭐⭐⭐

**雙擊執行：`mqtt_subscriber.bat`**

---

## 🔧 進階設定

### 更改 MQTT Broker（使用自己的伺服器）

如果你有自己的 MQTT Broker（例如安裝了 Mosquitto）：

**修改 Arduino 程式：**
```cpp
const char* mqtt_server = "10.221.1.200";  // 改成你的電腦 IP
const int mqtt_port = 1883;
```

### 更改主題名稱

**修改 Arduino 程式：**
```cpp
const char* mqtt_topic = "你的名字/sensors";  // 自訂主題
```

### 增加更多資料欄位

**在 `publishMQTT()` 函數中：**
```cpp
String payload = "{\"Temperature\":" + String(temperature, 2) +
                ",\"Humidity\":" + String(humidity, 2) +
                ",\"TVOC\":" + String(tvoc) +
                ",\"eCO2\":" + String(co2) +
                ",\"PM25\":" + String(pm25) +
                ",\"HCHO\":" + String(hcho, 2) + "}";
```

---

## 📊 與 Grafana 整合

Grafana 也可以訂閱 MQTT 資料！

### 安裝 MQTT 插件

1. 在 Grafana 中：Settings → Plugins
2. 搜尋 "MQTT"
3. 安裝 MQTT Datasource

### 設定資料源

1. Configuration → Data sources → Add data source
2. 選擇 MQTT
3. 設定：
   - URL: `tcp://broker.hivemq.com:1883`
   - Topic: `ST426/sensors`

---

## 🐛 常見問題

### Q: MQTT 連接失敗？
**A:** 
- 檢查 WiFi 是否連接成功
- 確認 MQTT Broker 位址正確
- 嘗試使用其他公開 Broker：`test.mosquitto.org`

### Q: 沒有收到訊息？
**A:**
- 確認主題名稱完全一致（區分大小寫）
- 檢查 ESP8266 序列埠是否顯示 "MQTT 發布成功"
- 確認訂閱的 Broker 與發布的 Broker 相同

### Q: 訊息格式錯誤？
**A:**
- 檢查 JSON 格式是否正確（使用 JSON 驗證工具）
- 確認資料類型（數字不加引號）

---

## 📝 測試清單

上傳程式後，確認以下項目：

- [ ] 序列埠顯示 "連接到 MQTT Broker...已連接！"
- [ ] 每 20 秒顯示 "MQTT 發布成功！"
- [ ] MQTT 客戶端收到訊息
- [ ] JSON 格式正確
- [ ] 數值與序列埠顯示一致

---

## 🎯 完整工作流程

```
ESP8266 (每 20 秒)
    ↓
讀取感測器
    ↓
發布到 MQTT → broker.hivemq.com:1883
    ↓
主題: ST426/sensors
    ↓
訂閱者收到訊息
    ↓
- 網頁版 MQTT Client
- MQTT Explorer
- Grafana
- 手機 App (IoT MQTT Dashboard)
```

---

## 🚀 下一步

1. **立即執行**：安裝 PubSubClient 函式庫
2. **上傳程式**到 ESP8266
3. **開啟 MQTT 客戶端**訂閱 ST426/sensors
4. **觀察資料**是否每 20 秒更新

**需要協助的話隨時告訴我！** 📡
