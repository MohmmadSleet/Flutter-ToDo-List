<?php
require 'api.php';
postOnly();
$userId = currentUser($conn);
$id = taskId();
$title = taskTitle();
checkTask($conn, $id, $userId);

$stmt = $conn->prepare('UPDATE tasks SET title = ? WHERE id = ? AND user_id = ?');
$stmt->bind_param('sii', $title, $id, $userId);
$stmt->execute();

reply(['success' => true, 'message' => 'Task updated']);
