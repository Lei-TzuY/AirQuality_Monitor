/*
 * 物聯網室內空氣品質監測系統
 * 硬體: ESP8266 D1 mini
 * 感測器: SHT3x (溫濕度), SGP30 (TVOC/CO2), PMS5003 (PM2.5)
 */

#include <ESP8266WiFi.h>
#include <ESP8266HTTPClient.h>
#include <WiFiClient.h>
#include <PubSubClient.h>  // MQTT 函式庫
#include <Wire.h>
#include <Adafruit_SHT31.h>
#include <Adafruit_SGP30.h>
#include <SoftwareSerial.h>

// WiFi 設定
const char* ssid = "Yi";           // 修改為你的 WiFi 名稱
const char* password = "3023230232";    // 修改為你的 WiFi 密碼

// 伺服器設定（PHP 上傳資料）
const char* serverName = "http://10.221.1.200/WebServer/upload_data.php";  // 修改為你的伺服器位址

// MQTT 設定
const char* mqtt_server = "140.128.99.71";  // 課堂 MQTT Broker
const int mqtt_port = 1883;
const char* mqtt_user = "course";           // MQTT 使用者名稱
const char* mqtt_password = "iot999";       // MQTT 密碼
const char* mqtt_topic = "ST426/sensors";   // MQTT 主題

// MQTT 客戶端
WiFiClient espClient;
PubSubClient mqttClient(espClient);

// 感測器物件
Adafruit_SHT31 sht31 = Adafruit_SHT31();
Adafruit_SGP30 sgp30;

// PMS5003 設定 (使用 SoftwareSerial)
SoftwareSerial pmsSerial(D5, D6);  // RX=D5, TX=D6

// 資料變數
float temperature = 0;
float humidity = 0;
uint16_t tvoc = 0;
uint16_t co2 = 0;
uint16_t pm25 = 0;
float hcho = 0;

// 計時器
unsigned long previousMillis = 0;
const long interval = 5000;  // 每 20 秒讀取一次資料（可改為 10000=10秒, 30000=30秒）

void setup() {
  Serial.begin(115200);
  delay(100);
  
  Serial.println("\n\n=== 室內空氣品質監測系統啟動 ===");
  
  // 初始化 I2C
  Wire.begin();
  
  // 連接 WiFi
  connectWiFi();
  
  // 設定 MQTT
  mqttClient.setServer(mqtt_server, mqtt_port);
  
  // 初始化感測器
  initSensors();
  
  Serial.println("系統初始化完成！");
}

void loop() {
  // 確保 MQTT 保持連接
  if (!mqttClient.connected()) {
    reconnectMQTT();
  }
  mqttClient.loop();
  
  unsigned long currentMillis = millis();
  
  // 每隔指定時間讀取並上傳資料
  if (currentMillis - previousMillis >= interval) {
    previousMillis = currentMillis;
    
    // 讀取所有感測器
    readSensors();
    
    // 顯示資料
    printSensorData();
    
    // 上傳資料到伺服器（HTTP）
    uploadData();
    
    // 發布到 MQTT
    publishMQTT();
  }
  
  delay(100);
}

// WiFi 連接函數
void connectWiFi() {
  Serial.print("連接到 WiFi: ");
  Serial.println(ssid);
  
  WiFi.begin(ssid, password);
  
  int attempts = 0;
  while (WiFi.status() != WL_CONNECTED && attempts < 20) {
    delay(500);
    Serial.print(".");
    attempts++;
  }
  
  if (WiFi.status() == WL_CONNECTED) {
    Serial.println("\nWiFi 連接成功！");
    Serial.print("IP 位址: ");
    Serial.println(WiFi.localIP());
  } else {
    Serial.println("\nWiFi 連接失敗！");
  }
}

// 初始化所有感測器
void initSensors() {
  Serial.println("\n初始化感測器...");
  
  // 初始化 SHT31 (溫濕度)
  if (!sht31.begin(0x44)) {
    Serial.println("找不到 SHT31 感測器！");
  } else {
    Serial.println("SHT31 初始化成功");
  }
  
  // 初始化 SGP30 (TVOC/CO2)
  if (!sgp30.begin()) {
    Serial.println("找不到 SGP30 感測器！");
  } else {
    Serial.println("SGP30 初始化成功");
    Serial.print("SGP30 序號: 0x");
    Serial.print(sgp30.serialnumber[0], HEX);
    Serial.print(sgp30.serialnumber[1], HEX);
    Serial.println(sgp30.serialnumber[2], HEX);
  }
  
  // 初始化 PMS5003
  pmsSerial.begin(9600);
  Serial.println("PMS5003 初始化成功");
}

// 讀取所有感測器數據
void readSensors() {
  // 讀取 SHT31 (溫度、濕度)
  temperature = sht31.readTemperature();
  humidity = sht31.readHumidity();
  
  // 讀取 SGP30 (TVOC, CO2)
  if (sgp30.IAQmeasure()) {
    tvoc = sgp30.TVOC;
    co2 = sgp30.eCO2;
  }
  
  // 設定濕度補償（提高精確度）
  uint32_t absolute_humidity = getAbsoluteHumidity(temperature, humidity);
  sgp30.setHumidity(absolute_humidity);
  
  // 讀取 PMS5003 (PM2.5)
  readPMS5003();
  
  // HCHO 計算（簡化版，可根據實際感測器調整）
  hcho = tvoc * 0.001;  // 這裡需要根據實際感測器進行校正
}

// 讀取 PMS5003 PM2.5 數據
void readPMS5003() {
  uint8_t buffer[32];
  int idx = 0;
  
  // 等待起始字元
  while (pmsSerial.available()) {
    if (pmsSerial.read() == 0x42) {
      if (pmsSerial.read() == 0x4d) {
        // 讀取剩餘數據
        idx = 0;
        while (idx < 30 && pmsSerial.available()) {
          buffer[idx++] = pmsSerial.read();
        }
        
        if (idx == 30) {
          // 解析 PM2.5 數據 (標準顆粒物濃度)
          pm25 = (buffer[4] << 8) | buffer[5];
          return;
        }
      }
    }
  }
}

// 計算絕對濕度（用於 SGP30 補償）
uint32_t getAbsoluteHumidity(float temperature, float humidity) {
  const float absoluteHumidity = 216.7f * ((humidity / 100.0f) * 6.112f * exp((17.62f * temperature) / (243.12f + temperature)) / (273.15f + temperature));
  const uint32_t absoluteHumidityScaled = static_cast<uint32_t>(1000.0f * absoluteHumidity);
  return absoluteHumidityScaled;
}

// 顯示感測器數據
void printSensorData() {
  Serial.println("\n=== 感測器數據 ===");
  Serial.print("溫度: "); Serial.print(temperature); Serial.println(" °C");
  Serial.print("濕度: "); Serial.print(humidity); Serial.println(" %");
  Serial.print("TVOC: "); Serial.print(tvoc); Serial.println(" ppb");
  Serial.print("eCO2: "); Serial.print(co2); Serial.println(" ppm");
  Serial.print("PM2.5: "); Serial.print(pm25); Serial.println(" μg/m³");
  Serial.print("HCHO: "); Serial.print(hcho); Serial.println(" mg/m³");
  Serial.println("==================");
}

// 上傳數據到伺服器
void uploadData() {
  if (WiFi.status() == WL_CONNECTED) {
    WiFiClient client;
    HTTPClient http;
    
    // 建立 POST 資料
    String postData = "temperature=" + String(temperature) +
                     "&humidity=" + String(humidity) +
                     "&tvoc=" + String(tvoc) +
                     "&co2=" + String(co2) +
                     "&pm25=" + String(pm25) +
                     "&hcho=" + String(hcho);
    
    http.begin(client, serverName);
    http.addHeader("Content-Type", "application/x-www-form-urlencoded");
    
    int httpResponseCode = http.POST(postData);
    
    if (httpResponseCode > 0) {
      Serial.print("HTTP 回應碼: ");
      Serial.println(httpResponseCode);
      String response = http.getString();
      Serial.println("伺服器回應: " + response);
    } else {
      Serial.print("上傳失敗，錯誤: ");
      Serial.println(httpResponseCode);
    }
    
    http.end();
  } else {
    Serial.println("WiFi 未連接！");
    connectWiFi();  // 嘗試重新連接
  }
}

// MQTT 重新連接函數
void reconnectMQTT() {
  // 嘗試連接 MQTT
  while (!mqttClient.connected()) {
    Serial.print("連接到 MQTT Broker...");
    
    // 產生隨機客戶端 ID
    String clientId = "ESP8266_ST426_";
    clientId += String(random(0xffff), HEX);
    
    if (mqttClient.connect(clientId.c_str(), mqtt_user, mqtt_password)) {
      Serial.println("已連接！");
    } else {
      Serial.print("連接失敗，狀態碼: ");
      Serial.print(mqttClient.state());
      Serial.println(" 5秒後重試...");
      delay(5000);
    }
  }
}

// 發布資料到 MQTT
void publishMQTT() {
  if (mqttClient.connected()) {
    // 建立 JSON 格式的資料
    String payload = "{\"Temperature\":" + String(temperature, 2) +
                    ",\"Humidity\":" + String(humidity, 2) +
                    ",\"TVOC\":" + String(tvoc) +
                    ",\"eCO2\":" + String(co2) + "}";
    
    // 發布到 MQTT 主題
    if (mqttClient.publish(mqtt_topic, payload.c_str())) {
      Serial.println("MQTT 發布成功！");
      Serial.println("主題: " + String(mqtt_topic));
      Serial.println("訊息: " + payload);
    } else {
      Serial.println("MQTT 發布失敗！");
    }
  } else {
    Serial.println("MQTT 未連接！");
  }
}
