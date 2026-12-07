<?php
require 'api.php';
postOnly();

$username = trim($_POST['username'] ?? '');
$password = $_POST['password'] ?? '';

$stmt = $conn->prepare('SELECT * FROM users WHERE username = ?');
$stmt->bind_param('s', $username);
$stmt->execute();
$user = $stmt->get_result()->fetch_assoc();

if (!$user || !password_verify($password, $user['password'])) {
    reply(['success' => false, 'message' => 'Login failed'], 401);
}

$token = bin2hex(random_bytes(32));
$hash = hash('sha256', $token);
$id = (int)$user['id'];

$stmt = $conn->prepare('UPDATE users SET token_hash = ? WHERE id = ?');
$stmt->bind_param('si', $hash, $id);
$stmt->execute();

reply(['success' => true, 'user' => [
    'id' => $id,
    'username' => $user['username'],
    'email' => $user['email'],
    'token' => $token
]]);
