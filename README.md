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