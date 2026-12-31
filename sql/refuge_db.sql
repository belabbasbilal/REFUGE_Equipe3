-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Hôte : 127.0.0.1
-- Généré le : mer. 30 déc. 2026 à 11:48
-- Version du serveur : 10.11.20-MariaDB
-- Version de PHP : 8.6.1

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de données : `refuge_db`
--

-- --------------------------------------------------------

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `historique`;
DROP TABLE IF EXISTS `alertes`;
DROP TABLE IF EXISTS `incidents`;
DROP TABLE IF EXISTS `centres`;
DROP TABLE IF EXISTS `utilisateurs`;

SET FOREIGN_KEY_CHECKS = 1;
--
-- Structure de la table `alertes`
--

CREATE TABLE `alertes` (
  `id` int(11) NOT NULL,
  `incident_id` int(11) DEFAULT NULL,
  `commune` varchar(100) DEFAULT NULL,
  `type_alerte` enum('information','recommandation','alerte','consigne') NOT NULL,
  `origine` varchar(120) NOT NULL,
  `message` text NOT NULL,
  `publie_le` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Déchargement des données de la table `alertes`
--

INSERT INTO `alertes` (`id`, `incident_id`, `commune`, `type_alerte`, `origine`, `message`, `publie_le`) VALUES
(1, NULL, 'Toulon', 'alerte', 'Préfecture / Équipe 3', 'Centre Complexe des Collines déclaré menacé par l\'avancée du feu. Évacuation redirigée vers Marseille (Palais des Sports).', '2026-12-30 11:32:12'),
(2, NULL, NULL, 'consigne', 'Sécurité Civile', 'Laissez la priorité aux véhicules de secours. Ne vous dirigez pas vers un centre indiqué saturé ou fermé.', '2026-12-30 11:32:12');

-- --------------------------------------------------------

--
-- Structure de la table `centres`
--

CREATE TABLE `centres` (
  `id` int(11) NOT NULL,
  `nom` varchar(150) NOT NULL,
  `adresse` varchar(200) NOT NULL,
  `commune` varchar(100) NOT NULL,
  `code_postal` varchar(10) NOT NULL,
  `latitude` decimal(9,6) NOT NULL,
  `longitude` decimal(9,6) NOT NULL,
  `capacite_max` int(11) NOT NULL,
  `places_dispo` int(11) NOT NULL,
  `etat` enum('OUVERT','FERME','COMPLET','MENACE') NOT NULL DEFAULT 'FERME',
  `pmr` tinyint(1) NOT NULL DEFAULT 0,
  `animaux` tinyint(1) NOT NULL DEFAULT 0,
  `sanitaires` tinyint(1) NOT NULL DEFAULT 1,
  `restauration` tinyint(1) NOT NULL DEFAULT 0,
  `maj_le` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Déchargement des données de la table `centres`
--

INSERT INTO `centres` (`id`, `nom`, `adresse`, `commune`, `code_postal`, `latitude`, `longitude`, `capacite_max`, `places_dispo`, `etat`, `pmr`, `animaux`, `sanitaires`, `restauration`, `maj_le`) VALUES
(1, 'Palais des Sports', '81 Rue Raymond Teisseire', 'Marseille', '13009', 43.272500, 5.402200, 300, 185, 'OUVERT', 1, 1, 1, 1, '2026-12-30 11:32:12'),
(2, 'Gymnase Charles Ehrmann', '155 Route de Grenoble', 'Nice', '06200', 43.678500, 7.202800, 200, 64, 'OUVERT', 1, 0, 1, 1, '2026-12-30 11:32:12'),
(3, 'Zénith Oméga — Hall d\'accueil', 'Boulevard Commandant Nicolas', 'Toulon', '83000', 43.128200, 5.932100, 250, 0, 'COMPLET', 1, 1, 1, 0, '2026-12-30 11:32:12'),
(4, 'Salle Jean Dauguet', 'Rue Ferdinand Palau', 'Bordeaux', '33100', 44.844200, -0.556500, 150, 92, 'OUVERT', 0, 1, 1, 1, '2026-12-30 11:32:12'),
(5, 'Complexe des Collines', 'Route du Faron', 'Toulon', '83200', 43.149000, 5.948000, 110, 70, 'MENACE', 0, 1, 1, 0, '2026-12-30 11:32:12'),
(6, 'Gymnase Jean Bouin', '12 Avenue de la République', 'Marseille', '13008', 43.261100, 5.394400, 180, 110, 'OUVERT', 1, 0, 1, 1, '2026-12-30 11:32:12'),
(7, 'Salle Vallier', '44 Boulevard Camille Flammarion', 'Marseille', '13004', 43.309200, 5.395800, 120, 0, 'COMPLET', 1, 1, 1, 0, '2026-12-30 11:32:12'),
(8, 'Palais Nikaïa Annexe', '405 Promenade des Anglais', 'Nice', '06200', 43.672100, 7.196500, 320, 210, 'OUVERT', 1, 1, 1, 1, '2026-12-30 11:32:12'),
(9, 'Gymnase du Parc', '8 Rue des Lilas', 'Nice', '06000', 43.704200, 7.268100, 90, 0, 'FERME', 0, 0, 1, 0, '2026-12-30 11:32:12'),
(10, 'Complexe Sportif du Port', '19 Quai Cronstadt', 'Toulon', '83000', 43.121500, 5.936400, 160, 85, 'OUVERT', 1, 0, 1, 1, '2026-12-30 11:32:12'),
(11, 'Salle des Fêtes du Mourillon', '3 Rue de la Paix', 'Toulon', '83000', 43.111800, 5.951200, 100, 42, 'OUVERT', 0, 1, 1, 0, '2026-12-30 11:32:12'),
(12, 'Gymnase Grand Parc', '22 Cours de Luze', 'Bordeaux', '33000', 44.857800, -0.578900, 140, 60, 'OUVERT', 1, 0, 1, 1, '2026-12-30 11:32:12'),
(13, 'Halle des Sports Bastide', '5 Place Stalingrad', 'Bordeaux', '33100', 44.841200, -0.562100, 220, 0, 'FERME', 1, 1, 1, 1, '2026-12-30 11:32:12'),
(14, 'Palais des Sports Gerland', '350 Avenue Jean Jaurès', 'Lyon', '69007', 45.724500, 4.832100, 350, 240, 'OUVERT', 1, 1, 1, 1, '2026-12-30 11:32:12'),
(15, 'Gymnase Mermoz', '14 Rue Jean Mermoz', 'Lyon', '69008', 45.736200, 4.871400, 130, 55, 'OUVERT', 0, 0, 1, 1, '2026-12-30 11:32:12'),
(16, 'Salle Polyvalente Vaise', '9 Rue de Bourgogne', 'Lyon', '69009', 45.781900, 4.805600, 110, 0, 'COMPLET', 1, 0, 1, 0, '2026-12-30 11:32:12'),
(17, 'Complexe Sportif Saint-Sauveur', '78 Avenue du Président Hoover', 'Lille', '59000', 50.629100, 3.071500, 210, 145, 'OUVERT', 1, 1, 1, 1, '2026-12-30 11:32:12'),
(18, 'Gymnase Wazemmes', '31 Rue Jules Guesde', 'Lille', '59000', 50.626400, 3.051200, 120, 70, 'OUVERT', 0, 0, 1, 0, '2026-12-30 11:32:12'),
(19, 'Salle des Sports Fives', '54 Rue Pierre Legrand', 'Lille', '59800', 50.638800, 3.089400, 150, 0, 'FERME', 1, 0, 1, 1, '2026-12-30 11:32:12'),
(20, 'Gymnase du Coliseum', 'Rue Caumartin', 'Amiens', '80000', 49.895400, 2.309800, 300, 190, 'OUVERT', 1, 0, 1, 1, '2026-12-30 11:32:12'),
(21, 'Salle des Fêtes Longueau', '18 Rue Henri Barbusse', 'Longueau', '80330', 49.872100, 2.354200, 120, 23, 'OUVERT', 1, 0, 1, 0, '2026-12-30 11:32:12'),
(22, 'Gymnase Municipal Cagny', '4 Chemin des Écoliers', 'Cagny', '80330', 49.869500, 2.388100, 250, 110, 'OUVERT', 0, 0, 1, 1, '2026-12-30 11:32:12'),
(23, 'École Zola', '11 Rue Émile Zola', 'Cagny', '80330', 49.871200, 2.391000, 60, 0, 'FERME', 0, 0, 1, 0, '2026-12-30 11:32:12'),
(24, 'Gymnase de la Salamandre', '2 Rue de la Gare', 'Creil', '60100', 49.258400, 2.471200, 170, 95, 'OUVERT', 1, 1, 1, 1, '2026-12-30 11:32:12'),
(25, 'Salle Guy Môquet', '15 Avenue Jules Uhry', 'Creil', '60100', 49.263100, 2.464500, 110, 48, 'OUVERT', 0, 0, 1, 0, '2026-12-30 11:32:12'),
(26, 'Gymnase Jean Vilar', '3 Rue Pasteur', 'Nogent-sur-Oise', '60180', 49.275200, 2.470100, 140, 82, 'OUVERT', 1, 0, 1, 1, '2026-12-30 11:32:12'),
(27, 'Complexe Sportif Montataire', '20 Rue Louise Michel', 'Montataire', '60160', 49.254900, 2.435600, 160, 0, 'COMPLET', 1, 1, 1, 1, '2026-12-30 11:32:12'),
(28, 'Palais des Sports Beaulieu', '5 Rue de la Convention', 'Nantes', '44200', 47.204100, -1.541800, 280, 165, 'OUVERT', 1, 1, 1, 1, '2026-12-30 11:32:12'),
(29, 'Gymnase Mangin', '12 Boulevard Gaston Serpette', 'Nantes', '44000', 47.211500, -1.571200, 125, 50, 'OUVERT', 0, 0, 1, 0, '2026-12-30 11:32:12'),
(30, 'Halle Tony Garnier Annexe', '84 Boulevard Yves Farge', 'Lyon', '69007', 45.728900, 4.824500, 260, 130, 'OUVERT', 1, 1, 1, 1, '2026-12-30 11:32:12'),
(31, 'Gymnase Colette Besson', '6 Allée de la Bourgonnette', 'Rennes', '35000', 48.106400, -1.682100, 150, 88, 'OUVERT', 1, 0, 1, 1, '2026-12-30 11:32:12'),
(32, 'Salle Liberté Villejean', '29 Cours Kennedy', 'Rennes', '35000', 48.121900, -1.709400, 190, 0, 'FERME', 1, 1, 1, 1, '2026-12-30 11:32:12'),
(33, 'Palais des Sports André Brouat', '3 Rue Pierre Laplace', 'Toulouse', '31000', 43.611800, 1.437500, 270, 150, 'OUVERT', 1, 0, 1, 1, '2026-12-30 11:32:12'),
(34, 'Gymnase Compans-Caffarelli', '10 Esplanade Compans', 'Toulouse', '31000', 43.610200, 1.432900, 135, 62, 'OUVERT', 0, 1, 1, 0, '2026-12-30 11:32:12'),
(35, 'Salle des Fêtes Antigone', '16 Rue de la République', 'Montpellier', '34000', 43.608900, 3.889100, 160, 75, 'OUVERT', 1, 0, 1, 1, '2026-12-30 11:32:12'),
(36, 'Gymnase Bougnol', '42 Avenue de Lodève', 'Montpellier', '34070', 43.616400, 3.854200, 115, 0, 'COMPLET', 0, 0, 1, 0, '2026-12-30 11:32:12'),
(37, 'Complexe Sportif du Tivoli', '18 Rue du Tivoli', 'Strasbourg', '67000', 48.591200, 7.768400, 200, 120, 'OUVERT', 1, 1, 1, 1, '2026-12-30 11:32:12'),
(38, 'Gymnase Cronenbourg', '7 Rue de la Charmille', 'Strasbourg', '67200', 48.596800, 7.721900, 130, 64, 'OUVERT', 0, 0, 1, 0, '2026-12-30 11:32:12'),
(39, 'Salle des Sports du Phare', '11 Avenue Jean Moulin', 'Le Havre', '76600', 49.498100, 0.126500, 180, 90, 'OUVERT', 1, 0, 1, 1, '2026-12-30 11:32:12'),
(40, 'Gymnase Caucriauville', '25 Rue Pierre Farcis', 'Le Havre', '76620', 49.506400, 0.168200, 105, 0, 'FERME', 0, 1, 1, 0, '2026-12-30 11:32:12'),
(41, 'Palais des Sports de la Rotonde', '3 Rue des Alliés', 'Grenoble', '38100', 45.177800, 5.714900, 240, 135, 'OUVERT', 1, 1, 1, 1, '2026-12-30 11:32:12'),
(42, 'Gymnase Vaucanson', '19 Rue Vaucanson', 'Grenoble', '38000', 45.193200, 5.729100, 110, 44, 'OUVERT', 0, 0, 1, 0, '2026-12-30 11:32:12'),
(43, 'Salle Polyvalente Bellegarde', '14 Avenue de la Libération', 'Dijon', '21000', 47.316800, 5.054200, 145, 78, 'OUVERT', 1, 0, 1, 1, '2026-12-30 11:32:12'),
(44, 'Gymnase Fontaine-d\'Ouche', '6 Rue du Chêne', 'Dijon', '21000', 47.319500, 5.008900, 125, 0, 'COMPLET', 1, 1, 1, 0, '2026-12-30 11:32:12'),
(45, 'Complexe Sportif de la Source', '2 Avenue du Loiret', 'Orléans', '45100', 47.834200, 1.932400, 195, 112, 'OUVERT', 1, 0, 1, 1, '2026-12-30 11:32:12'),
(46, 'Gymnase Jean Zay', '8 Rue Jean Zay', 'Orléans', '45000', 47.902100, 1.908500, 100, 39, 'OUVERT', 0, 1, 1, 0, '2026-12-30 11:32:12'),
(47, 'Salle des Sports Rivesaltes', '12 Avenue de la Gare', 'Perpignan', '66000', 42.705400, 2.895100, 155, 84, 'OUVERT', 1, 0, 1, 1, '2026-12-30 11:32:12'),
(48, 'Gymnase Moulin-à-Vent', '30 Rue Paul Roca', 'Perpignan', '66000', 42.681200, 2.884300, 115, 0, 'FERME', 0, 1, 1, 0, '2026-12-30 11:32:12'),
(49, 'Palais des Sports Bercy Sud', '4 Rue de la Solidarité', 'Reims', '51100', 49.248900, 4.036200, 230, 140, 'OUVERT', 1, 1, 1, 1, '2026-12-30 11:32:12'),
(50, 'Gymnase Croix-Rouge', '17 Avenue du Général Eisenhower', 'Reims', '51100', 49.236400, 4.009800, 140, 68, 'OUVERT', 1, 0, 1, 0, '2026-12-30 11:32:12');

-- --------------------------------------------------------

--
-- Structure de la table `incidents`
--

CREATE TABLE `incidents` (
  `id` int(11) NOT NULL,
  `reference` varchar(50) NOT NULL,
  `titre` varchar(150) NOT NULL,
  `type_incident` varchar(80) NOT NULL,
  `description` text DEFAULT NULL,
  `niveau` enum('faible','moyen','eleve','critique') NOT NULL DEFAULT 'moyen',
  `commune` varchar(100) NOT NULL,
  `latitude` decimal(9,6) NOT NULL,
  `longitude` decimal(9,6) NOT NULL,
  `rayon_m` int(11) NOT NULL DEFAULT 1000,
  `etat` enum('actif','termine') NOT NULL DEFAULT 'actif',
  `date_debut` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `utilisateurs`
--

CREATE TABLE `utilisateurs` (
  `id` int(11) NOT NULL,
  `nom` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `structure_nom` varchar(120) DEFAULT NULL,
  `mot_de_passe` varchar(255) NOT NULL,
  `role` enum('agent','admin') NOT NULL DEFAULT 'agent',
  `statut` enum('en_attente','actif','bloque') NOT NULL DEFAULT 'actif',
  `cree_le` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Déchargement des données de la table `utilisateurs`
--

INSERT INTO `utilisateurs` (`id`, `nom`, `email`, `structure_nom`, `mot_de_passe`, `role`, `statut`, `cree_le`) VALUES
(1, 'Admin REFUGE', 'admin@refuge-eq3.fr', 'Préfecture / Équipe 3', '$argon2id$v=19$m=65536,t=4,p=1$c29tZXNhbHQ$hash_a_remplacer', 'admin', 'actif', '2026-12-30 11:40:08');

--
-- Index pour les tables déchargées
--

--
-- Index pour la table `alertes`
--
ALTER TABLE `alertes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `incident_id` (`incident_id`);

--
-- Index pour la table `centres`
--
ALTER TABLE `centres`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `incidents`
--
ALTER TABLE `incidents`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `reference` (`reference`);

--
-- Index pour la table `utilisateurs`
--
ALTER TABLE `utilisateurs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT pour les tables déchargées
--

--
-- AUTO_INCREMENT pour la table `alertes`
--
ALTER TABLE `alertes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT pour la table `centres`
--
ALTER TABLE `centres`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=51;

--
-- AUTO_INCREMENT pour la table `incidents`
--
ALTER TABLE `incidents`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `utilisateurs`
--
ALTER TABLE `utilisateurs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Contraintes pour les tables déchargées
--

--
-- Contraintes pour la table `alertes`
--
ALTER TABLE `alertes`
  ADD CONSTRAINT `alertes_ibfk_1` FOREIGN KEY (`incident_id`) REFERENCES `incidents` (`id`) ON DELETE SET NULL;
COMMIT;

  
-- Structure de la table `historique`

  CREATE TABLE `historique` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `centre_id` int(11) NOT NULL,
  `utilisateur_id` int(11) DEFAULT NULL,
  `ancien_etat` varchar(20) DEFAULT NULL,
  `nouvel_etat` varchar(20) NOT NULL,
  `anciennes_places` int(11) DEFAULT NULL,
  `nouvelles_places` int(11) NOT NULL,
  `detail` varchar(255) DEFAULT NULL,
  `date_modif` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `centre_id` (`centre_id`),
  KEY `utilisateur_id` (`utilisateur_id`),
  CONSTRAINT `historique_ibfk_1` FOREIGN KEY (`centre_id`) REFERENCES `centres` (`id`) ON DELETE CASCADE,
  CONSTRAINT `historique_ibfk_2` FOREIGN KEY (`utilisateur_id`) REFERENCES `utilisateurs` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

UPDATE utilisateurs
SET mot_de_passe = '$argon2id$v=19$m=65536,t=4,p=1$UDc2bHF2YnNUbjZSWTBVSg$JRh4maJBXuOOGoagBBYwuleppfX11yTvWs7gSF0iCMs'
WHERE email = 'admin@refuge-eq3.fr';

INSERT INTO utilisateurs (nom, email, structure_nom, mot_de_passe, role, statut)
VALUES ('Gestionnaire Test', 'gest@refuge-eq3.fr', 'Mairie Test', '$argon2id$v=19$m=65536,t=4,p=1$UDc2bHF2YnNUbjZSWTBVSg$JRh4maJBXuOOGoagBBYwuleppfX11yTvWs7gSF0iCMs', 'agent', 'actif');