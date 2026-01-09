<?php
/*
 * 空氣品質資料接收與儲存
 * 接收來自 ESP8266 的感測器數據並存入 MySQL 資料庫
 */

// 設定時區為台灣
date_default_timezone_set('Asia/Taipei');

// 資料庫連接設定
$servername = "localhost";
$username = "root";              // 修改為你的資料庫使用者名稱
$password = "";                  // 修改為你的資料庫密碼
$dbname = "aiot_air";

// 建立連接
$conn = new mysqli($servername, $username, $password, $dbname);

// 檢查連接
if ($conn->connect_error) {
    die("連接失敗: " . $conn->connect_error);
}

// 設定字元編碼
$conn->set_charset("utf8");

// 接收 POST 資料
if ($_SERVER["REQUEST_METHOD"] == "POST") {
    $temperature = isset($_POST['temperature']) ? floatval($_POST['temperature']) : 0;
    $humidity = isset($_POST['humidity']) ? floatval($_POST['humidity']) : 0;
    $tvoc = isset($_POST['tvoc']) ? intval($_POST['tvoc']) : 0;
    $co2 = isset($_POST['co2']) ? intval($_POST['co2']) : 0;
    $pm25 = isset($_POST['pm25']) ? intval($_POST['pm25']) : 0;
    $hcho = isset($_POST['hcho']) ? floatval($_POST['hcho']) : 0;
    
    // 取得當前時間戳和日期時間
    $timestamp = time();
    $datetime = date('Y-m-d H:i:s');
    
    // 準備 SQL 語句（使用預處理語句防止 SQL 注入）
    $stmt = $conn->prepare("INSERT INTO history (temperature, humidity, tvoc, co2, pm25, hcho, timestamp, datetime) VALUES (?, ?, ?, ?, ?, ?, ?, ?)");
    $stmt->bind_param("ddiiidis", $temperature, $humidity, $tvoc, $co2, $pm25, $hcho, $timestamp, $datetime);
    
    // 執行語句
    if ($stmt->execute()) {
        echo "資料儲存成功！ID: " . $stmt->insert_id;
        
        // 記錄到日誌
        error_log(date('[Y-m-d H:i:s]') . " 新資料: T=$temperature°C, H=$humidity%, TVOC=$tvoc, CO2=$co2, PM2.5=$pm25\n", 3, "data_log.txt");
    } else {
        echo "錯誤: " . $stmt->error;
    }
    
    $stmt->close();
} else {
    echo "僅接受 POST 請求";
}

$conn->close();
?>
