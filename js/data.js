const CENTRES = [
  {
    id: 1,
    nom: "Palais des Sports",
    adresse: "81 Rue Raymond Teisseire, 13009 Marseille",
    commune: "Marseille",
    lat: 43.2725,
    lng: 5.4022,
    cap_max: 300,
    places: 185,
    statut: "OUVERT",
    services: "Soins · Animaux OK · Accès PMR",
    maj: "06/12/2026 15:40"
  },
  {
    id: 2,
    nom: "Gymnase Charles Ehrmann",
    adresse: "155 Route de Grenoble, 06200 Nice",
    commune: "Nice",
    lat: 43.6785,
    lng: 7.2028,
    cap_max: 200,
    places: 64,
    statut: "OUVERT",
    services: "Soins · Accès PMR",
    maj: "06/12/2026 15:50"
  },
  {
    id: 3,
    nom: "Zénith Oméga — Hall d'accueil",
    adresse: "Boulevard Commandant Nicolas, 83000 Toulon",
    commune: "Toulon",
    lat: 43.1282,
    lng: 5.9321,
    cap_max: 250,
    places: 0,
    statut: "SATURE",
    services: "Animaux OK · Accès PMR",
    maj: "06/12/2026 15:30"
  },
  {
    id: 4,
    nom: "Salle Jean Dauguet",
    adresse: "Rue Ferdinand Palau, 33100 Bordeaux",
    commune: "Bordeaux",
    lat: 44.8442,
    lng: -0.5565,
    cap_max: 150,
    places: 92,
    statut: "OUVERT",
    services: "Soins · Animaux OK",
    maj: "06/12/2026 15:20"
  },
  {
    id: 5,
    nom: "Complexe des Collines",
    adresse: "Route du Faron, 83200 Toulon",
    commune: "Toulon",
    lat: 43.149,
    lng: 5.948,
    cap_max: 110,
    places: 70,
    statut: "MENACE",
    services: "Animaux OK",
    maj: "06/12/2026 15:55"
  }
];

const ALERTES = [
  {
    titre: "Fermeture Complexe des Collines (Toulon Nord)",
    texte: "Centre déclaré menacé par l'avancée du feu. Évacuation redirigée vers Marseille (Palais des Sports).",
    date: "06/12/2026 15:55"
  },
  {
    titre: "Consigne Sécurité Civile — Axes routiers",
    texte: "Laissez la priorité aux véhicules de secours. Ne vous dirigez pas vers un centre indiqué saturé ou fermé.",
    date: "06/12/2026 15:10"
  }
];

const COMPTES_ATTENTE = [
  { id: 1, nom: "Claire Moreau", structure: "Mairie de Nice", email: "c.moreau@ville-nice.fr" },
  { id: 2, nom: "Karim Benali", structure: "Protection Civile 13", email: "k.benali@pc13.org" }
];

const HISTORIQUE = [
  { date: "06/12/2026 15:55", centre: "Complexe des Collines (Toulon)", detail: "Statut passé à MENACE" },
  { date: "06/12/2026 15:50", centre: "Gymnase Charles Ehrmann (Nice)", detail: "Places : 80 -> 64 (OUVERT)" }
];