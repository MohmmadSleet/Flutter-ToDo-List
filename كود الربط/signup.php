<?php
require 'api.php';
postOnly();

$username = trim($_POST['username'] ?? '');
$email = trim($_POST['email'] ?? '');
$password = $_POST['password'] ?? '';

if ($username === '' || mb_strlen($username) > 100 ||
    !filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 150 ||
    strlen($password) < 8 || strlen($password) > 72) {
    reply(['success' => false, 'message' => 'Check your details'], 400);
}

$hash = password_hash($password, PASSWORD_DEFAULT);
$stmt = $conn->prepare('INSERT INTO users (username, email, password) VALUES (?, ?, ?)');
$stmt->bind_param('sss', $username, $email, $hash);

try {
    $stmt->execute();
} catch (mysqli_sql_exception $e) {
    if ($e->getCode() == 1062) {
        reply(['success' => false, 'message' => 'Username or email already exists'], 409);
    }
    throw $e;
}
reply(['success' => true, 'message' => 'Account created'], 201);
