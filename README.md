# RosterCraft v2.1.0

**RosterCraft** est un addon pour *World of Warcraft: Forever* qui permet de suivre automatiquement les **métiers**, la **progression d'héritage (Legacy)**, les **recettes** (connues et manquantes), l'**or** et le contenu des **sacs & banques** de tous vos personnages (rerolls) sur un même compte.

---

## Ouverture de l'interface
* **Bouton de la minicarte** : Clic gauche pour ouvrir/fermer la fenêtre. Maintenez le clic gauche pour déplacer le bouton autour de la minicarte.
* **Commandes de discussion** : `/rc` ou `/rostercraft`

---

## Les 3 onglets principaux

### 1. Roster
Vue d'ensemble de tous vos personnages enregistrés.
* **Filtres par métier** : Cliquez sur l'icône d'un métier (ou sur **Tous**) en haut à gauche pour n'afficher que les personnages qui le possèdent.
* **Tri** : Triez la liste par **Récent** (dernière connexion), **Nom** ou **Niveau**.
* **Barres de progression** :
  * **Vert** : Métier de production (compte pour les paliers d'héritage).
  * **Bleu** : Métier de récolte.
  * **Orange** : Plafond imminent (moins de 5 points avant le rang suivant : 75, 150 ou 225). Survolez la barre pour voir le niveau ou le manuel requis.
  * **Or** : Métier au maximum (300/300).
* **Recettes** : **Cliquez sur n'importe quelle barre de métier** pour ouvrir la liste des recettes connues et manquantes de ce personnage.
* **Supprimer un personnage** : Survolez la carte d'un personnage et cliquez sur la croix `×` en haut à droite.

### 2. Héritage (Legacy)
Suit automatiquement la progression globale du compte sur les **6 métiers de production** (Alchimie, Forge, Enchantement, Ingénierie, Travail du cuir, Couture) et leurs **3 paliers** (`150`, `225`, `300`), soit **18 paliers au total**.
* Le meilleur niveau atteint sur l'ensemble du compte est affiché pour chaque métier.

### 3. Banques & Sacs
Permet de rechercher instantanément un objet dans l'inventaire de **tous vos personnages**.
* Tapez le nom d'un objet (ou son ID) dans la barre de recherche.
* **Astuce** : Le survol d'un objet dans vos sacs ou votre banque affiche automatiquement dans l'infobulle combien d'exemplaires possèdent vos autres personnages.
* *Note : Pensez à ouvrir la banque sur chaque personnage au moins une fois pour que son contenu soit scanné.*

---

## Commandes `/rc` (Slash Commands)
* `/rc` ou `/rostercraft` — Ouvrir / fermer la fenêtre principale.
* `/rc gold` — Afficher / masquer l'or sur les fiches et le total.
* `/rc recalc` — Recalculer les records d'héritage du compte.
* `/rc lang <en|fr|ru|cn>` — Changer la langue de l'interface.
* `/rc del <nom>` — Supprimer un personnage de la base de données.
* `/rc reset` — Réinitialiser complètement la base de données (conserve la langue).
