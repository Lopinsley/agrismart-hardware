# AgriSmart Hardware

Fichiers hardware pour le projet AgriSmart — agriculture connectée.

## Contenu

### 📦 Boîtiers 3D (`enclosure/`)

- **gateway-base.stl** — Boîtier principal pour la Gateway (ESP32 + SIM800L)
- **gateway-lid.stl** — Couvercle avec trous pour antennes
- **gateway-v1.scad** — Source OpenSCAD (modifiable)

**Dimensions :** 120 x 80 x 45mm

**Caractéristiques :**
- Fixation poteau (trous pour colliers/vis)
- Port USB accessible
- 3 passe-câbles pour capteurs
- Trous antennes LoRa + GSM
- Ventilation

### 🛒 Bill of Materials

Voir `BOM.md` pour la liste des composants et prix.

### 📐 Schéma électrique

Voir `schema-proto-v1.md` pour le câblage détaillé.

## Impression 3D

**Recommandations :**
- Matériau : PETG (résistant UV/humidité pour usage extérieur)
- Remplissage : 20-30%
- Supports : non nécessaires pour la base

## Licence

MIT
