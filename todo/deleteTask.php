<?php
require 'api.php';
postOnly();
$userId = currentUser($conn);
$id = taskId();

$stmt = $conn->prepare('DELETE FROM tasks WHERE id = ? AND user_id = ?');
$stmt->bind_param('ii', $id, $userId);
$stmt->execute();

if ($stmt->affected_rows == 0) {
    reply(['success' => false, 'message' => 'Task not found'], 404);
}
reply(['success' => true, 'message' => 'Task deleted']);
