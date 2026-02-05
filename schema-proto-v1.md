# AgriSmart Proto V1 — Schéma Électrique Complet

## Composants

| Composant | Qté | Rôle |
|-----------|-----|------|
| ESP32 LoRa V3 (RUIZHI 868MHz) | 2 | Microcontrôleur + comm LoRa |
| SIM800L | 1 | Module GSM/GPRS (envoi données 4G) |
| Capteur humidité sol (AZDelivery) | 5 | Mesure humidité du sol |
| Panneau solaire 6V 2W | 1 | Alimentation autonome |
| Condensateur 1000µF 16V | 1+ | Stabilisation SIM800L |
| Câbles Dupont | Kit | Connexions |
| Breadboard | 1+ | Prototypage |

---

## Architecture Proto

```
                                    ┌─────────────────┐
                                    │   CLOUD/API     │
                                    │  Laravel Backend│
                                    └────────▲────────┘
                                             │ HTTPS (4G)
                                             │
┌──────────────────────────────────────────────────────────────────┐
│                        GATEWAY (ESP32 #1)                        │
│                                                                  │
│  ┌─────────┐    ┌─────────┐    ┌─────────┐    ┌─────────┐       │
│  │Capteur 1│    │Capteur 2│    │Capteur 3│    │Capteur 4│  ...  │
│  │Humidité │    │Humidité │    │Humidité │    │Humidité │       │
│  └────┬────┘    └────┬────┘    └────┬────┘    └────┬────┘       │
│       │              │              │              │             │
│       └──────────────┴──────┬───────┴──────────────┘             │
│                             │                                    │
│                      ┌──────▼──────┐                             │
│                      │   ESP32     │◄────── Panneau Solaire 6V   │
│                      │   LoRa V3   │        (via régulateur)     │
│                      └──────┬──────┘                             │
│                             │ UART                               │
│                      ┌──────▼──────┐                             │
│                      │   SIM800L   │◄────── Condensateur 1000µF  │
│                      │    GSM      │                             │
│                      └─────────────┘                             │
└──────────────────────────────────────────────────────────────────┘

        ~~~~~~~~~~~~~ LoRa 868MHz ~~~~~~~~~~~~~
                          │
                          ▼
┌──────────────────────────────────────────────────────────────────┐
│                      NODE DISTANT (ESP32 #2)                     │
│                        (optionnel, pour étendre la portée)       │
│                                                                  │
│  ┌─────────┐                                                     │
│  │Capteur 5│────────►  ESP32 LoRa V3  ◄────── Batterie/Solaire  │
│  │Humidité │                                                     │
│  └─────────┘                                                     │
└──────────────────────────────────────────────────────────────────┘
```

---

## Schéma de Câblage Détaillé — GATEWAY

### ESP32 LoRa V3 — Pinout Principal

```
                    ┌───────────────────────┐
                    │     ESP32 LoRa V3     │
                    │       (RUIZHI)        │
                    │                       │
            3.3V ───┤ 3V3             GND   ├─── GND (commun)
             5V ────┤ 5V              GPIO36├─── Capteur 1 (Signal)
                    │                 GPIO39├─── Capteur 2 (Signal)
                    │                 GPIO34├─── Capteur 3 (Signal)
                    │                 GPIO35├─── Capteur 4 (Signal)
                    │                 GPIO32├─── Capteur 5 (Signal)
                    │                       │
      SIM800L TX ───┤ GPIO16 (RX2)          │
      SIM800L RX ───┤ GPIO17 (TX2)          │
                    │                       │
                    │    [Antenne LoRa]     │
                    │    [Antenne WiFi]     │
                    └───────────────────────┘
```

### Capteurs Humidité Sol (AZDelivery) — x5

Chaque capteur a 3 fils :

```
Capteur Humidité
┌─────────────┐
│   ┌─────┐   │
│   │Sonde│   │      VCC ────────► 3.3V ESP32
│   └──┬──┘   │      GND ────────► GND ESP32
│      │      │      AO (Signal)─► GPIO ADC (36,39,34,35,32)
│  [Module]   │
│  VCC GND AO │
└───┴───┴───┴─┘
```

**Tableau des connexions capteurs :**

| Capteur | VCC | GND | Signal (AO) | GPIO ESP32 |
|---------|-----|-----|-------------|------------|
| #1 | 3.3V | GND | → | GPIO36 |
| #2 | 3.3V | GND | → | GPIO39 |
| #3 | 3.3V | GND | → | GPIO34 |
| #4 | 3.3V | GND | → | GPIO35 |
| #5 | 3.3V | GND | → | GPIO32 |

> ⚠️ Les GPIO 36, 39, 34, 35 sont **input-only** sur ESP32, parfaits pour les capteurs analogiques.

### SIM800L — Module GSM

```
        ┌─────────────────────────────────┐
        │           SIM800L               │
        │  ┌─────────────────────────┐    │
        │  │      [Antenne GSM]      │    │
        │  └─────────────────────────┘    │
        │                                 │
        │   VCC   GND   TXD   RXD   RST   │
        └────┬─────┬─────┬─────┬─────┬────┘
             │     │     │     │     │
             │     │     │     │     └── (non connecté pour l'instant)
             │     │     │     │
             │     │     │     └──────── GPIO16 (RX2) ESP32
             │     │     │
             │     │     └────────────── GPIO17 (TX2) ESP32
             │     │
             │     └──────────────────── GND commun
             │
             │    ┌────────────────┐
             └────┤ + Condensateur │
                  │   1000µF 16V   │
             ┌────┤ -              │
             │    └────────────────┘
             │
             └──────────────────────── Alimentation 3.7-4.2V
                                       (PAS le 3.3V de l'ESP32!)
```

> ⚠️ **IMPORTANT** : Le SIM800L a besoin de **3.7V à 4.2V** et peut tirer **2A en pic**.
> - Ne PAS l'alimenter directement par le 3.3V de l'ESP32
> - Utiliser une batterie LiPo 3.7V ou un régulateur step-down depuis le 5V
> - Le condensateur 1000µF est **obligatoire** en parallèle sur VCC/GND

### Alimentation Solaire (pour déploiement terrain)

```
Panneau Solaire 6V 2W
        │
        ▼
┌───────────────┐
│  Régulateur   │      Pour Proto : alimenter via USB
│  Step-Down    │      Pour Terrain : solaire + batterie
│  (à 3.3V)     │
└───────┬───────┘
        │
        ▼
    ESP32 VIN/5V
```

> Pour le proto en intérieur, utilise simplement le **câble USB** de l'ESP32.
> Le solaire c'est pour le déploiement terrain.

---

## Schéma Breadboard — Vue Pratique

```
    BREADBOARD
    ══════════════════════════════════════════════════════════════
    
    Rail + (3.3V) ─────────────────────────────────────────────────
    Rail - (GND)  ─────────────────────────────────────────────────
    
    ┌─────────────────────────────────────────────────────────────┐
    │                                                             │
    │   ┌───────────────┐                                         │
    │   │  ESP32 LoRa   │                                         │
    │   │               │                                         │
    │   │ 3V3 ──────────┼──► Rail +                               │
    │   │ GND ──────────┼──► Rail -                               │
    │   │               │                                         │
    │   │ GPIO36 ◄──────┼─── Capteur 1 Signal                     │
    │   │ GPIO39 ◄──────┼─── Capteur 2 Signal                     │
    │   │ GPIO34 ◄──────┼─── Capteur 3 Signal                     │
    │   │ GPIO35 ◄──────┼─── Capteur 4 Signal                     │
    │   │ GPIO32 ◄──────┼─── Capteur 5 Signal                     │
    │   │               │                                         │
    │   │ GPIO16 ◄──────┼─── SIM800L TX                           │
    │   │ GPIO17 ───────┼──► SIM800L RX                           │
    │   │               │                                         │
    │   └───────────────┘                                         │
    │                                                             │
    │   Capteurs (VCC/GND tous sur les rails + et -)              │
    │   ┌────┐ ┌────┐ ┌────┐ ┌────┐ ┌────┐                       │
    │   │ C1 │ │ C2 │ │ C3 │ │ C4 │ │ C5 │                       │
    │   └──┬─┘ └──┬─┘ └──┬─┘ └──┬─┘ └──┬─┘                       │
    │      │      │      │      │      │                          │
    │     VCC    VCC    VCC    VCC    VCC ──► Rail +              │
    │     GND    GND    GND    GND    GND ──► Rail -              │
    │                                                             │
    │   ┌─────────────┐                                           │
    │   │  SIM800L    │  (alimentation séparée!)                  │
    │   │             │                                           │
    │   │ VCC ◄───────┼─── Batterie 3.7V + (avec condensateur)    │
    │   │ GND ────────┼──► Rail - (GND commun)                    │
    │   │ TX ─────────┼──► ESP32 GPIO16                           │
    │   │ RX ◄────────┼─── ESP32 GPIO17                           │
    │   └─────────────┘                                           │
    │                                                             │
    │   Condensateur 1000µF (en parallèle sur alim SIM800L)       │
    │   ┌───┐                                                     │
    │   │ + │──► VCC SIM800L                                      │
    │   │ - │──► GND                                              │
    │   └───┘                                                     │
    │                                                             │
    └─────────────────────────────────────────────────────────────┘
    
    Rail + (3.3V) ─────────────────────────────────────────────────
    Rail - (GND)  ─────────────────────────────────────────────────
    ══════════════════════════════════════════════════════════════
```

---

## Checklist Matériel

### ✅ Commandé (arrivée aujourd'hui)
- [x] 2x ESP32 LoRa V3 (RUIZHI 868MHz)
- [x] 1x SIM800L
- [x] 5x Capteurs humidité sol AZDelivery
- [x] 1x Panneau solaire 6V 2W

### 🛒 À commander
- [ ] Câbles Dupont (kit M-M, M-F, F-F)
- [ ] Breadboard(s)
- [ ] Condensateur 1000µF 16V

### 💡 Optionnel mais recommandé
- [ ] Batterie LiPo 3.7V 2000mAh (pour alimentation SIM800L)
- [ ] Module TP4056 (chargeur LiPo pour le solaire)
- [ ] Multimètre (debug alimentation)

---

## Notes Importantes

1. **GND Commun** : Tous les GND doivent être connectés ensemble (ESP32, capteurs, SIM800L)

2. **Alimentation SIM800L** : C'est le point critique. Il lui faut du 3.7-4.2V stable avec assez de courant. Solutions :
   - Batterie LiPo 3.7V directement
   - Régulateur step-down depuis 5V USB
   - NE PAS utiliser le 3.3V de l'ESP32

3. **Antennes** : Les ESP32 LoRa ont une antenne LoRa + WiFi. Le SIM800L a besoin de son antenne GSM (normalement fournie).

4. **Carte SIM** : Pour le SIM800L, tu auras besoin d'une nano-SIM avec forfait data (Free 2€, etc.)

---

## Prochaine Étape

Une fois le matériel reçu :
1. Monter le circuit sur breadboard
2. Flasher le firmware ESP32
3. Tester lecture capteurs
4. Tester envoi données via SIM800L
5. Intégrer avec l'API Laravel
