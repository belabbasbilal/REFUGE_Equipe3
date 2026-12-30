<?php
require_once __DIR__ . '/config.php';
require_once __DIR__ . '/auth_guard.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['erreur' => 'Méthode non autorisée'], JSON_UNESCAPED_UNICODE);
    exit;
}

// Seuls les agents et admins connectés (avec jeton CSRF) peuvent modifier/créer
$user = exiger_role(['agent', 'admin']);
$data = json_decode(file_get_contents('php://input'), true) ?: $_POST;

$etatsValides = ['OUVERT', 'FERME', 'COMPLET', 'MENACE'];
$id = (int)($data['id'] ?? 0);


// CAS 1 : MODIFICATION D'UN CENTRE EXISTANT

if ($id > 0) {
    // 1. Récupérer les anciennes valeurs du centre
    $stmt = $pdo->prepare("SELECT capacite_max, places_dispo, etat FROM centres WHERE id = :id LIMIT 1");
    $stmt->execute([':id' => $id]);
    $ancien = $stmt->fetch();

    if (!$ancien) {
        http_response_code(404);
        echo json_encode(['erreur' => 'Centre introuvable'], JSON_UNESCAPED_UNICODE);
        exit;
    }

    // 2. Préparer les nouvelles valeurs (on garde l'ancienne si non envoyée)
    $nouvellesPlaces = isset($data['places_dispo']) ? (int)$data['places_dispo'] : (int)$ancien['places_dispo'];
    $nouvellesPlaces = max(0, min((int)$ancien['capacite_max'], $nouvellesPlaces));

    $nouvelEtat = isset($data['etat']) ? strtoupper(trim($data['etat'])) : $ancien['etat'];
    if (!in_array($nouvelEtat, $etatsValides, true)) {
        http_response_code(400);
        echo json_encode(['erreur' => 'État invalide (OUVERT, FERME, COMPLET, MENACE)'], JSON_UNESCAPED_UNICODE);
        exit;
    }

    // Passage automatique à COMPLET s'il n'y a plus de places
    if ($nouvellesPlaces === 0 && $nouvelEtat === 'OUVERT') {
        $nouvelEtat = 'COMPLET';
    }

    $detail = "Places : {$ancien['places_dispo']} -> {$nouvellesPlaces} | État : {$ancien['etat']} -> {$nouvelEtat}";

    // 3. Transaction : on met à jour le centre ET on enregistre dans l'historique
    try {
        $pdo->beginTransaction();

        $upd = $pdo->prepare(
            "UPDATE centres SET places_dispo = :places, etat = :etat WHERE id = :id"
        );
        $upd->execute([
            ':places' => $nouvellesPlaces,
            ':etat'   => $nouvelEtat,
            ':id'     => $id,
        ]);

        $hist = $pdo->prepare(
            "INSERT INTO historique (centre_id, utilisateur_id, ancien_etat, nouvel_etat, anciennes_places, nouvelles_places, detail)
             VALUES (:centre_id, :user_id, :ancien_etat, :nouvel_etat, :anciennes_places, :nouvelles_places, :detail)"
        );
        $hist->execute([
            ':centre_id'        => $id,
            ':user_id'          => $user['id'],
            ':ancien_etat'      => $ancien['etat'],
            ':nouvel_etat'      => $nouvelEtat,
            ':anciennes_places' => $ancien['places_dispo'],
            ':nouvelles_places' => $nouvellesPlaces,
            ':detail'           => $detail,
        ]);

        $pdo->commit();
        echo json_encode(['ok' => true, 'places_dispo' => $nouvellesPlaces, 'etat' => $nouvelEtat], JSON_UNESCAPED_UNICODE);
        exit;
    } catch (PDOException $e) {
        $pdo->rollBack();
        http_response_code(500);
        echo json_encode(['erreur' => 'Erreur lors de la mise à jour'], JSON_UNESCAPED_UNICODE);
        exit;
    }
}


// CAS 2 : CRÉATION D'UN NOUVEAU CENTRE

$nom         = trim($data['nom'] ?? '');
$adresse     = trim($data['adresse'] ?? '');
$commune     = trim($data['commune'] ?? '');
$codePostal  = trim($data['code_postal'] ?? '');
$lat         = (float)($data['latitude'] ?? 0);
$lng         = (float)($data['longitude'] ?? 0);
$capMax      = max(1, (int)($data['capacite_max'] ?? 0));
$placesDispo = max(0, min($capMax, (int)($data['places_dispo'] ?? $capMax)));
$etat        = strtoupper(trim($data['etat'] ?? 'FERME'));
$pmr         = !empty($data['pmr']) ? 1 : 0;
$animaux     = !empty($data['animaux']) ? 1 : 0;
$sanitaires  = !empty($data['sanitaires']) ? 1 : 0;
$resto       = !empty($data['restauration']) ? 1 : 0;

if ($nom === '' || $adresse === '' || $commune === '' || !in_array($etat, $etatsValides, true)) {
    http_response_code(400);
    echo json_encode(['erreur' => 'Champs obligatoires manquants ou état invalide'], JSON_UNESCAPED_UNICODE);
    exit;
}

try {
    $pdo->beginTransaction();

    $ins = $pdo->prepare(
        "INSERT INTO centres (nom, adresse, commune, code_postal, latitude, longitude, capacite_max, places_dispo, etat, pmr, animaux, sanitaires, restauration)
         VALUES (:nom, :adresse, :commune, :cp, :lat, :lng, :cap, :places, :etat, :pmr, :animaux, :sanitaires, :resto)"
    );
    $ins->execute([
        ':nom'        => $nom,
        ':adresse'    => $adresse,
        ':commune'    => $commune,
        ':cp'         => $codePostal,
        ':lat'        => $lat,
        ':lng'        => $lng,
        ':cap'        => $capMax,
        ':places'     => $placesDispo,
        ':etat'       => $etat,
        ':pmr'        => $pmr,
        ':animaux'    => $animaux,
        ':sanitaires' => $sanitaires,
        ':resto'      => $resto,
    ]);

    $nouvelId = (int)$pdo->lastInsertId();

    $hist = $pdo->prepare(
        "INSERT INTO historique (centre_id, utilisateur_id, ancien_etat, nouvel_etat, anciennes_places, nouvelles_places, detail)
         VALUES (:centre_id, :user_id, NULL, :etat, NULL, :places, :detail)"
    );
    $hist->execute([
        ':centre_id' => $nouvelId,
        ':user_id'   => $user['id'],
        ':etat'      => $etat,
        ':places'    => $placesDispo,
        ':detail'    => "Création du centre ({$placesDispo}/{$capMax} places, {$etat})",
    ]);

    $pdo->commit();
    http_response_code(201);
    echo json_encode(['ok' => true, 'id' => $nouvelId], JSON_UNESCAPED_UNICODE);
} catch (PDOException $e) {
    $pdo->rollBack();
    http_response_code(500);
    echo json_encode(['erreur' => 'Erreur lors de la création'], JSON_UNESCAPED_UNICODE);
}