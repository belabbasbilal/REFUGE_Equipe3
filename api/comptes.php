<?php
require_once __DIR__ . '/config.php';
require_once __DIR__ . '/auth_guard.php';

$admin = exiger_role(['admin']);
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    $sql = "SELECT id, nom, email, structure_nom, role, statut, cree_le
            FROM utilisateurs";
    $params = [];

    if (!empty($_GET['statut'])) {
        $sql .= " WHERE statut = :statut";
        $params[':statut'] = $_GET['statut'];
    }

    $sql .= " ORDER BY FIELD(statut, 'en_attente', 'actif', 'bloque'), cree_le DESC";
    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);

    echo json_encode($stmt->fetchAll(), JSON_UNESCAPED_UNICODE);
    exit;
}

if ($method === 'POST') {
    $data = json_decode(file_get_contents('php://input'), true) ?: $_POST;
    $action = $data['action'] ?? 'create';

    if ($action === 'create') {
        $nom       = trim($data['nom'] ?? '');
        $email     = strtolower(trim($data['email'] ?? ''));
        $structure = trim($data['structure_nom'] ?? '');
        $role      = in_array($data['role'] ?? 'agent', ['agent', 'admin'], true) ? $data['role'] : 'agent';
        $mdp       = (string)($data['mot_de_passe'] ?? '');

        if ($nom === '' || !filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($mdp) < 8) {
            http_response_code(400);
            echo json_encode(['erreur' => 'Nom, email valide et mot de passe (8+ car.) requis']);
            exit;
        }

        $check = $pdo->prepare("SELECT id FROM utilisateurs WHERE email = :email LIMIT 1");
        $check->execute([':email' => $email]);
        if ($check->fetch()) {
            http_response_code(409);
            echo json_encode(['erreur' => 'Email déjà utilisé']);
            exit;
        }

        $hash = password_hash($mdp, PASSWORD_ARGON2ID);
        $stmt = $pdo->prepare(
            "INSERT INTO utilisateurs (nom, email, structure_nom, mot_de_passe, role, statut)
             VALUES (:nom, :email, :structure, :mdp, :role, 'actif')"
        );
        $stmt->execute([
            ':nom' => $nom,
            ':email' => $email,
            ':structure' => $structure !== '' ? $structure : null,
            ':mdp' => $hash,
            ':role' => $role,
        ]);

        http_response_code(201);
        echo json_encode(['id' => (int)$pdo->lastInsertId(), 'ok' => true], JSON_UNESCAPED_UNICODE);
        exit;
    }

    if ($action === 'statut' || $action === 'role') {
        $id = (int)($data['id'] ?? 0);
        if ($id <= 0) {
            http_response_code(400);
            echo json_encode(['erreur' => 'ID utilisateur invalide']);
            exit;
        }

        if ($id === (int)$admin['id'] && ($data['statut'] ?? '') === 'bloque') {
            http_response_code(400);
            echo json_encode(['erreur' => 'Impossible de bloquer ton propre compte admin']);
            exit;
        }

        if ($action === 'statut') {
            $statut = $data['statut'] ?? '';
            if (!in_array($statut, ['en_attente', 'actif', 'bloque'], true)) {
                http_response_code(400);
                echo json_encode(['erreur' => 'Statut invalide']);
                exit;
            }
            $stmt = $pdo->prepare("UPDATE utilisateurs SET statut = :statut WHERE id = :id");
            $stmt->execute([':statut' => $statut, ':id' => $id]);
        } else {
            $role = $data['role'] ?? '';
            if (!in_array($role, ['agent', 'admin'], true)) {
                http_response_code(400);
                echo json_encode(['erreur' => 'Rôle invalide']);
                exit;
            }
            $stmt = $pdo->prepare("UPDATE utilisateurs SET role = :role WHERE id = :id");
            $stmt->execute([':role' => $role, ':id' => $id]);
        }

        echo json_encode(['ok' => true], JSON_UNESCAPED_UNICODE);
        exit;
    }

    http_response_code(400);
    echo json_encode(['erreur' => 'Action inconnue']);
    exit;
}

http_response_code(405);
echo json_encode(['erreur' => 'Méthode non autorisée']);