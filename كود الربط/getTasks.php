<?php
require 'api.php';
$userId = currentUser($conn);

$stmt = $conn->prepare('SELECT id, title, completed FROM tasks WHERE user_id = ? ORDER BY id DESC');
$stmt->bind_param('i', $userId);
$stmt->execute();
$result = $stmt->get_result();

$tasks = [];
while ($row = $result->fetch_assoc()) {
    $row['id'] = (int)$row['id'];
    $row['completed'] = (bool)$row['completed'];
    $tasks[] = $row;
}
reply(['success' => true, 'tasks' => $tasks]);
