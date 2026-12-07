<?php
require 'api.php';
postOnly();
$userId = currentUser($conn);
$id = taskId();
$value = $_POST['completed'] ?? '';

if ($value !== '0' && $value !== '1') {
    reply(['success' => false, 'message' => 'Invalid status'], 400);
}
$completed = (int)$value;
checkTask($conn, $id, $userId);

$stmt = $conn->prepare('UPDATE tasks SET completed = ? WHERE id = ? AND user_id = ?');
$stmt->bind_param('iii', $completed, $id, $userId);
$stmt->execute();

reply(['success' => true, 'message' => 'Status updated']);
