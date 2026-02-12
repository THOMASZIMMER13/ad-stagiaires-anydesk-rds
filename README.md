# Script de Création Automatisée d'Utilisateurs Active Directory

## Contexte du projet

Ce script PowerShell a été développé lors d'un stage à Orsys de validation du titre **Technicien d'Assistance en Informatique (TAI)** en **2021**.

Il répond à un besoin d'automatisation de la création de comptes utilisateurs Active Directory pour des stagiaires accédant à des environnements de formation via AnyDesk et RDS (Remote Desktop Services).

---

## Objectif

Automatiser la création de comptes utilisateurs temporaires pour des sessions de formation, en respectant :
- Une nomenclature de login standardisée
- Des dates d'expiration automatiques
- Une organisation OU spécifique
- L'appartenance à un groupe de sécurité défini
- La génération d'un fichier récapitulatif pour distribution aux stagiaires

---

## Fonctionnalités

### Mode 1 : Création manuelle
- Saisie interactive des informations utilisateur
- Création compte par compte
- Possibilité d'ajouter plusieurs utilisateurs en boucle

### Mode 2 : Création par lot (CSV)
- Import d'un fichier CSV contenant les informations des stagiaires
- Traitement automatique de tous les utilisateurs
- Idéal pour les promotions importantes

### Caractéristiques communes
- Calcul automatique des initiales du prénom
- Gestion des noms et prénoms composés
- Conversion automatique en minuscules
- Génération automatique du login : `initiales_nom`
- Mot de passe standardisé : `any-[référence_stage]`
- Date d'expiration calculée (dimanche suivant la date de début)
- Ajout automatique au groupe "accès-rds"
- Génération d'un fichier récapitulatif

---

## Structure du projet

```
C:\Scripts\
│
├── script_creation_users_AD.ps1      # Script principal
├── Calc_powershell_script.csv        # Fichier CSV d'import (mode 2)
└── userad.txt                         # Fichier récapitulatif généré
```

---

## Prérequis

### Système
- Windows Server avec Active Directory
- PowerShell 5.1 ou supérieur
- Module Active Directory installé

### Permissions
- Droits d'administrateur de domaine
- Droits de création d'utilisateurs dans l'OU cible
- Droits de modification des groupes AD

### Configuration
- Domaine : `orsys.net`
- OU cible : `OU=anydesk,OU=acces-rds,DC=orsys,DC=net`
- Groupe : `accès-rds`

---

## Format du fichier CSV

Pour le mode 2 (import CSV), le fichier doit respecter ce format :

```csv
prenom;nom;date_debut;ref_stage
Jean-Pierre;Dupont;010921;WEB123
Marie;Martin;010921;WEB123
Sophie;Durand;010921;WEB123
```

**Colonnes requises :**
- `prenom` : Prénom du stagiaire (peut être composé avec tiret)
- `nom` : Nom du stagiaire (peut être composé avec espace)
- `date_debut` : Date de début au format JJMMAA (ex: 010921 = 01/09/2021)
- `ref_stage` : Référence du stage (utilisée pour le mot de passe)

**Encodage :** UTF-8 avec séparateur point-virgule (;)

---

## Utilisation

### Lancement du script
```powershell
# Ouvrir PowerShell en tant qu'administrateur
cd C:\Scripts
.\script_creation_users_AD.ps1
```

### Mode 1 - Création manuelle

```
Comment souhaitez-vous exécuter le script ?
1. Manuellement
2. Depuis un fichier CSV
Votre choix (1 ou 2): 1

Référence du stage: WEB123
Date de début (format jjmmaa): 010921
Nom du stagiaire: Dupont
Prénom du stagiaire: Jean-Pierre
```

Le script crée automatiquement :
- **Login** : `jp_dupont`
- **Email** : `jp_dupont@orsys.net`
- **Mot de passe** : `any-web123`
- **Expiration** : Dimanche suivant le 01/09/2021

### Mode 2 - Import CSV

```
Votre choix (1 ou 2): 2
```

Le script importe le fichier CSV et traite automatiquement tous les utilisateurs.

---

## 📄 Fichier récapitulatif généré

Le script génère `C:\scripts\userad.txt` contenant :

```
Stagiaire: jean-pierre dupont
Identifiant web: jp_dupont@orsys.net
MDP WEB: any-web123
Code anydesk: À renseigner par l'équipe pro
MDP anydesk: any-web123
```

Ce fichier peut être distribué aux stagiaires pour leur connexion.

---

## Règles de nomenclature

### Login (SamAccountName)
- Format : `[initiales]_[nom]`
- Exemples :
  - Jean Dupont → `j_dupont`
  - Marie-Claire Martin → `mc_martin`
  - Jean-Pierre De La Tour → `jp_de-la-tour`

### Mot de passe
- Format : `any-[référence_stage_en_minuscules]`
- Exemple : Stage WEB123 → `any-web123`

### Date d'expiration
- Calculée automatiquement : dimanche suivant la date de début
- Exemple : Stage débute le mardi 07/09/2021 → Expiration le 12/09/2021

---

## Points techniques

### Gestion des noms composés
```powershell
# Les espaces dans les noms sont remplacés par des tirets
"De La Tour" → "de-la-tour"
```

### Calcul des initiales
```powershell
# Pour les prénoms composés, on prend la première lettre de chaque partie
"Jean-Pierre" → "jp"
"Marie-Claire" → "mc"
```

### Calcul de la date d'expiration
```powershell
# Trouve le premier dimanche après la date de début
$jour = Get-Date $date_debut
$fin = 1..7 | ForEach-Object { $jour.AddDays($_) } | Where-Object { $_.DayOfWeek -eq "Sunday" }
```

---


---

##  Auteur

Projet réalisé dans le cadre d'un **stage de validation du titre Technicien d'Assistance en Informatique (TAI)** - **2021**
Thomas zimmer 