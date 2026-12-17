-- =====================================================================
-- Projet BD — Boutique de cosmétiques
-- Auteur : Stive Wilfrid (6222075)
--
-- Requêtes de démonstration. À exécuter après boutique_create.sql et
-- boutique_insert.sql. Chaque requête est précédée de sa question et
-- des concepts SQL qu'elle démontre.
-- =====================================================================

SET search_path TO boutique;


-- ---------------------------------------------------------------------
-- Requête 1 — Catalogue : tous les produits avec leur catégorie,
-- triés par catégorie puis par prix décroissant.
-- Concepts : INNER JOIN, ORDER BY
-- ---------------------------------------------------------------------
SELECT p.code,
       p.nom,
       p.marque,
       c.libelle AS categorie,
       p.prix
FROM Produit p
         INNER JOIN Categorie c ON c.id = p.categorie_id
ORDER BY c.libelle, p.prix DESC;


-- ---------------------------------------------------------------------
-- Requête 2 — Alerte de stock bas : produits dont la quantité en
-- succursale est sous le seuil d'alerte (même règle que
-- Produit.est_en_stock_bas() dans l'application).
-- Concepts : INNER JOIN sur 3 tables, WHERE, ORDER BY
-- ---------------------------------------------------------------------
SELECT b.nom      AS succursale,
       p.code,
       p.nom      AS produit,
       s.quantite AS en_stock,
       p.seuil_alerte
FROM Stock s
         INNER JOIN Produit p ON p.id = s.produit_id
         INNER JOIN Boutique b ON b.id = s.boutique_id
WHERE s.quantite < p.seuil_alerte
ORDER BY b.nom, s.quantite;


-- ---------------------------------------------------------------------
-- Requête 3 — Reçu de la vente n° 12 : chaque ligne avec son
-- sous-total, puis les montants calculés par la vue VenteTotal.
-- Concepts : INNER JOIN, WHERE, vue, UNION ALL
-- ---------------------------------------------------------------------
SELECT p.nom                       AS description,
       l.quantite,
       l.prix_unitaire,
       l.quantite * l.prix_unitaire AS montant
FROM LigneVente l
         INNER JOIN Vente v ON v.id = l.vente_id
         INNER JOIN Produit p ON p.id = l.produit_id
WHERE v.numero = 12
UNION ALL
SELECT 'Remise (' || type_remise || ')', NULL, NULL, -montant_remise
FROM VenteTotal
WHERE numero = 12
UNION ALL
SELECT 'TPS + TVQ', NULL, NULL, tps + tvq
FROM VenteTotal
WHERE numero = 12
UNION ALL
SELECT 'TOTAL', NULL, NULL, total
FROM VenteTotal
WHERE numero = 12;


-- ---------------------------------------------------------------------
-- Requête 4 — Tous les clients inscrits et leurs achats, y compris
-- ceux qui n'ont encore rien acheté (0 vente, 0 $).
-- Concepts : LEFT JOIN, GROUP BY, COUNT, COALESCE, ORDER BY
-- ---------------------------------------------------------------------
SELECT cl.prenom || ' ' || cl.nom   AS client,
       COUNT(vt.vente_id)           AS nombre_achats,
       COALESCE(SUM(vt.total), 0)   AS total_depense
FROM Client cl
         LEFT JOIN VenteTotal vt ON vt.client_id = cl.id
GROUP BY cl.id
ORDER BY total_depense DESC;


-- ---------------------------------------------------------------------
-- Requête 5 — Les produits fournis par chaque fournisseur, en gardant
-- aussi les fournisseurs qui ne fournissent encore aucun produit.
-- Concepts : RIGHT JOIN, LEFT JOIN, STRING_AGG, GROUP BY
-- ---------------------------------------------------------------------
SELECT f.nom                                       AS fournisseur,
       f.ville,
       COUNT(p.id)                                 AS nombre_produits,
       STRING_AGG(p.nom, ', ' ORDER BY p.nom)      AS produits
FROM ProduitFournisseur pf
         INNER JOIN Produit p ON p.id = pf.produit_id
         RIGHT JOIN Fournisseur f ON f.id = pf.fournisseur_id
GROUP BY f.id
ORDER BY nombre_produits DESC, f.nom;


-- ---------------------------------------------------------------------
-- Requête 6 — Catégories qui ont vendu au moins 5 articles, avec le
-- chiffre d'affaires avant taxes.
-- Concepts : INNER JOIN, GROUP BY, HAVING, SUM, ORDER BY
-- ---------------------------------------------------------------------
SELECT c.libelle                         AS categorie,
       SUM(l.quantite)                   AS articles_vendus,
       SUM(l.quantite * l.prix_unitaire) AS ventes_avant_taxes
FROM LigneVente l
         INNER JOIN Produit p ON p.id = l.produit_id
         INNER JOIN Categorie c ON c.id = p.categorie_id
GROUP BY c.libelle
HAVING SUM(l.quantite) >= 5
ORDER BY articles_vendus DESC;


-- ---------------------------------------------------------------------
-- Requête 7 — Produits du catalogue qui n'ont jamais été vendus.
-- Concepts : sous-requête avec NOT IN
-- ---------------------------------------------------------------------
SELECT p.code,
       p.nom,
       p.marque,
       p.prix
FROM Produit p
WHERE p.id NOT IN (SELECT l.produit_id
                   FROM LigneVente l)
ORDER BY p.nom;


-- ---------------------------------------------------------------------
-- Requête 8 — Produits plus chers que le prix moyen de leur propre
-- catégorie.
-- Concepts : sous-requête corrélée, AVG, ROUND
-- ---------------------------------------------------------------------
SELECT p.nom,
       c.libelle                                       AS categorie,
       p.prix,
       (SELECT ROUND(AVG(p2.prix), 2)
        FROM Produit p2
        WHERE p2.categorie_id = p.categorie_id)        AS prix_moyen_categorie
FROM Produit p
         INNER JOIN Categorie c ON c.id = p.categorie_id
WHERE p.prix > (SELECT AVG(p2.prix)
                FROM Produit p2
                WHERE p2.categorie_id = p.categorie_id)
ORDER BY c.libelle, p.prix DESC;


-- ---------------------------------------------------------------------
-- Requête 9 — Classement des produits les plus vendus (en quantité).
-- Le premier correspond à Statistiques.produit_plus_vendu dans
-- l'application.
-- Concepts : GROUP BY, RANK() OVER, ORDER BY
-- ---------------------------------------------------------------------
SELECT RANK() OVER (ORDER BY SUM(l.quantite) DESC) AS rang,
    p.nom,
       SUM(l.quantite)                             AS quantite_vendue
FROM LigneVente l
         INNER JOIN Produit p ON p.id = l.produit_id
GROUP BY p.id
ORDER BY rang, p.nom;


-- ---------------------------------------------------------------------
-- Requête 10 (complexe) — Statistiques de chaque succursale : nombre
-- de ventes, total, panier moyen, et rang de la succursale selon son
-- total. Seules les succursales avec au moins 3 ventes sont gardées.
-- Concepts : vue, INNER JOIN, GROUP BY, HAVING, AVG, RANK() OVER
-- ---------------------------------------------------------------------
SELECT RANK() OVER (ORDER BY SUM(vt.total) DESC) AS rang,
    b.nom                                     AS succursale,
       COUNT(*)                                  AS nombre_ventes,
       SUM(vt.total)                             AS total_ventes,
       ROUND(AVG(vt.total), 2)                   AS panier_moyen
FROM VenteTotal vt
         INNER JOIN Boutique b ON b.id = vt.boutique_id
GROUP BY b.id
HAVING COUNT(*) >= 3
ORDER BY rang;


-- ---------------------------------------------------------------------
-- Requête 11 (complexe) — Le produit le plus vendu dans CHAQUE
-- succursale (en quantité). En cas d'égalité, tous les produits à
-- égalité sont affichés.
-- Concepts : WITH (CTE), GROUP BY, RANK() OVER (PARTITION BY),
--            filtrage sur le rang
-- ---------------------------------------------------------------------
WITH ventes_par_produit AS (SELECT v.boutique_id,
                                   l.produit_id,
                                   SUM(l.quantite)                                  AS quantite,
                                   RANK() OVER (PARTITION BY v.boutique_id
                                                ORDER BY SUM(l.quantite) DESC)      AS rang
                            FROM LigneVente l
                                     INNER JOIN Vente v ON v.id = l.vente_id
                            GROUP BY v.boutique_id, l.produit_id)
SELECT b.nom  AS succursale,
       p.nom  AS produit_vedette,
       vpp.quantite
FROM ventes_par_produit vpp
         INNER JOIN Boutique b ON b.id = vpp.boutique_id
         INNER JOIN Produit p ON p.id = vpp.produit_id
WHERE vpp.rang = 1
ORDER BY b.nom, p.nom;


-- ---------------------------------------------------------------------
-- Requête 12 (complexe) — Chiffre d'affaires par mois, avec la
-- variation par rapport au mois précédent et le cumul depuis le début.
-- Concepts : WITH (CTE), DATE_TRUNC, GROUP BY, LAG() OVER,
--            SUM() OVER (cumul), ORDER BY
-- ---------------------------------------------------------------------
WITH ventes_mensuelles AS (SELECT DATE_TRUNC('month', date) AS mois,
                                  COUNT(*)                  AS nombre_ventes,
                                  SUM(total)                AS total_mois
                           FROM VenteTotal
                           GROUP BY DATE_TRUNC('month', date))
SELECT TO_CHAR(mois, 'YYYY-MM')                            AS mois,
       nombre_ventes,
       total_mois,
       total_mois - LAG(total_mois) OVER (ORDER BY mois)  AS variation,
    SUM(total_mois) OVER (ORDER BY mois)               AS cumul
FROM ventes_mensuelles
ORDER BY mois;


-- ---------------------------------------------------------------------
-- Requête 13 (complexe) — Programme de fidélité : points de chaque
-- client inscrit, son rang, et ses ventes avec remise. Les clients sans
-- point apparaissent aussi.
-- Concepts : LEFT JOIN, sous-requête dans le SELECT, GROUP BY,
--            COALESCE, DENSE_RANK() OVER
-- ---------------------------------------------------------------------
SELECT DENSE_RANK() OVER (ORDER BY COALESCE(SUM(pt.points), 0) DESC) AS rang,
    cl.prenom || ' ' || cl.nom                                     AS client,
       COALESCE(SUM(pt.points), 0)                                    AS points,
       (SELECT COUNT(*)
        FROM Vente v
        WHERE v.client_id = cl.id
          AND v.montant_remise > 0)                                   AS ventes_avec_remise
FROM Client cl
         LEFT JOIN PointsFidelite pt ON pt.client_id = cl.id
GROUP BY cl.id
ORDER BY rang, client;


-- ---------------------------------------------------------------------
-- Requête 14 — Note moyenne des produits qui ont reçu au moins 2 avis,
-- triée de la meilleure à la moins bonne.
-- Concepts : INNER JOIN, GROUP BY, HAVING, AVG, ROUND, ORDER BY
-- ---------------------------------------------------------------------
SELECT p.nom,
       p.marque,
       COUNT(a.id)          AS nombre_avis,
       ROUND(AVG(a.note), 1) AS note_moyenne
FROM Avis a
         INNER JOIN Produit p ON p.id = a.produit_id
GROUP BY p.id
HAVING COUNT(a.id) >= 2
ORDER BY note_moyenne DESC, p.nom;


-- ---------------------------------------------------------------------
-- Requête 15 — Ventes effectuées par chaque employé (caissier ou
-- autre), avec le nom de sa succursale, du plus performant au moins
-- performant. Les employés sans vente apparaissent avec 0.
-- Concepts : LEFT JOIN, INNER JOIN, GROUP BY, COALESCE, ORDER BY
-- ---------------------------------------------------------------------
SELECT e.prenom || ' ' || e.nom   AS employe,
       e.role,
       b.nom                      AS succursale,
       COUNT(vt.vente_id)         AS nombre_ventes,
       COALESCE(SUM(vt.total), 0) AS total_encaisse
FROM Employe e
         INNER JOIN Boutique b ON b.id = e.boutique_id
         LEFT JOIN Vente v ON v.employe_id = e.id
         LEFT JOIN VenteTotal vt ON vt.vente_id = v.id
GROUP BY e.id, b.nom
ORDER BY total_encaisse DESC, employe;