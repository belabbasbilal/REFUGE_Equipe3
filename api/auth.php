<?php
require_once __DIR__ . '/config.php';

$secure = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off');
session_set_cookie_params([
    'lifetime' => 0,
    'path' => '/',
    'domain' => '',
    'secure' => $secure,
    'httponly' => true,
    'samesite' => 'Strict',
]);
if (session_status() !== PHP_SESSION_ACTIVE) {
    session_start();
}

if (empty($_SESSION['csrf_token'])) {
    $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
}

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    echo json_encode([
        'connecte' => !empty($_SESSION['user']),
        'user' => $_SESSION['user'] ?? null,
        'csrf_token' => $_SESSION['csrf_token'],
    ], JSON_UNESCAPED_UNICODE);
    exit;
}

if ($method === 'POST') {
    $data = json_decode(file_get_contents('php://input'), true) ?: $_POST;
    $action = $data['action'] ?? 'login';

    if ($action === 'logout') {
        $_SESSION = [];
        session_destroy();
        echo json_encode(['ok' => true]);
        exit;
    }

    $email = strtolower(trim($data['email'] ?? ''));
    $mdp = (string)($data['mot_de_passe'] ?? '');

    if ($email === '' || $mdp === '') {
        http_response_code(400);
        echo json_encode(['erreur' => 'Email et mot de passe requis']);
        exit;
    }

    $stmt = $pdo->prepare(
        "SELECT id, nom, email, mot_de_passe, role, statut
         FROM utilisateurs WHERE email = :email LIMIT 1"
    );
    $stmt->execute([':email' => $email]);
    $user = $stmt->fetch();

    if (!$user || !password_verify($mdp, $user['mot_de_passe'])) {
        http_response_code(401);
        echo json_encode(['erreur' => 'Identifiants invalides']);
        exit;
    }

    if (($user['statut'] ?? 'actif') !== 'actif') {
        http_response_code(403);
        echo json_encode(['erreur' => 'Compte non actif']);
        exit;
    }

    if (password_needs_rehash($user['mot_de_passe'], PASSWORD_ARGON2ID)) {
        $upd = $pdo->prepare("UPDATE utilisateurs SET mot_de_passe = :h WHERE id = :id");
        $upd->execute([
            ':h' => password_hash($mdp, PASSWORD_ARGON2ID),
            ':id' => $user['id'],
        ]);
    }

    session_regenerate_id(true);
    $_SESSION['user'] = [
        'id' => (int)$user['id'],
        'nom' => $user['nom'],
        'email' => $user['email'],
        'role' => $user['role'],
    ];

    echo json_encode([
        'ok' => true,
        'user' => $_SESSION['user'],
        'csrf_token' => $_SESSION['csrf_token'],
    ], JSON_UNESCAPED_UNICODE);
    exit;
}

http_response_code(405);
echo json_encode(['erreur' => 'Méthode non autorisée']);