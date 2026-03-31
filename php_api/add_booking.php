<?php

header("Content-Type: application/json");
include "condb.php";

$id = $_POST['id'];
$eq_name = $_POST['eq_name'];
$num = $_POST['num'];
$detail = $_POST['detail'];

////////////////////////////////////////////////////
// CHECK TIME CONFLICT
////////////////////////////////////////////////////

$sql_check = "SELECT * FROM equipment
WHERE id = :id
AND booking_date = :booking_date
AND start_time < :end_time
AND end_time > :start_time";

$stmt = $conn->prepare($sql_check);

$stmt->bindParam(":id",$id);
$stmt->bindParam(":booking_date",$booking_date);
$stmt->bindParam(":start_time",$start_time);
$stmt->bindParam(":end_time",$end_time);

$stmt->execute();

if($stmt->rowCount() > 0){

    echo json_encode([
        "status"=>"unavailable",
        "message"=>"ห้องไม่ว่าง เวลาซ้อนกัน"
    ]);

    exit;
}

////////////////////////////////////////////////////
// INSERT BOOKING
////////////////////////////////////////////////////

$sql = "INSERT INTO equipment
(id,eq_name,num,detail)
VALUES
(:id,:eq_name,:num,:detail)";

$stmt = $conn->prepare($sql);

$stmt->bindParam(":id",$id);
$stmt->bindParam(":eq_name",$eq_name);
$stmt->bindParam(":num",$num);
$stmt->bindParam(":detail",$detail);
if($stmt->execute()){

    echo json_encode([
        "status"=>"success"
    ]);

}else{

    echo json_encode([
        "status"=>"error"
    ]);

}

?>