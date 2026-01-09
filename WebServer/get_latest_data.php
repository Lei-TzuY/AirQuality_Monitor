<?php
/*
 * 取得最新一筆資料
 */

// 資料庫連接設定
$servername = "localhost";
$username = "root";
$password = "";
$dbname = "aiot_air";

// 建立連接
$conn = new mysqli($servername, $username, $password, $dbname);

// 檢查連接
if ($conn->connect_error) {
    die(json_encode(['success' => false, 'error' => '連接失敗']));
}

$conn->set_charset("utf8");

// 查詢最新一筆資料
$sql = "SELECT * FROM history ORDER BY id DESC LIMIT 1";
$result = $conn->query($sql);

if ($result->num_rows > 0) {
    $row = $result->fetch_assoc();
    echo json_encode([
        'success' => true,
        'data' => [
            'id' => intval($row['id']),
            'temperature' => floatval($row['temperature']),
            'humidity' => floatval($row['humidity']),
            'tvoc' => intval($row['tvoc']),
            'co2' => intval($row['co2']),
            'pm25' => intval($row['pm25']),
            'hcho' => floatval($row['hcho']),
            'timestamp' => intval($row['timestamp']),
            'datetime' => $row['datetime']
        ]
    ]);
} else {
    echo json_encode(['success' => false, 'error' => '無資料']);
}

$conn->close();
?>
