Application REFUGE — Développement back-end et API

Équipe 3 : BELABBAS Bilal (G1), BOUHRAMECH Amine (G3-1), BRAGA Paulo (G3-1), CHANGA Amir (G1), HAMANI Anas (G4-2)

Avancement du projet :
- Schéma de l'application
- Implémentation partielle de l'arborescence fonctionnelle (Accueil, Espace Citoyens, Espace Gestionnaires, Espace Secours)
- Interfaces responsives mobile-first à contrastes élevés (HTML5 / CSS3)
- Début d'intégration de la cartographie interactive Leaflet / OpenStreetMap
- Mise en place du back-end PHP 8 (PDO) et de la base de données MySQL/MariaDB (refuge_db)
- Création de l'export SQL (sql/refuge_db.sql) contenant la structure des tables et 50 centres fictifs répartis sur 20 communes (plus les alertes initiales)
- Ajout de la table historique dans refuge_db pour tracer les modifications de centres (auteur, date, ancien/nouvel état et nombre de places)
- Création de l'API JSON dans /api/ :
  * config.php (connexion PDO et en-têtes JSON)
  * centres.php (récupération des centres avec filtres)
  * incidents.php (lecture et création d'incidents avec contrôle anti-doublon)
  * alertes.php (lecture et publication d'alertes)
  * auth.php et auth_guard.php (sessions PHP sécurisées, hachage Argon2id, jeton CSRF et contrôle des rôles)
  * comptes.php (gestion des comptes agents/admin, réservé au rôle admin)
  * centre_update.php (création et modification d'un centre avec transaction PDO, passage automatique à COMPLET à 0 place et enregistrement dans historique,     réservé aux rôles agent/admin)
  * historique.php (lecture de l'historique des modifications avec jointure sur centres et utilisateurs, réservé au rôle admin)

Prochaines étapes :
- Branchement du front-end (remplacement de js/data.js par des appels fetch() vers l'API)
- Étapes de vérification (tests des parcours Citoyen, Gestionnaire et Secours, contrôle de la persistance en BDD et de l'historique)
- Ajout des filtres par services (PMR, animaux, restauration), compteur de résultats et bouton de copie d'adresse sur citoyen.html
- Sécurisation des endpoints POST de alertes.php et incidents.php via auth_guard.php

Installation et lancement (en local avec XAMPP) :
1. Prérequis
   - Avoir XAMPP installé (Apache, PHP 8 et MySQL/MariaDB).

2. Placer le projet dans htdocs
   - Copier ou cloner le dossier REFUGE_Equipe3 dans :
     C:\xampp\htdocs\REFUGE_Equipe3

3. Démarrer les serveurs
   - Ouvrir le XAMPP Control Panel.
   - Cliquer sur "Start" pour Apache et MySQL (les deux doivent passer au vert).

4. Importer la base de données dans phpMyAdmin
   - Ouvrir http://localhost/phpmyadmin dans un navigateur.
   - Créer une base nommée refuge_db (si elle n'existe pas déjà) puis cliquer dessus dans la colonne de gauche.
   - Aller dans l'onglet "Importer".
   - Sélectionner le fichier sql/refuge_db.sql du projet.
   - Cliquer sur "Exécuter" en bas de page.
   - Vérifier que les tables (utilisateurs, centres, incidents, alertes, historique) apparaissent bien dans refuge_db.

