# Base de données : Boutique de cosmétiques

**Auteur:** Stive Wilfrid
**Numéro d'étudiant :** 6222075
**SGBD :** PostgresSQL

## 1. Description générale

### 1.1 Contexte

Ce projet modélise la base de données d'une petite chaîne de **boutique de cosmétiques** (« Éclat ») qui possède
cinq succursales à Québec. Il prolonge mon projet de POO (TP2), une application PySide6 de gestion d'une boutique de 
cosmétiques : les classes de cette application qui conservent des données (`Categorie`, `Produit`, `Vente`
`LigneVente`) deviennent ici des tables, avec les m^mes noms d'attributs et les mêmes règles métier. La base ajoute ce 
dont une vraie chaîne a besoin : plusieurs succursales, leurs employés, les clients fidèles, les fournisseurs et les 
avis.

### 1.2 Objectifs

- Gérer un **catalogue** de produits classées par catégorie, avec leurs fournisseurs.
- Suivre le **stock** de chaque produit dans chaque succursale et repérer les produits sous leur seuil d'alerte.
- Enregistrer les **ventes** (avec remise, TPS ET TVQ) et leurs lignes, en gardant le prix payé au moment de la vente.
- Gérer un **programme de fidélité** : les clients inscrits accumulent des points à chaque achat.
- Recueillir les **avis** des clients sur les produits.
- Produire des **statistiques** : produits les plus vendus, chiffre d'affaires par mois et par succursale, etc.

### 1.3 Principales fonctionnalités à supporter

| Fonctionnalité                | Tables utilisées                                  |
|-------------------------------|---------------------------------------------------|
| Catalogue et recherche        | `Produit`, `Categorie`                            |
| Approvisionnement             | `Fournisseur`, `ProduitFournisseur`               |
| Inventaire par succursale     | `Boutique`, `Stock`, `Produit`                    |
| Caisse (vente, remise, taxes  | `Vente`, `LigneVente`, `Employe`, vue `VenteTotal`|
| Programme de fidélité         | `Client`, `PointFidelite`                         |
| Avis sur les produits         | `Avis`                                            |
| Statistiques                  | Requêtes de `boutique_select.sql`                 |


### 1.4 Lien avec les classes de l'application Python (TP2 de POO)

| Classe de l'application              | Dans la base de données                                                                                  |
|--------------------------------------|----------------------------------------------------------------------------------------------------------|
| `Categorie` (Enum, 6 valeurs)        | Type `type_categorie` (mêmes 6 valeurs) et table `Categorie` (`nom` = membre, `libelle` = texte affiché)   |
| `Produit`                            | Table `Produit` : `code`, `nom`, `marque`, `prix`, `seuil_alerte`, `categorie_id` ; contraintes `CHECK` identiques aux `@property` |
| `Produit.stock`                      | Table `Stock` : comme il y a plusieurs succursales, le stock dépend du produit **et** de la succursale     |
| `Vente`                              | Table `Vente` : `numero`, `date`, `nom_remise`, `montant_remise`                                          |
| `Vente.sous_total()`, `tps()`, `tvq()`, `total()` | Vue `VenteTotal` : mêmes calculs, taxes arrondies au cent séparément                          |
| `LigneVente`                         | Table `LigneVente` : `quantite`, `prix_unitaire` (copié au moment de la vente)                           |
| `Caisse`                             | Table `Employe` : l'employé qui effectue la vente                                                        |
| `Boutique`                           | Table `Boutique` : une ligne par succursale                                                              |
| `Statistiques`                       | Requêtes 9 à 13 (produit le plus vendu, total des ventes, etc.)                                          |


### 1.5 Principales entités et associations

- Un **produit** appartient à une seule **catégorie** et est fourni par un ou plusieurs **fournisseurs**.
- Une **succursale** emploie des **employés** et possède du **stock** pour chaque produit.
- Une **Vente** est enregistrée dans une succursale, effectuée par un employé et, si le client est inscrit, liée à ce
  **client**. Elle contient une ou plusieurs **lignes de vente**, chacune pour un produit.
- Une vente faite à un client inscrit génère des **point de fidélité**.
- Un client peut rédiger des **avis** sur les produits.


## 2. Modèle logique (diagramme entité-association)

![Modèle logique](boutique_logique.png)


<details>
<summary>Code PlantUML du modèle logique</summary>


```plantuml
@startuml
skinparam classIconStyle true
hide empty methods
hide empty fields

title Boutique de cosmétiques - Modèle logique (DEA)

entity Boutique {
   * boutique_id : INT
   --
   * code : VARCHAR
   * nom : VARCHAR
   * adresse : VARCHAR
   * ville : VARCHAR
   * telephone : VARCHAR
}

entity Categorie {
   * categorie_id : INT
   --
   * nom : ENUM {maquillage, soins_visage, soins_corps, soins_cheveux, parfums, accessoires}
   * libelle : VARCHAR
}

entity Produit {
  * produit_id : INT
  --
  * code : VARCHAR
  * nom : VARCHAR
  * marque : VARCHAR
  * prix : DECIMAL
  * seuil_alerte : INT
}

entity Fournisseur {
  *fournisseur_id : INT
  --
  * nom : VARCHAR
  * email : VARCHAR
  * telephone : VARCHAR
  * ville : VARCHAR
}

entity Stock {
  * stock_id : INT
  --
  * quantite : INT
}

entity Employe {
  * employe_id : INT
  --
  * numero_employe : VARCHAR
  * nom : VARCHAR
  * prenom : VARCHAR
  * date_embauche : DATE
  * role : ENUM {caissier, conseiller, gerant}
}

entity Client {
  * client_id : INT
  --
  * nom : VARCHAR
  * prenom : VARCHAR
  * email : VARCHAR
  * telephone : VARCHAR
  * date_inscription : DATE
}

entity Vente {
  * vente_id : INT
  --
  * numero : INT
  * date : TIMESTAMP
  * nom_remise : VARCHAR
  * montant_remise : DECIMAL
}

entity LigneVente {
  * lignevente_id : INT
  --
  * quantite : INT
  * prix_unitaire : DECIMAL
}

entity Avis {
  * avis_id : INT
  --
  * note : INT
   commentaire : TEXT
  * date_avis : DATE

}

entity PointsFidelite {
  * pointsfidelite_id : INT
  --
  * points : INT

}

Produit "0..*" -- "1" Categorie : appartient >
Produit "0..*" -- "1..*" Fournisseur : est fourni par >
Boutique "1" -- "0..*" Stock : possede >
Stock "0..*" -- "1" Produit : concerne >
Boutique "1" -- "1..*" Employe : emploie >
Boutique "1" -- "0..*" Vente : enregistre >
Employe "1" -- "0..*" Vente : effectue >
Client "0..1" -- "0..*" Vente : passe >
Vente "1" -- "1..*" LigneVente : contient >
LigneVente "0..*" -- "1" Produit : concerne >
Client "1" -- "0..*" Avis : redige >
Avis "0..*" -- "1" Produit : porte sur >
Client "1" -- "0..*" PointsFidelite : accumule >
Vente "1" -- "0..1" PointsFidelite : genere >
@enduml
```



</details>

Le modèle logique ne contient **aucune clé étrangère**. L'association plusieurs-à-plusieurs entre `Produit` et
`Fournisseur` est gardée telle quelle.


## 3. Modèle physique

![Modèle physique](boutique_physique.png)


<details>
<summary>Code PlantUML du modèle physique</summary>

```plantuml
@startuml
!define TABLE(name,desc) class name as "desc" << (T,#FFAAAA) >>
!define PK(x) <u>x</u>
!define F(x) <i>x</i>

skinparam classIconStyle false
hide empty methods
hide empty fields

title Boutique de cosmétiques - Modèle physique


TABLE(Boutique, "Boutique") {
    *PK(id) : INT
    *code : VARCHAR(10)
    *nom : VARCHAR(100)
    *adresse : VARCHAR(150)
    *ville : VARCHAR(60)
    *telephone : VARCHAR(20)
}

TABLE(Categorie, "Categorie") {
    *PK(id) : INT
    *nom :  type_categorie
    *libelle : VARCHAR(50)
}

TABLE(Produit, "Produit") {
    *PK(id) : INT
    *code : VARCHAR(10)
    *nom : VARCHAR(100)
    *marque : VARCHAR(60)
    *prix : DECIMAL(10,2)
    *seuil_alerte : INT
    *FK(categorie_id) : INT
}

TABLE(Fournisseur, "Fournisseur") {
    *PK(id) : INT
    *nom : VARCHAR(100)
    *email : VARCHAR(100)
    *telephone : VARCHAR(20)
    *ville : VARCHAR(60)
}

TABLE(ProduitFournisseur, "ProduitFournisseur") {
    *PK(Fk(produit_id)) : INT
    *PK(FK(fournisseur_id)) : INT
}

TABLE(Stock, "Stock") {
    *PK(id) : INT
    *quantite : INT
    *Fk(boutique_id) : INT
    *FK(produit_id) : INT
}

TABLE(Employe, "Employe") {
    *PK(id) : INT
    *numero_employe : VARCHAR(10)
    *nom : VARCHAR(100)
    *prenom : VARCHAR(100)
    *date_embauche : DATE
    *role : type_role
    *FK(boutique_id) : INT
}

TABLE(Client, "Client") {
    *PK(id) : INT
    *nom : VARCHAR(100)
    *prenom : VARCHAR(100)
    *email : VARCHAR(100)
    *telephone : VARCHAR(20)
    *date_inscription : DATE
}

TABLE(Vente, "Vente") {
    *PK(id) : INT
    *numero : INT
    *date : TIMESTAMP
    *nom_remise : VARCHAR(20)
    *montant_remise : DECIMAL(10,2)
    *FK(boutique_id) : INT
    *FK(employe_id) : INT
    *FK(client_id) : INT
}

TABLE(LigneVente, "LigneVente") {
    *PK(id) : INT
    *quantite : INT
    *prix_unitaire : DECIMAL(10,2)
    *FK(vente_id) : INT
    *FK(produit_id) : INT
}

TABLE(Avis, "Avis") {
    *PK(id) : INT
    *note : INT
    *commentaire : TEXT
    *date_avis : DATE
    *FK(client_id) : INT
    *FK(produit_id) : INT
}

TABLE(PointsFidelite, "PointsFidelite") {
    *PK(id) :INT
    *points : INT
    *FK(client_id) : INT
    *FK(vente_id) : INT
}

Categorie "1" -- "0..*" Produit : categorie_id >
Produit "1" -- "1..*" ProduitFournisseur : produit_id >
Fournisseur "1" -- "0..*" ProduitFournisseur : fournisseur_id >
Boutique "1" -- "0..*" Stock : boutique_id >
Produit "1" -- "0..*" Stock : produit_id >
Boutique "1" -- "1..*" Employe : boutique_id >
Boutique "1" -- "0..*" Vente : boutique_id >
Employe "1" -- "0..*" Vente : employe_id >
Client "0..1" -- "0..*" Vente : client_id >
Vente "1" -- "1..*" LigneVente : vente_id >
Produit "1" -- "0..*" LigneVente : produit_id >
Client "1" -- "0..*" Avis : client_id >
Produit "1" -- "0..*" Avis : produit_id >
Client "1" -- "0..*" PointsFidelite : client_id >
Vente "1" -- "0..1" PointsFidelite : vente_id >
@enduml

```

</details>

Passage du modèle logique au modèle physique : 

- Chaque entité devient une table avec une clé primaire `id` (`INT GENERATED BY DEFAULT AS IDENTITY`).
- Chaque association un-à-plusieurs devient une clé étrangère du côté « plusieurs » (ex. `Produit.categorie_id`),
- L'association plusieurs-à-plusieurs `Produit` et `Fournisseur` devient la table d'association `ProduitFournisseur`,
  dont la clé primaire est composée des deux clés étrangères.
- `Vente.client_id` peut être `Null` : un client non inscrit peut acheter sans laisser nom (multiplicité `0..1`).
- `PointFidelite.vente_id` est `UNIQUE`: une vente génère au plus une entrée de point (multiplicité `0..1`).


## 4. Description détaillée des entités 


| Table                | Rôle                                                         | Contraintes importantes                                                    |
|----------------------|--------------------------------------------------------------|----------------------------------------------------------------------------|
| `Boutique`           | Une succursale de la chaîne                                  | `code` unique                                                              |
| `Categorie`          | Catégorie de produit (6 valeurs, comme l'enum de l'application) | `nom` de type `type_categorie`, unique                                  |
| `Produit`            | Article du catalogue                                         | `code` unique ; `prix > 0` ; `seuil_alerte >= 0`                           |
| `Fournisseur`        | Entreprise qui approvisionne la chaîne                       | `email` unique                                                             |
| `ProduitFournisseur` | Qui fournit quel produit (association N:M)                   | Clé primaire (`produit_id`, `fournisseur_id`)                              |
| `Stock`              | Quantité d'un produit dans une succursale                    | `quantite >= 0` ; un seul stock par (`boutique_id`, `produit_id`)          |
| `Employe`            | Personne qui travaille dans une succursale                   | `numero_employe` unique ; `role` de type `type_role` (caissier, conseiller, gerant) |
| `Client`             | Client inscrit au programme de fidélité                      | `email` unique ; `telephone` facultatif                                    |
| `Vente`              | Vente finalisée à la caisse                                  | `numero` unique ; `montant_remise >= 0` ; `client_id` facultatif           |
| `LigneVente`         | Un produit vendu dans une vente                              | `quantite > 0` ; `prix_unitaire > 0` ; un produit une seule fois par vente |
| `PointsFidelite`     | Points gagnés par un client lors d'une vente                 | `points >= 0` ; `vente_id` unique                                          |
| `Avis`               | Évaluation d'un produit par un client                        | `note` entre 1 et 5 ; `commentaire` facultatif                             |


**Choix de modélisation :**

- Le **sous-total, les taxes et le total** d'une vente ne sont pas stockés : ils se calculent à partir des lignes
  (vue `VenteTotal`). On évite ainsi qu'un total enregistré contredise ses lignes.
- Le **prix unitaire** est copié dans `LigneVente`, comme dans l'application : si le prix d'un produit change, les 
anciennes ventes gardent le prix réellement payé (ex. la crème C001 vendue 13,99$ en septembre, 14,99$ ensuite).
- Le **nom du produit** n'est pas copié dans `LigneVente` (contrairement à l'application) : il est retrouvé par
jointure avec `Produit`, ce qui évite la redondance.
-  Des **index** sont créés sur les clés étrangères les plus utilisées dans les jointures (`Vente.boutique_id`,
 `Vente.client_id`, `LigneVente.produit_id`, `Produit.categorie_id`).


### Associations et cardinalités


| Association                         | Cardinalités | Lecture                                                                 |
|-------------------------------------|--------------|-------------------------------------------------------------------------|
| Produit — Categorie (appartient)    | `0..*` — `1` | Un produit a une catégorie ; une catégorie peut avoir 0 ou plusieurs produits |
| Produit — Fournisseur (est fourni par) | `0..*` — `1..*` | Un produit a au moins un fournisseur ; un fournisseur peut n'en fournir aucun |
| Boutique — Stock (possède)          | `1` — `0..*` | Une succursale a 0 ou plusieurs lignes de stock                         |
| Stock — Produit (concerne)          | `0..*` — `1` | Une ligne de stock concerne un seul produit                             |
| Boutique — Employe (emploie)        | `1` — `1..*` | Une succursale emploie au moins un employé                              |
| Boutique — Vente (enregistre)       | `1` — `0..*` | Une vente est enregistrée dans une seule succursale                     |
| Employe — Vente (effectue)          | `1` — `0..*` | Une vente est effectuée par un seul employé                             |
| Client — Vente (passe)              | `0..1` — `0..*` | Une vente peut ne pas avoir de client inscrit                        |
| Vente — LigneVente (contient)       | `1` — `1..*` | Une vente contient au moins une ligne                                   |
| LigneVente — Produit (concerne)     | `0..*` — `1` | Une ligne concerne un seul produit                                      |
| Client — Avis (rédige)              | `1` — `0..*` | Un avis est rédigé par un seul client                                   |
| Avis — Produit (porte sur)          | `0..*` — `1` | Un avis porte sur un seul produit                                       |
| Client — PointsFidelite (accumule)  | `1` — `0..*` | Un client accumule des points à plusieurs ventes                        |
| Vente — PointsFidelite (génère)     | `1` — `0..1` | Une vente génère au plus une entrée de points                           |



## 5. Guide d'installation et d'utilisation

### Prérequis

- PostgreSQL 
- DataGrip

### Installation avec DataGrip

1. Cloner le dépot :
   ```console
https://github.com/stive-wilfrid/stive-wilfrid_6222075_BD_boutique.git
   ```
2. Dans DataGrip, se connecter au serveur PostgreSQL (base `Postgres`).
3. Ouvrir et executer les srcipts **dans cet ordre** :
    1. `boutique_create.sql` : crée le schéma `boutique`, les types, les tables, les index et la vue ;
   2.  `boutique_insert.sql` : insère les données de test ;
   3. `boutique_select.sql`  : exécute les 15 requêtes de démonstration.

Le script de création commence par `DROP SCHEMA IF EXISTS boutique CASCADE` : il peut être relancé pour repartir de 
zéro. toutes les tables sont dans le schéma `boutique` ; pour écrire vos propres requêtes, exécutez d'abord
`SET search_path to boutique;`.

### Installation avec psql

```console
psql -U postgres -d postgres -f boutique_create.sql
psql -U postgres -d postgres -f boutique_insert.sql
psql -U postgres -d postgres -f boutique_select.sql
```

### Contenu des données de test

| Table | Lignes | | Table | Lignes |
|---|---|---|---|---|
| Boutique | 5 | | Employe | 12 |
| Categorie | 6 | | Client | 8 |
| Produit | 15 | | Vente | 16 |
| Fournisseur | 6 | | LigneVente | 37 |
| ProduitFournisseur | 20 | | PointsFidelite | 12 |
| Stock | 60 | | Avis | 12 |

La vente 12 reproduit l'exemple des maquettes de l'application : 52,76 $ - remise de 10 % + TPS + TVQ = **54,59 $**



# 6. Exemples de requêtes commentées

Le fichier `boutique_select.sql` contient **15 requêtes** (jointures INNER, LEFT et RIGHT, GROUP BY / HAVING,
sous-requêtes, ORDER BY / WHERE, fonctions de fenêtrage, CTE). En voici quatre.

### Requête 2 — Alerte de stock bas

Même règle que `Produit.est_en_stock_bas()` dans l'application, mais pour chaque succursale.

```sql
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
```

### Requête 5 — Fournisseurs et leurs produits (RIGHT JOIN)

Le `RIGHT JOIN` garde les fournisseurs qui ne fournissent encore aucun produit (Naturel & Co : 0 produit).

```sql
SELECT f.nom                                  AS fournisseur,
       f.ville,
       COUNT(p.id)                            AS nombre_produits,
       STRING_AGG(p.nom, ', ' ORDER BY p.nom) AS produits
FROM ProduitFournisseur pf
         INNER JOIN Produit p ON p.id = pf.produit_id
         RIGHT JOIN Fournisseur f ON f.id = pf.fournisseur_id
GROUP BY f.id
ORDER BY nombre_produits DESC, f.nom;
```

### Requête 10 — Statistiques et rang des succursales (complexe)

Utilise la vue `VenteTotal`, un regroupement, un `HAVING` (au moins 3 ventes) et `RANK()`.

```sql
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
```

| rang | succursale            | nombre_ventes | total_ventes | panier_moyen |
|------|-----------------------|---------------|--------------|--------------|
| 1    | Éclat Montréal Centre | 4             | 366.87       | 91.72        |
| 2    | Éclat Drummondville   | 5             | 258.21       | 51.64        |
| 3    | Éclat Québec          | 3             | 141.16       | 47.05        |

### Requête 12 — Chiffre d'affaires mensuel, variation et cumul (complexe)

`LAG()` compare chaque mois au précédent ; `SUM() OVER (ORDER BY mois)` calcule le cumul.

```sql
WITH ventes_mensuelles AS (SELECT DATE_TRUNC('month', date) AS mois,
                                  COUNT(*)                  AS nombre_ventes,
                                  SUM(total)                AS total_mois
                           FROM VenteTotal
                           GROUP BY DATE_TRUNC('month', date))
SELECT TO_CHAR(mois, 'YYYY-MM')                           AS mois,
       nombre_ventes,
       total_mois,
       total_mois - LAG(total_mois) OVER (ORDER BY mois) AS variation,
       SUM(total_mois) OVER (ORDER BY mois)              AS cumul
FROM ventes_mensuelles
ORDER BY mois;
```

| mois    | nombre_ventes | total_mois | variation | cumul  |
|---------|---------------|------------|-----------|--------|
| 2026-09 | 4             | 263.98     |           | 263.98 |
| 2026-10 | 4             | 219.10     | -44.88    | 483.08 |
| 2026-11 | 6             | 362.48     | 143.38    | 845.56 |
| 2026-12 | 2             | 83.70      | -278.78   | 929.26 |

### Liste de toutes les requêtes

| N° | Question                                                     | Concepts principaux                          |
|----|--------------------------------------------------------------|----------------------------------------------|
| 1  | Catalogue avec catégories                                    | INNER JOIN, ORDER BY                         |
| 2  | Produits sous le seuil d'alerte par succursale               | INNER JOIN (3 tables), WHERE                 |
| 3  | Reçu de la vente n° 12                                       | Vue, UNION ALL                               |
| 4  | Clients et leurs achats (même sans achat)                    | LEFT JOIN, GROUP BY, COALESCE                |
| 5  | Fournisseurs et leurs produits (même sans produit)           | RIGHT JOIN, STRING_AGG                       |
| 6  | Catégories avec au moins 5 articles vendus                   | GROUP BY, HAVING                             |
| 7  | Produits jamais vendus                                       | Sous-requête (NOT IN)                        |
| 8  | Produits plus chers que la moyenne de leur catégorie         | Sous-requête corrélée                        |
| 9  | Classement des produits les plus vendus                      | RANK()                                       |
| 10 | Statistiques et rang des succursales (complexe)              | Vue, GROUP BY, HAVING, RANK()                |
| 11 | Produit vedette de chaque succursale (complexe)              | CTE, RANK() OVER (PARTITION BY)              |
| 12 | Chiffre d'affaires mensuel, variation et cumul (complexe)    | CTE, DATE_TRUNC, LAG(), SUM() OVER           |
| 13 | Classement du programme de fidélité (complexe)               | LEFT JOIN, sous-requête, DENSE_RANK()        |
| 14 | Note moyenne des produits avec au moins 2 avis               | GROUP BY, HAVING, AVG                        |
| 15 | Ventes de chaque employé (même sans vente)                   | LEFT JOIN, GROUP BY, COALESCE                |

---

## 7. Structure du dépôt

```text
6222075_BD_Boutique/
├── README.md
├── LICENSE.md
├── boutique_logique.png        # Modèle logique (image)
├── boutique_physique.png       # Modèle physique (image)
├── boutique_create.sql         # Création : schéma, types, tables, index, vue
├── boutique_insert.sql         # Données de test
├── boutique_select.sql         # 15 requêtes de démonstration
└── diagrammes/
    ├── boutique_logique.puml   # Source PlantUML (aussi dans ce README)
    └── boutique_physique.puml
```

### 8. Lien de la vidéo du projet de base de données

 ````
 https://drive.google.com/file/d/1nTlFrZuvOkofzk_AXdKqn7Xzb3JblM7B/view?usp=sharing
 ````