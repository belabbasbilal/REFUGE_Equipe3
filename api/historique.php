<?php
require_once __DIR__ . '/config.php';
require_once __DIR__ . '/auth_guard.php';

exiger_role(['admin']);

$sql = "SELECT h.id, h.date_modif AS date, c.nom AS centre, u.nom AS auteur, h.detail
        FROM historique h
        JOIN centres c ON c.id = h.centre_id
        LEFT JOIN utilisateurs u ON u.id = h.utilisateur_id
        ORDER BY h.date_modif DESC
        LIMIT 50";

$stmt = $pdo->query($sql);
echo json_encode($stmt->fetchAll(), JSON_UNESCAPED_UNICODE);