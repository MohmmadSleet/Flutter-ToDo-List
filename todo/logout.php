<?php
require 'api.php';
postOnly();
$userId = currentUser($conn);
$hash = hash('sha256', $_SERVER['HTTP_X_SESSION_TOKEN']);

$stmt = $conn->prepare('UPDATE users SET token_hash = NULL WHERE id = ? AND token_hash = ?');
$stmt->bind_param('is', $userId, $hash);
$stmt->execute();

reply(['success' => true]);
