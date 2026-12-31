Application REFUGE — Développement back-end et API

Équipe 3 : BELABBAS Bilal (G1), BOUHRAMECH Amine (G3-1), BRAGA Paulo (G3-1), CHANGA Amir (G1), HAMANI Anas (G4-2)

Avancement du projet :
- Schéma de l'application et arborescence fonctionnelle (Accueil, Espace Citoyens, Espace Gestionnaires, Espace Secours)
- Interfaces responsives mobile-first à contrastes élevés (HTML5 / CSS3)
- Correction CSS (css/style.css) : correction du reset universel (*) et de la fermeture de la media query @media (max-width: 820px) avant footer
- Enrichissement de l'Espace Citoyens (citoyen.html) : ajout des filtres par services (PMR, animaux, restauration), du bouton Réinitialiser, du compteur de résultats en direct et du bouton Copier l'adresse (avec fallback presse-papiers)
- Intégration de la cartographie interactive Leaflet / OpenStreetMap
- Mise en place du back-end PHP 8 (PDO) et de la base de données MySQL/MariaDB (refuge_db)
- Création de l'export SQL (sql/refuge_db.sql) contenant la structure des tables, 50 centres fictifs répartis sur 20 communes, les alertes initiales et la table historique (auteur, date, ancien/nouvel état, places)
- Branchement du front-end sur l'API via fetch() (remplacement des données codées en dur), avec gestion des sessions, de l'authentification et du jeton CSRF (X-CSRF-Token)
- Création de l'API JSON dans /api/ :
  - config.php (connexion PDO et en-têtes JSON)
  - centres.php (récupération des centres avec filtres commune et exclure_fermes)
  - incidents.php (lecture publique et création d'incidents en POST protégée via auth_guard.php, avec contrôle anti-doublon)
  - alertes.php (lecture publique des alertes et publication protégée en POST via auth_guard.php)
  - auth.php et auth_guard.php (sessions PHP sécurisées, hachage Argon2id, jeton CSRF sur les écritures et contrôle des rôles exiger_role)
  - comptes.php (gestion des comptes agents/admin, réservé au rôle admin)
  - centre_update.php (modification et création côté admin avec transaction PDO, mise à jour de maj_le, passage automatique à COMPLET à 0 place et enregistrement dans historique, réservé aux rôles agent/admin)
  - historique.php (lecture de l'historique des modifications avec jointures sur centres et utilisateurs, réservé au rôle admin)

Vérifications effectuées :
- Parcours Citoyen (citoyen.html) : affichage dynamique des centres ouverts et des consignes/alertes depuis l'API
- Parcours Gestionnaire (gestionnaire.html) : connexion, sélection du centre, mise à jour des places/statuts en base et envoi de signalements/alertes
- Parcours Secours (secours.html) : authentification admin, carte départementale, déclaration de menace (MENACE), validation des comptes et consultation de l'historique

Prochaines étapes :
- Finalisation des comptes de démonstration / hachages Argon2id dans sql/refuge_db.sql pour le partage en équipe (et suppression de tout script temporaire de génération de hash)
- Tests fonctionnels et de sécurité (401/403/201 sur alertes.php et incidents.php, vérification du X-CSRF-Token et des filtres sur citoyen.html)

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

5. Accéder à l'application
  - Ouvrir http://localhost/REFUGE_Equipe3/ (pas en file://).

6. Comptes de test (démonstration locale)
  - Compte Admin (Espace Secours) : admin@refuge-eq3.fr / 1234
  - Compte Gestionnaire (Espace Gestionnaires) : gest@refuge-eq3.fr / 1234
