<?php
require 'api.php';
postOnly();
$userId = currentUser($conn);
$title = taskTitle();

$stmt = $conn->prepare('INSERT INTO tasks (user_id, title) VALUES (?, ?)');
$stmt->bind_param('is', $userId, $title);
$stmt->execute();

reply(['success' => true, 'message' => 'Task added'], 201);
