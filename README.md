# IAClé

IAClé est PistisAI renommé pour le marché du Québec : le même logiciel et la même base de code, avec la marque, les assets, et les cibles de déploiement d'IAClé. [English](README.en.md)

![Interface de bureau IAClé](docs/assets/screenshots/desktop-main-hub.png)

*Les captures montrent une version de développement (`v1.6.0+641`) du code partagé avec PistisAI. L'habillage IAClé et l'interface finale sont en cours de préparation.*

> **Statut : en développement, pré-lancement.** Aucun client à ce jour. Le logiciel fonctionne, mais plusieurs fonctions de base sont encore en durcissement. Voir [Points à surveiller](#points-à-surveiller).

---

## Ce qu'est IAClé

IAClé installe un assistant intelligent chez le client, sur son ordinateur ou sur un mini-PC dédié. L'assistant peut clavarder, lire l'écran avec permission, agir sur le poste avec une permission à la fois, et joindre les services infonuagiques que le client utilise déjà — seulement si c'est sécuritaire, si le client consent, et si le fournisseur a été évalué selon la Loi 25.

Les flux qui sortent sont documentés et peuvent être retirés. Dans le service, l'employé approuve les envois et les décisions importantes.

## Pour qui

Les PME du Québec. D'abord en Estrie, puis plus loin au Québec, surtout les PME réglementées : juridique, santé, finance.

---

## Ce que l'assistant fait

| Capacité | Ce que ça donne | État |
| --- | --- | --- |
| **Clavardage** | Une conversation directe avec l'agent, sur le poste | Base |
| **Lecture d'écran et OCR** | Compréhension de l'écran, avec permission explicite | Base |
| **Actions sur le poste** | Applications, fenêtres, clavier et fichiers, une permission à la fois | Base |
| **Voix** | Conversation naturelle en parallèle du texte | En développement |
| **Avatar** | Présence et personnalité | Expérimental — en attente, hors de la v1 tant que les fonctions de base ne sont pas à 100 % |
| **Compétences et sessions** | Outils, tâches planifiées, reprise de session | Base |
| **Maillage privé** | Réseau privé entre les appareils du client | Base |

Hermes est le moteur principal. OpenClaw et les passerelles compatibles fonctionnent aussi. Ollama et LM Studio servent à la mémoire et aux embeddings. La définition détaillée du produit est dans [docs/index.md](docs/index.md).

---

## Les trois services

- **Audit de préparation.** Trois colonnes : ce que les outils font déjà, ce qui se fait encore à la main, ce qui reste à automatiser. On vérifie aussi si le PC actuel peut héberger l'agent. Sinon, le standard est le mini-PC Beelink GTi15 — du matériel sur mesure seulement si l'audit le montre.
- **Implantation.** Un parcours opérationnel, puis l'installation et le soutien. Exemples : tri des courriels, factures, réceptionniste bilingue, rapports, comptabilité.
- **Services gérés.** Suivi du système, aide pour la Loi 25, reprise des données.

---

## Démarrage rapide

1. **Faire l'audit de préparation** : vérifier le poste, les outils déjà en place et les flux de données.
2. **Choisir le moteur** : Hermes est le moteur principal; la connexion se fait pendant l'installation.
3. **Laisser les services infonuagiques désactivés** au départ. Le réglage par défaut est « non » : pas de modèles dans le nuage, pas de stockage dans le nuage, pas de rapports d'erreur, pas d'inscription d'appareil, pas d'appels de facturation.

![Services infonuagiques désactivés par défaut](docs/assets/screenshots/desktop-cloud-services-off.png)

Site : [iacle.app](https://iacle.app). Binaires publiés : [versions GitHub](https://github.com/iacle-solutions/iacle-app/releases/latest). Guide d'installation : [SETUP_GUIDE.md](docs/user-guide/SETUP_GUIDE.md).

---

## Comment ça tient ensemble

```text
  Poste ou mini-PC du client        ← l'agent tourne ici
        │
        │  réseau privé (Cloudflare Access, Tailscale ou VPN du client)
        ▼
  Appareils du client · services autorisés
        │
        ▼
  Hermes (moteur principal)
        │
        ├── fournisseurs locaux (Ollama, LM Studio)
        └── outils permis (écran, clavier, fichiers)
```

Site : [iacle.app](https://iacle.app). Binaires publiés : [versions GitHub](https://github.com/iacle-solutions/iacle-app/releases/latest).

---

## Carte de la documentation

| Nœud | Contenu |
| --- | --- |
| [Vue d'ensemble](docs/index.md) | Définition du logiciel |
| [Installation](docs/user-guide/SETUP_GUIDE.md) | Installer le poste |
| [Utilisation](docs/user-guide/USER_GUIDE.md) | S'en servir |
| [Architecture](docs/architecture/SYSTEM_ARCHITECTURE.md) | Comment le système est bâti |
| [Confidentialité et local-first](docs/governance/legal/PRIVACY.md) | Ce qui reste local et ce qui peut sortir |
| [Flux infonuagiques](docs/governance/legal/CLOUD_PROVIDER_DATA_FLOW.md) | Fournisseurs et données qui sortent |
| [Sauvegardes](docs/operations/backend/BACKUP_RECOVERY_QUICK_REFERENCE.md) | Reprise des données |
| [Déploiement](docs/deployment/DEPLOYMENT_OVERVIEW.md) | Chemins d'installation et d'hébergement |
| [Conditions](docs/governance/legal/TERMS.md) | Portée légale |
| [Contribution](CONTRIBUTING.md) | Travailler sur le projet |

Chaque page de documentation devrait renvoyer vers cette carte.

---

## Sécurité et Loi 25

L'agent fonctionne d'abord en local. Les actions sur le poste et la lecture d'écran demandent une permission explicite. Les services infonuagiques ne sont joints qu'après consentement et évaluation des facteurs relatifs à la vie privée. Les flux qui sortent sont documentés et réversibles.

Une faille se signale en privé : [avis de sécurité GitHub](https://github.com/iacle-solutions/iacle-app/security/advisories). Voir aussi [SECURITY.md](SECURITY.md).

---

## Points à surveiller

Ces éléments sont suivis ouvertement et ne doivent pas être présentés comme terminés :

- [La détection d'un modèle local ne doit pas confondre RAM et VRAM](https://github.com/pistisAI/pistisai-app/issues/1220)
- [L'assistant d'accueil ne s'adapte pas aux fenêtres courtes](https://github.com/pistisAI/pistisai-app/issues/1225)
- [L'assistant d'accueil présente encore l'avatar expérimental](https://github.com/pistisAI/pistisai-app/issues/1227)
- [Le nombre d'étapes diffère entre les versions](https://github.com/pistisAI/pistisai-app/issues/1228)

---

## Contribution et licence

Ce dépôt est un fork synchronisé de PistisAI : documentation et assets seulement, aucune fonctionnalité propre à la marque dans le code ([issue #26](https://github.com/iacle-solutions/iacle-app/issues/26)). Les tâches passent par un todo Basecamp, puis une issue GitHub auto-assignée et une PR liée. La traduction anglaise [README.en.md](README.en.md) est secondaire; le présent fichier est la source.

Voir [LICENSE](LICENSE) pour la licence.
