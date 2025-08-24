# BaseWeb

<p align="center">
  <img src="logo.png" alt="BaseWeb Logo" />
</p>

<p align="center">
  <b>BaseWeb</b> est un gamemode <b>squelette</b> pour <a href="https://store.steampowered.com/app/4000/Garrys_Mod/">Garry’s Mod</a>, 
  conçu avec une structure <b>MVC</b> et une UI en <b>HTML/CSS/JS (via DHTML)</b>.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Garry's%20Mod-Lua-blue" />
  <img src="https://img.shields.io/badge/UI-HTML%2FCSS%2FJS-brightgreen" />
  <img src="https://img.shields.io/badge/Status-WIP-orange" />
</p>

---

## ✨ Fonctionnalités

- ⚙️ **Structure MVC légère**
  - `core/` : config, net, events, utils
  - `models/` : données (ex. PlayerStats)
  - `controllers/` : logique serveur/client
  - `ui/` : HUD + interfaces DHTML
- 🧍 **HUD custom** (HP, Armor, XP/Level)
- 📋 **Scoreboard custom** (Nom, Ping, Level, Group)
- 🆙 **Système d’XP / Level**
  - +5 XP par kill NPC
  - `bw_givexp <amount>` pour debug
- 🔑 **Système Admin**
  - Groupes : `user`, `mod`, `admin`, `owner`
  - Commandes : `bw_setgroup <ident> <group>`
  - Réplication des stats/groupes côté client
- 🌐 **UI Web (F2)** avec bridge **Lua ↔ JS**

---

## 📦 Installation

1. Clone ou copie le repo dans :
   ```bash
   garrysmod/gamemodes/
   ```

3. Lance **Garry’s Mod** → Nouvelle Partie → choisis le gamemode **BaseWeb**.

---

## 🎮 Commandes utiles

- Donner de l’XP :
  ```bash
  bw_givexp 50
  ```

- Changer de groupe admin (console serveur) :
  ```bash
  bw_setgroup <steamid|steam64|nick> <group>
  ```
  Exemples :
  ```bash
  bw_setgroup STEAM_1:1:123456 admin
  bw_setgroup "MonPseudo" owner
  ```

---

## 🛠️ Développement

- 🔧 **UI modifiable** dans `gamemode/ui/cl_ui.lua` ou fichiers `ui/html/`
- 📂 **Modules faciles à ajouter** : crée un `model/` + `controller/`
- 🐛 **Debug mode** : active `BASEWEB.Debug = true` dans `core/sh_boot.lua`

---

## 📸 Captures d’écran

_(à compléter — ajoute tes screenshots ici)_

<p align="center">
  <img src="./screenshots/ui.png" width="400" />
  <img src="./screenshots/hud.png" width="400" />
</p>

---

## 📌 Roadmap

- [ ] Inventaire simple (DHTML)
- [ ] Système de monnaie
- [ ] Panneau admin complet (UI web)
- [ ] Sauvegarde persistante des stats/groupes
- [ ] Quêtes / missions dynamiques

---

## 📜 Licence

Projet librement réutilisable et modifiable.  
Aucune garantie — utilise à tes risques et périls 😉
