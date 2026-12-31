<?php
if (session_status() !== PHP_SESSION_ACTIVE) {
    session_start();
}

function exiger_role(array $rolesAutorises): array {
    $user = $_SESSION['user'] ?? null;
    if (!$user || !in_array($user['role'], $rolesAutorises, true)) {
        http_response_code(401);
        echo json_encode(['erreur' => 'Authentification ou rôle insuffisant'], JSON_UNESCAPED_UNICODE);
        exit;
    }

    $method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
    if (!in_array($method, ['GET', 'HEAD', 'OPTIONS'], true)) {
        $token = $_SERVER['HTTP_X_CSRF_TOKEN'] ?? '';
        if (empty($_SESSION['csrf_token']) || !hash_equals($_SESSION['csrf_token'], $token)) {
            http_response_code(403);
            echo json_encode(['erreur' => 'Jeton CSRF invalide'], JSON_UNESCAPED_UNICODE);
            exit;
        }
    }

    return $user;
}