<?php
require_once __DIR__ . '/config.php';

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    $sql = "SELECT id, reference, titre, type_incident, description, niveau, commune,
                   latitude AS lat, longitude AS lng, rayon_m, etat, date_debut
            FROM incidents";
    $params = [];
    if (!empty($_GET['etat'])) {
        $sql .= " WHERE etat = :etat";
        $params[':etat'] = $_GET['etat'];
    }
    $sql .= " ORDER BY date_debut DESC";

    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    echo json_encode($stmt->fetchAll(), JSON_UNESCAPED_UNICODE);
    exit;
}

if ($method === 'POST') {
    require_once __DIR__ . '/auth_guard.php';
    exiger_role(['agent', 'admin']);

    $data = json_decode(file_get_contents('php://input'), true) ?: $_POST;

    $titre = trim($data['titre'] ?? '');
    $type = trim($data['type_incident'] ?? 'Incendie');
    $description = trim($data['description'] ?? '');
    $niveau = $data['niveau'] ?? 'moyen';
    $commune = trim($data['commune'] ?? '');
    $lat = (float)($data['lat'] ?? 0);
    $lng = (float)($data['lng'] ?? 0);
    $rayon = max(100, (int)($data['rayon_m'] ?? 1500));

    if ($titre === '' || $commune === '') {
        http_response_code(400);
        echo json_encode(['erreur' => 'Titre et commune obligatoires']);
        exit;
    }

    // anti doublon
    $check = $pdo->prepare(
        "SELECT id, reference FROM incidents
         WHERE commune = :commune AND type_incident = :type AND etat = 'actif'
           AND date_debut >= DATE_SUB(NOW(), INTERVAL 6 HOUR)
         LIMIT 1"
    );
    $check->execute([':commune' => $commune, ':type' => $type]);
    if ($doublon = $check->fetch()) {
        http_response_code(409);
        echo json_encode([
            'erreur' => 'Incident similaire déjà actif dans ce secteur',
            'doublon' => $doublon
        ], JSON_UNESCAPED_UNICODE);
        exit;
    }

    $ref = 'INC-' . date('Y') . '-' . random_int(100, 999);
    $stmt = $pdo->prepare(
        "INSERT INTO incidents (reference, titre, type_incident, description, niveau, commune, latitude, longitude, rayon_m)
         VALUES (:ref, :titre, :type, :descr, :niveau, :commune, :lat, :lng, :rayon)"
    );
    $stmt->execute([
        ':ref' => $ref, ':titre' => $titre, ':type' => $type, ':descr' => $description,
        ':niveau' => $niveau, ':commune' => $commune, ':lat' => $lat, ':lng' => $lng, ':rayon' => $rayon
    ]);

    http_response_code(201);
    echo json_encode(['id' => (int)$pdo->lastInsertId(), 'reference' => $ref], JSON_UNESCAPED_UNICODE);
    exit;
}

http_response_code(405);
echo json_encode(['erreur' => 'Méthode non autorisée']);
