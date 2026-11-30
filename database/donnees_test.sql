-- =====================================================================
--  GestionDuTournoi : données minimales de test
-- =====================================================================
--  À exécuter après le premier démarrage de l'application :
--      mysql -u root -p tournament_db < donnees_test.sql
--  Le script peut être relancé sans créer de doublons.
--
--  CONTENU : 4 clubs, 8 équipes de 6 joueurs (dont 1 capitaine), 1 tournoi.
--  COMPTES (mot de passe : Test1234!)
--    Organisateur : celui de application.properties
--    Capitaines   : capitaine1@test.ensam.ma ... capitaine8@test.ensam.ma
--    Joueurs      : joueur01@test.ensam.ma ...
--
--  SCÉNARIO : le tournoi « Coupe de test » a 6 inscriptions en attente.
--    1. Organisateur : valider les inscriptions.
--    2. Capitaines 7 et 8 : inscrire leur équipe (Robo Strikers, Servo Sharks) ; l'organisateur valide.
--    3. Organisateur : clôturer les inscriptions, lancer le tirage, saisir les résultats
--       des poules, générer la phase éliminatoire, saisir ses résultats, clôturer le tournoi.
--  Pour repartir de zéro : DROP DATABASE tournament_db; puis relancer l'application.
-- =====================================================================
SET NAMES utf8mb4;

-- Organisateur de secours (créé seulement si aucun organisateur n'existe)
INSERT INTO utilisateur (role, nom, prenom, email, mot_de_passe, mot_de_passe_temporaire, fonction)
SELECT 'ORGANISATEUR', 'Test', 'Organisateur', 'organisateur.test@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Responsable du service des sports'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM utilisateur WHERE role = 'ORGANISATEUR');
SET @orga := (SELECT id FROM utilisateur WHERE role = 'ORGANISATEUR' ORDER BY id LIMIT 1);

-- Clubs
INSERT IGNORE INTO club (nom) VALUES
  ('Club Informatique'),
  ('Club Génie Mécanique'),
  ('Club Génie Électrique'),
  ('Club Mécatronique');

-- Équipes
INSERT IGNORE INTO equipe (nom, club_id) VALUES
  ('IAGI Lions', (SELECT id FROM club WHERE nom = 'Club Informatique')),
  ('Data Warriors', (SELECT id FROM club WHERE nom = 'Club Informatique')),
  ('Mécha Titans', (SELECT id FROM club WHERE nom = 'Club Génie Mécanique')),
  ('Piston FC', (SELECT id FROM club WHERE nom = 'Club Génie Mécanique')),
  ('Voltage United', (SELECT id FROM club WHERE nom = 'Club Génie Électrique')),
  ('Ampère Stars', (SELECT id FROM club WHERE nom = 'Club Génie Électrique')),
  ('Robo Strikers', (SELECT id FROM club WHERE nom = 'Club Mécatronique')),
  ('Servo Sharks', (SELECT id FROM club WHERE nom = 'Club Mécatronique'));

-- Joueurs
INSERT IGNORE INTO utilisateur (role, nom, prenom, email, mot_de_passe, mot_de_passe_temporaire, poste, numero_maillot, est_capitaine, equipe_id) VALUES
  ('JOUEUR', 'Skalli', 'Yassine', 'joueur01@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Gardien', 1, 0, (SELECT id FROM equipe WHERE nom = 'IAGI Lions')),
  ('JOUEUR', 'El Amrani', 'Amine', 'joueur02@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Défenseur', 3, 0, (SELECT id FROM equipe WHERE nom = 'IAGI Lions')),
  ('JOUEUR', 'Lahlou', 'Youssef', 'joueur03@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Défenseur', 5, 0, (SELECT id FROM equipe WHERE nom = 'IAGI Lions')),
  ('JOUEUR', 'Cherkaoui', 'Omar', 'capitaine1@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Milieu', 10, 1, (SELECT id FROM equipe WHERE nom = 'IAGI Lions')),
  ('JOUEUR', 'Chraibi', 'Soufiane', 'joueur05@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Milieu', 8, 0, (SELECT id FROM equipe WHERE nom = 'IAGI Lions')),
  ('JOUEUR', 'Ouazzani', 'Nabil', 'joueur06@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Attaquant', 9, 0, (SELECT id FROM equipe WHERE nom = 'IAGI Lions')),
  ('JOUEUR', 'Tazi', 'Omar', 'joueur07@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Gardien', 1, 0, (SELECT id FROM equipe WHERE nom = 'Data Warriors')),
  ('JOUEUR', 'Benjelloun', 'Soufiane', 'joueur08@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Défenseur', 3, 0, (SELECT id FROM equipe WHERE nom = 'Data Warriors')),
  ('JOUEUR', 'Bennani', 'Nabil', 'joueur09@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Défenseur', 5, 0, (SELECT id FROM equipe WHERE nom = 'Data Warriors')),
  ('JOUEUR', 'Berrada', 'Ayoub', 'capitaine2@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Milieu', 10, 1, (SELECT id FROM equipe WHERE nom = 'Data Warriors')),
  ('JOUEUR', 'Benali', 'Ismail', 'joueur11@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Milieu', 8, 0, (SELECT id FROM equipe WHERE nom = 'Data Warriors')),
  ('JOUEUR', 'Fassi', 'Karim', 'joueur12@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Attaquant', 9, 0, (SELECT id FROM equipe WHERE nom = 'Data Warriors')),
  ('JOUEUR', 'Haddad', 'Ayoub', 'joueur13@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Gardien', 1, 0, (SELECT id FROM equipe WHERE nom = 'Mécha Titans')),
  ('JOUEUR', 'Idrissi', 'Ismail', 'joueur14@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Défenseur', 3, 0, (SELECT id FROM equipe WHERE nom = 'Mécha Titans')),
  ('JOUEUR', 'Mansouri', 'Karim', 'joueur15@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Défenseur', 5, 0, (SELECT id FROM equipe WHERE nom = 'Mécha Titans')),
  ('JOUEUR', 'Alaoui', 'Anas', 'capitaine3@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Milieu', 10, 1, (SELECT id FROM equipe WHERE nom = 'Mécha Titans')),
  ('JOUEUR', 'Skalli', 'Bilal', 'joueur17@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Milieu', 8, 0, (SELECT id FROM equipe WHERE nom = 'Mécha Titans')),
  ('JOUEUR', 'El Amrani', 'Hicham', 'joueur18@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Attaquant', 9, 0, (SELECT id FROM equipe WHERE nom = 'Mécha Titans')),
  ('JOUEUR', 'Lahlou', 'Anas', 'joueur19@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Gardien', 1, 0, (SELECT id FROM equipe WHERE nom = 'Piston FC')),
  ('JOUEUR', 'Cherkaoui', 'Bilal', 'joueur20@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Défenseur', 3, 0, (SELECT id FROM equipe WHERE nom = 'Piston FC')),
  ('JOUEUR', 'Chraibi', 'Hicham', 'joueur21@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Défenseur', 5, 0, (SELECT id FROM equipe WHERE nom = 'Piston FC')),
  ('JOUEUR', 'Ouazzani', 'Hamza', 'capitaine4@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Milieu', 10, 1, (SELECT id FROM equipe WHERE nom = 'Piston FC')),
  ('JOUEUR', 'Tazi', 'Reda', 'joueur23@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Milieu', 8, 0, (SELECT id FROM equipe WHERE nom = 'Piston FC')),
  ('JOUEUR', 'Benjelloun', 'Walid', 'joueur24@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Attaquant', 9, 0, (SELECT id FROM equipe WHERE nom = 'Piston FC')),
  ('JOUEUR', 'Bennani', 'Hamza', 'joueur25@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Gardien', 1, 0, (SELECT id FROM equipe WHERE nom = 'Voltage United')),
  ('JOUEUR', 'Berrada', 'Reda', 'joueur26@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Défenseur', 3, 0, (SELECT id FROM equipe WHERE nom = 'Voltage United')),
  ('JOUEUR', 'Benali', 'Walid', 'joueur27@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Défenseur', 5, 0, (SELECT id FROM equipe WHERE nom = 'Voltage United')),
  ('JOUEUR', 'Fassi', 'Mehdi', 'capitaine5@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Milieu', 10, 1, (SELECT id FROM equipe WHERE nom = 'Voltage United')),
  ('JOUEUR', 'Haddad', 'Yassine', 'joueur29@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Milieu', 8, 0, (SELECT id FROM equipe WHERE nom = 'Voltage United')),
  ('JOUEUR', 'Idrissi', 'Amine', 'joueur30@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Attaquant', 9, 0, (SELECT id FROM equipe WHERE nom = 'Voltage United')),
  ('JOUEUR', 'Mansouri', 'Mehdi', 'joueur31@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Gardien', 1, 0, (SELECT id FROM equipe WHERE nom = 'Ampère Stars')),
  ('JOUEUR', 'Alaoui', 'Yassine', 'joueur32@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Défenseur', 3, 0, (SELECT id FROM equipe WHERE nom = 'Ampère Stars')),
  ('JOUEUR', 'Skalli', 'Amine', 'joueur33@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Défenseur', 5, 0, (SELECT id FROM equipe WHERE nom = 'Ampère Stars')),
  ('JOUEUR', 'El Amrani', 'Youssef', 'capitaine6@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Milieu', 10, 1, (SELECT id FROM equipe WHERE nom = 'Ampère Stars')),
  ('JOUEUR', 'Lahlou', 'Omar', 'joueur35@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Milieu', 8, 0, (SELECT id FROM equipe WHERE nom = 'Ampère Stars')),
  ('JOUEUR', 'Cherkaoui', 'Soufiane', 'joueur36@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Attaquant', 9, 0, (SELECT id FROM equipe WHERE nom = 'Ampère Stars')),
  ('JOUEUR', 'Chraibi', 'Youssef', 'joueur37@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Gardien', 1, 0, (SELECT id FROM equipe WHERE nom = 'Robo Strikers')),
  ('JOUEUR', 'Ouazzani', 'Omar', 'joueur38@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Défenseur', 3, 0, (SELECT id FROM equipe WHERE nom = 'Robo Strikers')),
  ('JOUEUR', 'Tazi', 'Soufiane', 'joueur39@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Défenseur', 5, 0, (SELECT id FROM equipe WHERE nom = 'Robo Strikers')),
  ('JOUEUR', 'Benjelloun', 'Nabil', 'capitaine7@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Milieu', 10, 1, (SELECT id FROM equipe WHERE nom = 'Robo Strikers')),
  ('JOUEUR', 'Bennani', 'Ayoub', 'joueur41@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Milieu', 8, 0, (SELECT id FROM equipe WHERE nom = 'Robo Strikers')),
  ('JOUEUR', 'Berrada', 'Ismail', 'joueur42@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Attaquant', 9, 0, (SELECT id FROM equipe WHERE nom = 'Robo Strikers')),
  ('JOUEUR', 'Benali', 'Nabil', 'joueur43@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Gardien', 1, 0, (SELECT id FROM equipe WHERE nom = 'Servo Sharks')),
  ('JOUEUR', 'Fassi', 'Ayoub', 'joueur44@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Défenseur', 3, 0, (SELECT id FROM equipe WHERE nom = 'Servo Sharks')),
  ('JOUEUR', 'Haddad', 'Ismail', 'joueur45@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Défenseur', 5, 0, (SELECT id FROM equipe WHERE nom = 'Servo Sharks')),
  ('JOUEUR', 'Idrissi', 'Karim', 'capitaine8@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Milieu', 10, 1, (SELECT id FROM equipe WHERE nom = 'Servo Sharks')),
  ('JOUEUR', 'Mansouri', 'Anas', 'joueur47@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Milieu', 8, 0, (SELECT id FROM equipe WHERE nom = 'Servo Sharks')),
  ('JOUEUR', 'Alaoui', 'Bilal', 'joueur48@test.ensam.ma', '$2b$10$ZcV5VKs3eZO7iWfX3LVbZuUje15GOnP3fjDdqKbBRHSdEy3GRBE5a', 0, 'Attaquant', 9, 0, (SELECT id FROM equipe WHERE nom = 'Servo Sharks'));

-- Tournoi (2 groupes, 2 qualifiés par groupe, matchs de 30 min entre 12h30 et 14h30)
INSERT IGNORE INTO tournoi (nom, sport, date_debut, date_fin, statut, nb_groupes, nb_qualifies_par_groupe,
                            duree_match_minutes, heure_ouverture, heure_fermeture, repos_minutes, score_forfait, organisateur_id)
VALUES ('Coupe de test', 'Football à 5', DATE_ADD(CURDATE(), INTERVAL 7 DAY), DATE_ADD(CURDATE(), INTERVAL 21 DAY),
        'INSCRIPTION_OUVERTE', 2, 2, 30, '12:30:00', '14:30:00', 0, 3, @orga);

-- Inscriptions en attente (6 équipes sur 8)
INSERT IGNORE INTO inscription (tournoi_id, equipe_id, statut, date_inscription) VALUES
  ((SELECT id FROM tournoi WHERE nom = 'Coupe de test'), (SELECT id FROM equipe WHERE nom = 'IAGI Lions'), 'EN_ATTENTE', CURDATE()),
  ((SELECT id FROM tournoi WHERE nom = 'Coupe de test'), (SELECT id FROM equipe WHERE nom = 'Data Warriors'), 'EN_ATTENTE', CURDATE()),
  ((SELECT id FROM tournoi WHERE nom = 'Coupe de test'), (SELECT id FROM equipe WHERE nom = 'Mécha Titans'), 'EN_ATTENTE', CURDATE()),
  ((SELECT id FROM tournoi WHERE nom = 'Coupe de test'), (SELECT id FROM equipe WHERE nom = 'Piston FC'), 'EN_ATTENTE', CURDATE()),
  ((SELECT id FROM tournoi WHERE nom = 'Coupe de test'), (SELECT id FROM equipe WHERE nom = 'Voltage United'), 'EN_ATTENTE', CURDATE()),
  ((SELECT id FROM tournoi WHERE nom = 'Coupe de test'), (SELECT id FROM equipe WHERE nom = 'Ampère Stars'), 'EN_ATTENTE', CURDATE());