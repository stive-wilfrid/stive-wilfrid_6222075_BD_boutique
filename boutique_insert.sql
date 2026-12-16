SET search_path TO boutique;

-- Succursales
INSERT INTO Boutique (code, nom, adresse, ville, telephone)
VALUES ('B01', 'Éclat Drummondville', '215 rue Lindsay', 'Drummondville', '819-555-0101'),
       ('B02', 'Éclat Montréal Centre', '1450 rue Sainte-Catherine Ouest', 'Montréal', '514-555-0102'),
       ('B03', 'Éclat Québec', '2700 boulevard Laurier', 'Québec', '418-555-0103'),
       ('B04', 'Éclat Sherbrooke', '3050 boulevard de Portland', 'Sherbrooke', '819-555-0104'),
       ('B05', 'Éclat Trois-Rivières', '4225 boulevard des Forges', 'Trois-Rivières', '819-555-0105');

-- Catégories (mêmes valeurs que l'enum Categorie de l'application)
INSERT INTO Categorie (nom, libelle)
VALUES ('maquillage', 'Maquillage'),
       ('soins_visage', 'Soins du visage'),
       ('soins_corps', 'Soins du corps'),
       ('soins_cheveux', 'Soins des cheveux'),
       ('parfums', 'Parfums'),
       ('accessoires', 'Accessoires');

-- Clients inscrits au programme de fidélité
INSERT INTO Client (nom, prenom, email, telephone, date_inscription)
VALUES ('Tremblay', 'Élodie', 'elodie.tremblay@courriel.ca', '819-555-0201', '2026-01-15'),
       ('Gagnon', 'Marc-André', 'marc.gagnon@courriel.ca', NULL, '2026-02-03'),
       ('Roy', 'Sophie', 'sophie.roy@courriel.ca', '514-555-0203', '2026-03-22'),
       ('Côté', 'Amélie', 'amelie.cote@courriel.ca', '418-555-0204', '2026-05-10'),
       ('Bouchard', 'Karim', 'karim.bouchard@courriel.ca', '819-555-0205', '2026-06-01'),
       ('Nguyen', 'Linh', 'linh.nguyen@courriel.ca', NULL, '2026-08-19'),
       ('Diallo', 'Aïssatou', 'aissatou.diallo@courriel.ca', '819-555-0207', '2026-09-05'),
       ('Lefebvre', 'Julie', 'julie.lefebvre@courriel.ca', '819-555-0208', '2026-11-28');

-- Fournisseurs (Naturel & Co n'a encore aucun produit au catalogue)
INSERT INTO Fournisseur (nom, email, telephone, ville)
VALUES ('Distribution Beauté Québec', 'commandes@dbq.ca', '418-555-0301', 'Québec'),
       ('CosmétiPro', 'ventes@cosmetipro.ca', '514-555-0302', 'Montréal'),
       ('Laboratoires Nordiques', 'info@labonordiques.ca', '819-555-0303', 'Sherbrooke'),
       ('Parfums Import Montréal', 'contact@parfumsimport.ca', '514-555-0304', 'Montréal'),
       ('Accessoires Glam', 'service@accessoiresglam.ca', '450-555-0305', 'Laval'),
       ('Naturel & Co', 'bonjour@naturelco.ca', '819-555-0306', 'Drummondville');

-- Produits (catégorie : 1 maquillage, 2 soins_visage, 3 soins_corps, 4 soins_cheveux, 5 parfums, 6 accessoires)
INSERT INTO Produit (code, nom, marque, prix, seuil_alerte, categorie_id)
VALUES ('C001', 'Crème hydratante', 'Nivea', 14.99, 5, 2),
       ('M004', 'Rouge à lèvres mat', 'L''Oréal', 12.49, 5, 1),
       ('M007', 'Mascara volume', 'Maybelline', 13.99, 5, 1),
       ('H002', 'Shampooing réparateur', 'Garnier', 8.79, 5, 4),
       ('P010', 'Eau de parfum 50 ml', 'Lancôme', 89.00, 3, 5),
       ('S005', 'Lait corporel', 'Dove', 9.49, 5, 3),
       ('A003', 'Pinceau fond de teint', 'Real Techniques', 16.99, 3, 6),
       ('M010', 'Fond de teint fluide', 'Revlon', 18.99, 4, 1),
       ('M012', 'Palette ombres à paupières', 'NYX', 24.99, 3, 1),
       ('C006', 'Sérum vitamine C', 'The Ordinary', 21.50, 4, 2),
       ('C009', 'Nettoyant moussant', 'CeraVe', 16.49, 5, 2),
       ('H005', 'Après-shampooing', 'Pantene', 7.99, 5, 4),
       ('S008', 'Gel douche', 'Olay', 6.99, 6, 3),
       ('P013', 'Eau de toilette 100 ml', 'Calvin Klein', 64.00, 2, 5),
       ('A007', 'Éponge à maquillage', 'Beautyblender', 27.00, 3, 6);

-- Qui fournit quoi (association N:M)
INSERT INTO ProduitFournisseur (produit_id, fournisseur_id)
VALUES (1, 1),
       (1, 3),
       (2, 2),
       (3, 2),
       (3, 1),
       (4, 1),
       (5, 4),
       (6, 1),
       (6, 3),
       (7, 5),
       (8, 2),
       (9, 2),
       (9, 5),
       (10, 3),
       (11, 3),
       (11, 1),
       (12, 1),
       (13, 3),
       (14, 4),
       (15, 5);

-- Stock de chaque produit dans chaque succursale (boutique_id, produit_id)
INSERT INTO Stock (quantite, boutique_id, produit_id)
VALUES (8, 1, 1),
       (30, 1, 2),
       (1, 1, 3),
       (1, 1, 4),
       (12, 1, 5),
       (24, 1, 6),
       (14, 1, 7),
       (1, 1, 8),
       (38, 1, 9),
       (40, 1, 10),
       (1, 1, 11),
       (39, 1, 12),
       (26, 1, 13),
       (32, 1, 15),
       (9, 2, 1),
       (25, 2, 2),
       (27, 2, 3),
       (34, 2, 4),
       (0, 2, 5),
       (35, 2, 6),
       (7, 2, 7),
       (2, 2, 8),
       (31, 2, 9),
       (29, 2, 11),
       (27, 2, 12),
       (3, 2, 13),
       (9, 2, 14),
       (29, 3, 1),
       (14, 3, 2),
       (1, 3, 3),
       (19, 3, 4),
       (2, 3, 5),
       (21, 3, 7),
       (3, 3, 8),
       (39, 3, 9),
       (12, 3, 10),
       (37, 3, 11),
       (8, 3, 12),
       (31, 3, 13),
       (29, 4, 1),
       (2, 4, 2),
       (28, 4, 3),
       (12, 4, 4),
       (32, 4, 5),
       (22, 4, 7),
       (0, 4, 8),
       (20, 4, 10),
       (15, 4, 11),
       (18, 4, 12),
       (36, 4, 15),
       (17, 5, 1),
       (30, 5, 3),
       (19, 5, 4),
       (34, 5, 5),
       (4, 5, 7),
       (20, 5, 9),
       (17, 5, 11),
       (27, 5, 12),
       (28, 5, 13),
       (25, 5, 14);

-- Employés (boutique 1 Drummondville, 2 Montréal, 3 Québec, 4 Sherbrooke, 5 Trois-Rivières)
INSERT INTO Employe (numero_employe, nom, prenom, date_embauche, role, boutique_id)
VALUES ('E001', 'Pelletier', 'Nadia', '2021-04-12', 'gerant', 1),
       ('E002', 'Morin', 'Kevin', '2024-08-26', 'caissier', 1),
       ('E003', 'Lavoie', 'Chloé', '2025-05-05', 'conseiller', 1),
       ('E004', 'Fortin', 'Isabelle', '2020-09-01', 'gerant', 2),
       ('E005', 'Ouellet', 'Samuel', '2023-11-14', 'caissier', 2),
       ('E006', 'Girard', 'Mélanie', '2022-02-07', 'gerant', 3),
       ('E007', 'Caron', 'Olivier', '2025-01-20', 'caissier', 3),
       ('E008', 'Bergeron', 'Annie', '2019-06-17', 'gerant', 4),
       ('E009', 'Dubé', 'Thomas', '2024-03-04', 'caissier', 4),
       ('E010', 'Poirier', 'Laurence', '2021-10-11', 'gerant', 5),
       ('E011', 'Simard', 'Alexis', '2025-09-02', 'caissier', 5),
       ('E012', 'Mercier', 'Jade', '2026-06-15', 'conseiller', 2);

-- Ventes (client_id NULL : client non inscrit ; montant_remise calculé sur le sous-total)
INSERT INTO Vente (numero, date, nom_remise, montant_remise, boutique_id, employe_id, client_id)
VALUES (1, '2026-09-04 10:15', '10 %', 5.08, 1, 3, 1),
       (2, '2026-09-12 14:40', 'Aucune', 0.00, 2, 5, 3),
       (3, '2026-09-19 11:05', 'Aucune', 0.00, 1, 2, NULL),
       (4, '2026-09-27 16:30', '5 $', 5.00, 3, 7, 4),
       (5, '2026-10-03 13:20', 'Aucune', 0.00, 4, 9, 5),
       (6, '2026-10-10 15:45', '15 %', 7.95, 2, 5, NULL),
       (7, '2026-10-18 10:50', 'Aucune', 0.00, 5, 11, 2),
       (8, '2026-10-25 17:10', '5 $', 5.00, 1, 1, 1),
       (9, '2026-11-02 12:00', 'Aucune', 0.00, 3, 7, NULL),
       (10, '2026-11-08 14:25', '10 %', 7.90, 2, 5, 3),
       (11, '2026-11-15 11:35', 'Aucune', 0.00, 4, 9, 7),
       (12, '2026-11-19 16:42', '10 %', 5.28, 1, 2, 7),
       (13, '2026-11-21 09:55', '5 $', 5.00, 5, 11, NULL),
       (14, '2026-11-29 15:05', 'Aucune', 0.00, 2, 5, 4),
       (15, '2026-12-03 13:30', '10 %', 6.15, 3, 7, 5),
       (16, '2026-12-05 18:20', 'Aucune', 0.00, 1, 3, 3);

-- Lignes de vente (prix_unitaire = prix au moment de la vente : en septembre, C001 coûtait 13,99 $ et M004 11,99 $)
INSERT INTO LigneVente (quantite, prix_unitaire, vente_id, produit_id)
VALUES (2, 13.99, 1, 1),
       (1, 8.79, 1, 4),
       (1, 13.99, 1, 3),
       (1, 89.00, 2, 5),
       (2, 9.49, 3, 6),
       (3, 6.99, 3, 13),
       (1, 18.99, 4, 8),
       (1, 16.99, 4, 7),
       (2, 11.99, 4, 2),
       (1, 21.50, 5, 10),
       (1, 16.49, 5, 11),
       (1, 24.99, 6, 9),
       (2, 13.99, 6, 3),
       (2, 8.79, 7, 4),
       (2, 7.99, 7, 12),
       (1, 64.00, 8, 14),
       (1, 14.99, 8, 1),
       (1, 12.49, 9, 2),
       (2, 21.50, 10, 10),
       (1, 18.99, 10, 8),
       (1, 16.99, 10, 7),
       (1, 9.49, 11, 6),
       (1, 8.79, 11, 4),
       (2, 6.99, 11, 13),
       (2, 14.99, 12, 1),
       (1, 8.79, 12, 4),
       (1, 13.99, 12, 3),
       (1, 13.99, 13, 3),
       (1, 12.49, 13, 2),
       (1, 16.49, 13, 11),
       (1, 89.00, 14, 5),
       (1, 24.99, 14, 9),
       (2, 16.49, 15, 11),
       (1, 21.50, 15, 10),
       (1, 6.99, 15, 13),
       (1, 7.99, 16, 12),
       (1, 9.49, 16, 6);

-- Points de fidélité : 1 point par dollar du total (taxes incluses), arrondi vers le bas
INSERT INTO PointsFidelite (points, client_id, vente_id)
VALUES (52, 1, 1),
       (102, 3, 2),
       (63, 4, 4),
       (43, 5, 5),
       (38, 2, 7),
       (85, 1, 8),
       (81, 3, 10),
       (37, 7, 11),
       (54, 7, 12),
       (131, 4, 14),
       (63, 5, 15),
       (20, 3, 16);

-- Avis des clients sur les produits
INSERT INTO Avis (note, commentaire, date_avis, client_id, produit_id)
VALUES (5, 'Hydrate très bien, même en hiver.', '2026-09-10', 1, 1),
       (4, 'Belle tenue, mais un peu asséchant.', '2026-10-01', 4, 2),
       (5, 'Mon parfum préféré.', '2026-09-20', 3, 5),
       (3, NULL, '2026-10-12', 5, 10),
       (4, 'Bon rapport qualité-prix.', '2026-10-22', 2, 4),
       (2, 'Le pinceau perd ses poils.', '2026-11-12', 3, 7),
       (5, 'Volume impressionnant !', '2026-11-22', 7, 3),
       (4, 'Doux pour la peau sensible.', '2026-12-04', 5, 11),
       (4, 'Texture agréable, sans parfum.', '2026-11-25', 7, 1),
       (4, NULL, '2026-10-05', 4, 3),
       (4, 'Tient toute la journée.', '2026-11-30', 4, 5),
       (3, 'Correct pour le prix.', '2026-11-16', 4, 7);