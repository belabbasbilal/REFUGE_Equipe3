<?php
require_once __DIR__ . '/config.php';

$sql = "SELECT
  id, nom, adresse, commune, code_postal,
  latitude, longitude,
  capacite_max, places_dispo,
  etat, pmr, animaux, sanitaires, restauration,
  maj_le
FROM centres";

$params = [];
$where = [];

if (!empty($_GET['commune'])) {
    $where[] = 'commune LIKE :commune';
    $params[':commune'] = '%' . $_GET['commune'] . '%';
}

if (!empty($_GET['exclure_fermes']) && $_GET['exclure_fermes'] === '1') {
    $where[] = "etat <> 'FERME'";
}

if ($where) {
    $sql .= ' WHERE ' . implode(' AND ', $where);
}

$sql .= ' ORDER BY commune ASC, nom ASC';

$stmt = $pdo->prepare($sql);
$stmt->execute($params);

echo json_encode($stmt->fetchAll(), JSON_UNESCAPED_UNICODE);