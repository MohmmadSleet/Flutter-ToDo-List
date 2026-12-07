<?php
header('Content-Type: application/json; charset=utf-8');
mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);

function reply($data, $status = 200) {
    http_response_code($status);
    echo json_encode($data, JSON_UNESCAPED_UNICODE);
    exit;
}

set_exception_handler(function ($e) {
    error_log($e->getMessage());
    reply(['success' => false, 'message' => 'Server error'], 500);
});

require 'connection.php';

function postOnly() {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        reply(['success' => false, 'message' => 'POST required'], 405);
    }
}

function currentUser($conn) {
    $token = $_SERVER['HTTP_X_SESSION_TOKEN'] ?? '';
    if (!preg_match('/^[a-f0-9]{64}$/', $token)) {
        reply(['success' => false, 'message' => 'Login required'], 401);
    }
    $hash = hash('sha256', $token);
    $stmt = $conn->prepare('SELECT id FROM users WHERE token_hash = ?');
    $stmt->bind_param('s', $hash);
    $stmt->execute();
    $user = $stmt->get_result()->fetch_assoc();
    if (!$user) {
        reply(['success' => false, 'message' => 'Login required'], 401);
    }
    return (int)$user['id'];
}

function taskId() {
    $id = filter_var($_POST['id'] ?? '', FILTER_VALIDATE_INT);
    if (!$id || $id < 1) {
        reply(['success' => false, 'message' => 'Invalid task'], 400);
    }
    return $id;
}

function taskTitle() {
    $title = trim($_POST['title'] ?? '');
    if ($title === '' || mb_strlen($title) > 255) {
        reply(['success' => false, 'message' => 'Invalid title'], 400);
    }
    return $title;
}

function checkTask($conn, $id, $userId) {
    $stmt = $conn->prepare('SELECT id FROM tasks WHERE id = ? AND user_id = ?');
    $stmt->bind_param('ii', $id, $userId);
    $stmt->execute();
    if (!$stmt->get_result()->fetch_assoc()) {
        reply(['success' => false, 'message' => 'Task not found'], 404);
    }
}
