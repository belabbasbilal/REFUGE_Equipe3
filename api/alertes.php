<?php
require_once __DIR__ . '/config.php';

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    $sql = "SELECT id, incident_id, commune, type_alerte, origine, message, publie_le
            FROM alertes";
    $params = [];
    if (!empty($_GET['commune'])) {
        $sql .= " WHERE commune = :commune OR commune IS NULL";
        $params[':commune'] = $_GET['commune'];
    }
    $sql .= " ORDER BY publie_le DESC";

    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    echo json_encode($stmt->fetchAll(), JSON_UNESCAPED_UNICODE);
    exit;
}

if ($method === 'POST') {
    require_once __DIR__ . '/auth_guard.php';
    exiger_role(['agent', 'admin']);

    $data = json_decode(file_get_contents('php://input'), true) ?: $_POST;

    $type = $data['type_alerte'] ?? 'information';
    $origine = trim($data['origine'] ?? 'Gestionnaire REFUGE');
    $message = trim($data['message'] ?? '');
    $commune = !empty($data['commune']) ? trim($data['commune']) : null;
    $incId = !empty($data['incident_id']) ? (int)$data['incident_id'] : null;

    $typesValides = ['information', 'recommandation', 'alerte', 'consigne'];
    if ($message === '' || !in_array($type, $typesValides, true)) {
        http_response_code(400);
        echo json_encode(['erreur' => 'Message ou type d\'alerte invalide']);
        exit;
    }

    $stmt = $pdo->prepare(
        "INSERT INTO alertes (incident_id, commune, type_alerte, origine, message)
         VALUES (:inc, :commune, :type, :origine, :msg)"
    );
    $stmt->execute([
        ':inc' => $incId, ':commune' => $commune, ':type' => $type,
        ':origine' => $origine, ':msg' => $message
    ]);

    http_response_code(201);
    echo json_encode(['id' => (int)$pdo->lastInsertId()], JSON_UNESCAPED_UNICODE);
    exit;
}

http_response_code(405);
echo json_encode(['erreur' => 'Méthode non autorisée']);