# SPX Replay — Outil de backtest / replay du S&P 500

Outil de backtesting façon **FXReplay** pour le **S&P 500**, avec historique journalier complet, mode replay bar-par-bar, trading long/short simulé, et **mode LIVE** (cours en direct rafraîchi toutes les 5 secondes) sur le future ES.

![timeframe](https://img.shields.io/badge/timeframes-1m%20·%205m%20·%2015m%20·%201h%20·%201J%20·%201S%20·%201M-blue)

## Fonctionnalités

- 📈 **Graphique en chandeliers** (TradingView lightweight-charts) + volume
- ⏮️ **Mode replay** : on ne voit que le passé, on dévoile l'avenir bougie par bougie (Lecture / Pause / vitesse réglable)
- 🟢/🔴 **Trading long & short** simulé : taille, $/point, **Stop Loss / Take Profit** auto-exécutés en intrabar
- 💰 **Suivi de compte** : capital, P&L latent/réalisé, rendement, win rate, profit factor, journal des trades
- ⏱️ **Unités de temps** : 1 min, 5 min, 15 min, 1 h (intraday, via serveur) + Journalier / Hebdo / Mensuel
- 🔴 **Mode LIVE** : cours du future ES (ou indice ^GSPC, ETF SPY) **rafraîchi toutes les 5 s**, bougie en formation mise à jour en direct
- 🕐 Boutons **Actuel** (dernière séance) / **Maintenant** (instant présent, à la minute) / **Aléatoire**

## Données

- **Historique journalier complet** du S&P 500 : **1950 → 2026** (source Yahoo Finance), embarqué dans `spx_data.js`
- **Intraday & live** : récupérés à la demande via le serveur local (limites gratuites Yahoo : 1m ≈ 5 j, 5m/15m ≈ 1 mois, 1h ≈ 3 mois)

## Lancement

### Mode complet (avec intraday + LIVE) — recommandé

Double-clique sur **`demarrer.bat`** (Windows).
Cela démarre le serveur local PowerShell et ouvre automatiquement :

```
http://localhost:8765/
```

> Le serveur (`live_server.ps1`) sert l'application **et** relaie les cours Yahoo (contourne le blocage CORS du navigateur).

### Mode simple (replay historique uniquement)

Double-clique sur `index.html` (ouverture en `file://`).
⚠️ Dans ce mode, les unités intraday et le LIVE ne fonctionnent pas (le navigateur bloque les requêtes réseau).

## Raccourcis clavier

| Touche | Action |
|---|---|
| `→` / `←` | Avancer / Reculer d'une bougie |
| `Espace` | Lecture / Pause |
| `B` | Achat (long) |
| `S` | Vente (short) |
| `F` | Clôturer la position |

## Structure du projet

| Fichier | Rôle |
|---|---|
| `index.html` | L'application complète (UI + logique + chart) |
| `spx_data.js` | Historique S&P 500 journalier 1950→2026 |
| `spx_daily.csv` | Données brutes (CSV) |
| `live_server.ps1` | Serveur local PowerShell + relais cours Yahoo |
| `demarrer.bat` | Lanceur (serveur + navigateur) |

## Avertissement

Outil **éducatif / d'entraînement**. Les données proviennent de sources gratuites (Yahoo Finance) et peuvent comporter des imprécisions. Le S&P 500 cash ne se shorte pas dans la réalité (ici simulé comme un future). Ceci n'est pas un conseil en investissement.
