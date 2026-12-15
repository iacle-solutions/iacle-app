# IAClé

**IAClé installs an intelligent assistant on the client's computer or on a dedicated mini-PC.**

[Français](README.md)

> This English page is a secondary translation. The French `README.md` is the source.

> **Status: in development, pre-launch.** No customers to date. Several core features are still being hardened. See [Known rough edges](#known-rough-edges).

## What it is

IAClé installs an intelligent assistant on the client's computer or on a dedicated mini-PC. It can chat, read the screen with permission, act on the workstation one permission at a time, and reach cloud services the client already uses — only when that is secure, the client consents, and the provider has been assessed under Québec's Law 25. Outbound flows are documented and can be removed. The employee approves sends and important decisions.

## Who it is for

Québec SMEs, starting in Estrie and then across the province, especially regulated businesses: legal, health, finance.

## What the assistant does

| Capability | State |
| --- | --- |
| Chat, skills, sessions, scheduled tasks | Core |
| Screen reading and OCR with explicit consent | Core |
| Workstation actions, one permission at a time | In development (backends not implemented yet) |
| Private device mesh | Core |
| Voice | In development |
| Avatar | Experimental and parked until core features work 100% |

Hermes is the primary runtime. OpenClaw and compatible gateways also work. Ollama and LM Studio provide memory and embeddings. The full product definition is in [docs/index.md](docs/index.md).

## Three services

- **Readiness audit** — what the tools already do, what is still manual, what remains to automate; includes a check of whether the current PC can host the agent. Otherwise the standard is a Beelink GTi15 mini-PC, with custom hardware only when the audit calls for it.
- **Implementation** — an operational path, then installation and support. Examples: email triage, invoices, bilingual receptionist, reports, bookkeeping.
- **Managed services** — system monitoring, Law 25 help, data recovery.

Site: [iacle.app](https://iacle.app). Published binaries: [GitHub Releases](https://github.com/iacle-solutions/iacle-app/releases/latest).

## How it fits together

```mermaid
flowchart LR
    A[Client workstation or mini-PC] --> B[Hermes]
    B --> C[Client devices]
    B --> D[Permitted tools]
    B --> E[Local providers]
    C --> F[Private tunnel]
    D --> F
    E --> F
    F --> G[Approved client services]
```

The private network runs through Cloudflare Access, Tailscale or the client's VPN. The agent reaches a service only after consent and provider review.

## Documentation map

| Node | Content |
| --- | --- |
| [Overview](docs/index.md) | Product definition |
| [Setup](docs/user-guide/SETUP_GUIDE.md) | Install the workstation |
| [Use](docs/user-guide/USER_GUIDE.md) | Everyday usage |
| [Architecture](docs/architecture/SYSTEM_ARCHITECTURE.md) | How the system is built |
| [Privacy](docs/governance/legal/PRIVACY.md) | What stays local and what can leave |
| [Cloud flows](docs/governance/legal/CLOUD_PROVIDER_DATA_FLOW.md) | Providers and outbound data |
| [Backups](docs/operations/backend/BACKUP_RECOVERY_QUICK_REFERENCE.md) | Recovery |
| [Deploy](docs/deployment/DEPLOYMENT_OVERVIEW.md) | Installation and hosting paths |
| [Terms](docs/governance/legal/TERMS.md) | Legal scope |
| [Contributing](CONTRIBUTING.md) | Working on the project |

Every documentation node should link back to this map.

## Security and Law 25

The agent runs locally first. Workstation actions and screen reading require explicit permission. Cloud services are reached only after consent and a privacy impact assessment. Outbound flows are documented and reversible.

Report a vulnerability privately through [GitHub security advisories](https://github.com/iacle-solutions/iacle-app/security/advisories).

## Known rough edges

These items are tracked openly in the upstream repository and are not ready:

- [Local model capability must not treat system RAM as VRAM](https://github.com/pistisAI/pistisai-app/issues/1220)
- [Welcome wizard does not adapt to short viewports](https://github.com/pistisAI/pistisai-app/issues/1225)
- [Wizard still promotes the experimental avatar](https://github.com/pistisAI/pistisai-app/issues/1227)
- [Wizard step count differs between builds](https://github.com/pistisAI/pistisai-app/issues/1228)

## Contribution and licence

This repository is a synchronized fork: documentation and assets only, no brand-specific code ([issue #26](https://github.com/iacle-solutions/iacle-app/issues/26)). See [LICENSE](LICENSE).

IAClé interface screenshots will be added when a working IAClé environment is available. Until then, the diagrams and tables above are the reference visuals.
