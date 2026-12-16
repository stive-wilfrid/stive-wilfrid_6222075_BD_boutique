# Base de données : Boutique de cosmétiques

**Auteur:** Stive Wilfrid
**Numéro d'étudiant :** 6222075
**SGBD :** PostgresSQ

## 1. Description générale

### 1.1 Contexte

Ce projet modélise la base de données d'une petite chaîne de **boutique de cosmétiques** (« Éclat ») qui possède
cinq succursales à Douala. Il prolonge mon projet de POO (TP2), une application PySide6 de gestion d'une boutique de 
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

<details>
<summary>Code PlantUML du modèle logique</summary>


```plantuml
@startuml
skinparam classIconStyle true
hide empty methods
hide empty fields

title Boutique de cosmétiques - Modèle logique (DEA)

entity Boutique {
   * id : INT
   --
   * code : VARCHAR
   * nom : VARCHAR
   * adresse : VARCHAR
   * ville : VARCHAR
   * telephone : VARCHAR
}

entity Categorie {
   * id : INT
   --
   * nom : ENUM {maquillage, soins_visage, soins_corps, soins_cheveux, parfums, accessoires}
   * libelle : VARCHAR
}

entity Produit {
  * id : INT
  --
  * code : VARCHAR
  * nom : VARCHAR
  * marque : VARCHAR
  * prix : DECIMAL
  * seuil_alerte : INT
}

entity Fournisseur {
  * id : INT
  --
  * nom : VARCHAR
  * email : VARCHAR
  * telephone : VARCHAR
  * ville : VARCHAR
}

entity Stock {
  * id : INT
  --
  * quantite : INT
}

entity Employe {
  * id :
  --
  * numero_employe : VARCHAR
  * nom : VARCHAR
  * prenom : VARCHAR
  * date_embauche : DATE
  * role : ENUM {caissier, conseiller, gerant}
}

entity Client {
  * id :
  --
  * nom : VARCHAR
  * prenom : VARCHAR
  * email : VARCHAR
  * telephone : VARCHAR
  * date_inscription : DATE
}

entity Vente {
  * id : INT
  --
  * numero : INT
  * date : TIMSTAMP
  * type_remise : VARCHAR
  * montant_remise : DECIMAL
}

entity LigneVente {
  * lignevente_id : INT
  --
  * quantite : INT
  * prix_unitaire : DECIMAL
}

entity Avis {
  * id : INT
  --
  * note : INT
   commentaire : TEXT
  * date_avis : DATE

}

entity PointsFidelite {
  * id : INT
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
Cleint "1" -- "0..*" PointsFidelite : accumule >
Vente "1" -- "0..1" PointsFidelite : genere >
@enduml
```
</details>