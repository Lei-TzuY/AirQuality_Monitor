<?php
/*
 * 取得歷史資料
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

// 取得查詢筆數
$limit = isset($_GET['limit']) ? intval($_GET['limit']) : 20;

// 查詢歷史資料
$sql = "SELECT * FROM history ORDER BY id DESC LIMIT ?";
$stmt = $conn->prepare($sql);
$stmt->bind_param("i", $limit);
$stmt->execute();
$result = $stmt->get_result();

$data = [];
while ($row = $result->fetch_assoc()) {
    $data[] = [
        'id' => intval($row['id']),
        'temperature' => floatval($row['temperature']),
        'humidity' => floatval($row['humidity']),
        'tvoc' => intval($row['tvoc']),
        'co2' => intval($row['co2']),
        'pm25' => intval($row['pm25']),
        'hcho' => floatval($row['hcho']),
        'timestamp' => intval($row['timestamp']),
        'datetime' => $row['datetime']
    ];
}

echo json_encode([
    'success' => true,
    'data' => $data,
    'count' => count($data)
]);

$stmt->close();
$conn->close();
?>
