# m1-ingestion - TP NovaMarket

TP du cours **Collecte et ingestion de données** (M1 Data IA, YNOV 2026-2027).
Le projet fait passer des données de plusieurs sources (API paginée, CSV, PostgreSQL) vers Kafka et PostgreSQL, avec validation, gestion des rejets et des doublons.

## Mon poste

Les livrets sont écrits pour **Ubuntu / WSL2**, mais j'ai tout fait sur un **MacBook Air Intel 2020** (x86_64, macOS 15). J'ai donc dû adapter certaines commandes.

- Python 3.14 dans un `.venv`
- Java 25 (Temurin), Kafka 4.4.0 en mode KRaft (sans Docker)
- PostgreSQL 18.7 avec **Postgres.app**

## Commandes adaptées pour macOS

| Livret (Linux) | Sur mon Mac | Pourquoi |
|---|---|---|
| `ss -ltnp` / `ss -ltn "sport = :PORT"` | `lsof -nP -iTCP:PORT -sTCP:LISTEN` | `ss` n'existe pas sur macOS |
| `free -h` | `sysctl hw.memsize` | `free` n'existe pas sur macOS |
| `cat /etc/os-release` | `sw_vers` | pas de `/etc/os-release` sur Mac |
| vérification / choix du JDK | `/usr/libexec/java_home -V` | les JDK sont gérés différemment sur Mac |
| `apt install` (PostgreSQL) | Postgres.app | pas d'`apt`, et Homebrew voulait tout compiler sur Mac Intel |
| `PG_BIN` de l'installation Linux | `PG_BIN=/Applications/Postgres.app/Contents/Versions/18/bin` | réglé dans `infra/env.sh` |
| `uv pip install --python "$PY" ...` | `"$PY" -m pip install ...` | `uv` pas installé sur mon Mac, pip fait pareil dans le `.venv` (S7) |
| `install-seaweedfs.sh` / `stockage-s78.sh` (kit S8) | archive `darwin_amd64` + `shasum -a 256`, ports vérifiés avec `lsof` | le kit est prévu pour Ubuntu (S8) |

À savoir aussi :
- J'ai ajouté `export PATH="$PG_BIN:$PATH"` dans `infra/env.sh`, sinon `psql` n'est pas trouvé.
- Il faut activer le venv **avant** `source infra/env.sh`. Si on réactive le venv après, il remet l'ancien PATH et on perd `psql`.
- Le projet doit être dans `~/Projects/m1-ingestion`, pas dans un dossier OneDrive ou avec des espaces / `&` dans le chemin.

## Ports

Tout est en local (127.0.0.1), configuré dans `infra/ports.env` :

| Service | Port |
|---|---|
| Kafka (clients) | 9092 |
| Kafka (contrôleur KRaft) | 9093 |
| PostgreSQL du projet | 15432 |
| API NovaMarket | 8000 |

## Lancement

Kafka et PostgreSQL ne sont pas dans le dépôt (dossier `.runtime/` ignoré). Pour les recréer, il faut suivre les livrets S2 (Kafka) et S3 (PostgreSQL). Ensuite :

```bash
# dans chaque terminal
cd ~/Projects/m1-ingestion
source .venv/bin/activate
source infra/env.sh

# T1 - Kafka
"$K/kafka-server-start.sh" .runtime/kafka.properties

# T2 - PostgreSQL (si arrêté) puis les scripts
"$PG_BIN/pg_ctl" -D .runtime/pg-data status || bash infra/pg-start.sh
export PGPASSWORD="$(<.runtime/pg-password)"

# T3 - API
python -m novamarket.api
```

Exemple (S6) :

```bash
python -m novamarket.pipeline_s6 --scope s6-normal-groupe01
```

## Structure

```
docs/         journaux de chaque séance (S2.md à S6.md)
donnees/      CSV produits (normal + anomalies)
examples/     producteur / consommateur Python du S2
infra/        ports, variables d'env, config Kafka, scripts SQL
novamarket/   API, collecteur, producteur, consommateur, pipeline S6
```

## Séances

| Séance | Sujet | Journal |
|---|---|---|
| S2 | Kafka en KRaft, topics, partitions, consumer groups | [docs/S2.md](docs/S2.md) |
| S3 | API → Kafka → PostgreSQL, reprise et idempotence | [docs/S3.md](docs/S3.md) |
| S4 | API paginée, retries et erreurs HTTP | [docs/S4.md](docs/S4.md) |
| S5 | Trois sources : API, CSV et PostgreSQL | [docs/S5.md](docs/S5.md) |
| S6 | Validation, rejets, doublons et traçabilité | [docs/S6.md](docs/S6.md) |
| S7 | Qualité : Pydantic et Great Expectations | [docs/S7.md](docs/S7.md) |
| S8 | Stockage S3 (SeaweedFS), logs et alertes | [docs/S8.md](docs/S8.md) |
