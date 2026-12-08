# AI Helpdesk Copilot

A web-based IT support application for creating, managing, investigating, and resolving support tickets. This repository demonstrates an end-to-end local DevOps implementation: application development, PostgreSQL, Docker, automated testing, CI, security scanning, container-image publishing, Kubernetes, Helm, Terraform, Consul, Prometheus, and Grafana.

> **V1 scope:** The current application is a helpdesk ticket-management system. AI-generated summaries, automatic ticket classification, and retrieval-augmented generation (RAG) are not implemented in this version. The project name is retained, but the README does not claim those AI features exist.

## Project status

**The agreed local DevOps V1 implementation is complete.** The application was deployed and verified on Minikube, the CI workflow and GHCR publishing were implemented, the Terraform/Consul and Helm integration was completed, and a four-panel Grafana dashboard was exported and committed to the repository.

The Minikube cluster is currently **stopped**. This was intentional: the 2 GiB Minikube container reached its memory limit and recorded OOM kills during the combined workload. The deployment is implemented, but sustained cluster reliability under the full workload was not established. The README records this limitation rather than describing the local cluster as production-stable.

### Implementation summary

| Area | V1 status | Evidence / location |
|---|---|---|
| FastAPI application and web UI | Implemented | Application source and API endpoints |
| PostgreSQL persistence | Implemented | PostgreSQL StatefulSet and PVC |
| SQLAlchemy and Alembic | Implemented and verified | Two migration revisions |
| Docker and Docker Compose | Implemented | `Dockerfile`, `compose.yaml` |
| Automated tests | 17 tests previously passed | `pytest` / GitHub Actions |
| CI and security scans | Implemented | `.github/workflows/tests.yaml` |
| Image publishing | Implemented | GitHub Container Registry (GHCR) |
| Kubernetes | Deployed and verified | Minikube profile `helpdesk-local` |
| Helm | Deployed and tested | Release `helpdesk-helm`, revision 8 at final check |
| Terraform and Consul | Implemented | `terraform-consul-lab/` |
| Prometheus | Installed and targets initially verified | `monitoring/prometheus-values.yaml` |
| Grafana | Installed and datasource verified | `monitoring/grafana-values.yaml` |
| Grafana dashboard | Four panels created and exported | `monitoring/dashboards/ai-helpdesk-kubernetes-monitoring.json` |
| Architecture documentation | Added | PNG and SVG under `docs/architecture/` |
| PostgreSQL and Terraform backups | Created and structurally verified | Outside the repository; see [Backups](#backups-and-data-protection) |

## Application features

- Browser-based IT support dashboard.
- Create, view, filter, and update support tickets.
- Filter tickets by status and priority.
- Persistent PostgreSQL storage.
- Request validation and controlled error responses.
- Application logging.
- Liveness and readiness endpoints.
- Automated API tests.

### Ticket statuses

- `Open`
- `In Progress`
- `Resolved`

### Ticket priorities

- `Low`
- `Medium`
- `High`

## Technology stack

| Layer | Technology | Role |
|---|---|---|
| Frontend | HTML, CSS, JavaScript | Browser-based ticket interface |
| Backend | Python, FastAPI | REST API and application logic |
| Database | PostgreSQL | Persistent ticket data |
| ORM / database driver | SQLAlchemy, Psycopg | Database access |
| Schema migrations | Alembic | Version-controlled schema changes |
| Testing | Pytest, HTTPX | Automated API tests |
| Version control | Git, GitHub | Source and configuration management |
| Containerization | Docker | Application images and containers |
| Local development | Docker Compose | Local multi-container setup |
| CI | GitHub Actions | Tests and quality/security workflow |
| Dependency scan | pip-audit | Python dependency vulnerability audit |
| Source scan | Bandit | Python source-code security checks |
| Secret scan | Gitleaks | Secret detection |
| Image scan | Trivy | Container image vulnerability scan |
| Image registry | GitHub Container Registry | Stores application images |
| Orchestration | Kubernetes / Minikube | Local workload orchestration |
| Packaging | Helm | Kubernetes application release |
| Infrastructure as Code | Terraform | Local Kubernetes resource management |
| Terraform state backend | Consul | Remote Terraform state and locking |
| Metrics | Prometheus | Infrastructure and Kubernetes metrics |
| Dashboards | Grafana | Metrics visualization |

Ansible, Argo CD, Flux, Loki, and a separate logging stack are not part of this V1 implementation. FastAPI-specific Prometheus instrumentation is also outside the completed V1 scope. AWS deployment is a future optional extension, not a deployed component of this project.

## Architecture

### End-to-end DevOps workflow

![AI Helpdesk Copilot DevOps architecture](docs/architecture/AI_Helpdesk_Copilot_DevOps_Architecture.png)

[Open the scalable SVG architecture diagram](docs/architecture/AI_Helpdesk_Copilot_DevOps_Architecture.svg).

### CI and image publishing

```text
Developer
   |
   v
Git repository (GitHub)
   |
   v
GitHub Actions
   |
   +--> Pytest
   +--> pip-audit
   +--> Gitleaks
   +--> Bandit
   +--> Docker build
   +--> Trivy image scan
   |
   v
GitHub Container Registry (GHCR)
   |
   |  Commit-specific image tag and latest tag
   v
Published application image
```

### Local deployment workflow

CI and image publishing are automated. Deployment to the local Minikube cluster is intentionally performed manually using Terraform and Helm.

```text
Operator
   |
   v
Terraform configuration -----------------> Consul remote state
   |
   v
Helm provider / existing Helm release
   |
   v
Minikube Kubernetes cluster
   |
   +--> Helpdesk Service --> FastAPI Deployment
   |                              |
   |                              v
   |                       PostgreSQL Service
   |                              |
   |                              v
   |                       PostgreSQL StatefulSet
   |                              |
   |                              v
   |                         Persistent PVC
   |
   +--> Prometheus <-- Kubernetes / node metrics
              |
              v
           Grafana
              |
              v
       Four-panel dashboard
```

### Application request flow

1. A user opens the browser-based frontend.
2. The frontend sends HTTP requests to the FastAPI application.
3. FastAPI validates requests and performs ticket operations.
4. SQLAlchemy communicates with PostgreSQL.
5. PostgreSQL stores ticket records on persistent storage.

## Repository layout

The main project files relevant to the V1 implementation include:

```text
ai-helpdesk-copilot/
├── .github/
│   └── workflows/
│       └── tests.yaml
├── docs/
│   ├── architecture/
│   │   ├── AI_Helpdesk_Copilot_DevOps_Architecture.png
│   │   └── AI_Helpdesk_Copilot_DevOps_Architecture.svg
│   ├── requirements.md
│   ├── progress.md
│   ├── ci-cd.md
│   └── security-scan.md
├── monitoring/
│   ├── dashboards/
│   │   └── ai-helpdesk-kubernetes-monitoring.json
│   ├── grafana-values.yaml
│   └── prometheus-values.yaml
├── terraform-consul-lab/
├── backend/
├── frontend/
├── migrations/
├── tests/
├── Dockerfile
├── compose.yaml
├── alembic.ini
├── requirements.txt
├── requirements-dev.txt
└── README.md
```

The tree above highlights the main implementation areas; it is not an exhaustive listing of every source file.

## Local development with Docker Compose

### Prerequisites

- Git
- Docker Desktop with Docker Compose
- Python 3.13 for local test execution
- VS Code or another code editor

### 1. Clone the repository

```bash
git clone https://github.com/GowthamThalluri/ai-helpdesk-copilot.git
cd ai-helpdesk-copilot
```

### 2. Configure environment variables

Create a local environment file from the example:

```bash
cp .env.example .env
```

Edit `.env` and set the database values for the local environment. Never commit `.env`, passwords, tokens, or production credentials to GitHub.

### 3. Create the persistent Docker volume

The Compose configuration uses the external named volume `ai_helpdesk_pgdata`:

```bash
docker volume create ai_helpdesk_pgdata
```

### 4. Build and start the application

```bash
docker compose up -d --build
```

The expected startup sequence is:

1. PostgreSQL starts.
2. PostgreSQL passes its health check.
3. The one-off migration service runs `alembic upgrade head`.
4. FastAPI starts after the migration service completes successfully.

### 5. Verify the Compose services

```bash
docker compose ps -a
```

Expected states:

- PostgreSQL: running and healthy.
- Migration service: exited with code `0` after successful migration.
- FastAPI: running.

### 6. Open the application

- Frontend: <http://127.0.0.1:8000/>
- Liveness: <http://127.0.0.1:8000/health>
- Readiness: <http://127.0.0.1:8000/ready>
- Ticket API: <http://127.0.0.1:8000/tickets>

Expected liveness response:

```json
{"status": "healthy"}
```

Expected readiness response while PostgreSQL is available:

```json
{"status": "ready", "database": "connected"}
```

### 7. Inspect logs

```bash
docker compose logs app
docker compose logs migrate
docker compose logs postgres
```

### 8. Stop the Compose application

```bash
docker compose down
```

This removes the Compose containers and network but retains the external PostgreSQL volume. Do not remove `ai_helpdesk_pgdata` unless you intentionally want to delete the data stored in that volume.

## Database schema and migrations

The application uses PostgreSQL for persistent ticket storage and Alembic for schema versioning.

### Migration history

| Revision | Description |
|---|---|
| `e91d904ff8b7` | Create the tickets table and historical index |
| `f1b9ab28aaf3` | Remove the redundant tickets ID index |

The initial revision represents the original database schema. The second revision removes an unnecessary secondary index on the primary-key column; PostgreSQL already creates an index for a primary key.

### Fresh database initialization

The migration service executes:

```bash
alembic upgrade head
```

The migration service is a one-off task. FastAPI starts after it completes successfully.

### Existing database baseline

An existing database created before Alembic was introduced must be backed up and checked against the initial migration before it is baselined.

```bash
docker compose build app
docker compose run --rm migrate alembic stamp e91d904ff8b7
docker compose up -d --build
```

The `stamp` command records the initial revision without executing the initial table-creation migration. Do not run it against a fresh database or an existing database whose schema has not been checked.

### Health and readiness behavior

- `GET /health` confirms that the FastAPI process is responding.
- `GET /ready` performs a lightweight database check and reports whether PostgreSQL is reachable.

| Scenario | `/health` | `/ready` |
|---|---|---|
| PostgreSQL available | HTTP 200 | HTTP 200 |
| PostgreSQL unavailable | HTTP 200 | HTTP 503 |
| PostgreSQL recovered | HTTP 200 | HTTP 200 |

This behavior was verified during a controlled PostgreSQL outage and recovery exercise.

## Automated testing

The project uses Pytest and HTTPX. Tests use an isolated in-memory SQLite database so they do not modify the actual PostgreSQL database.

### Create the test environment

```bash
python -m venv .venv
source .venv/Scripts/activate
python -m pip install -r requirements-dev.txt
```

### Run tests

```bash
python -m pytest -q
```

**Previously verified result:** 17 tests passed locally and the GitHub Actions test job passed during the implementation milestones.

Test coverage includes:

- Liveness and readiness endpoints.
- Simulated database failures.
- Ticket creation, listing, filtering, retrieval, and updates.
- Missing-ticket responses.
- Invalid priorities and status filters.
- Required-field validation and invalid titles.
- Controlled validation and error responses.

## Database reliability and backups

### Controlled PostgreSQL outage and recovery

The exercise completed on 12 November 2026:

1. Verified `/health` and `/ready` while PostgreSQL was healthy.
2. Stopped only the PostgreSQL Compose service.
3. Confirmed FastAPI remained running and `/health` returned HTTP 200.
4. Confirmed `/ready` returned HTTP 503 while PostgreSQL was unavailable.
5. Restarted PostgreSQL and waited for its health check.
6. Confirmed `/ready` returned HTTP 200 after recovery.
7. Confirmed the five original tickets remained available at that time.

### Backup and restore exercise

A PostgreSQL custom-format backup was created and inspected using `pg_restore --list`. It included the tickets table, data, Alembic version information, and ticket ID sequence. The backup was restored into a separate temporary PostgreSQL database. The five original tickets and Alembic revision were verified in the restored database. Temporary restore resources were removed without overwriting the original database volume.

### Backups created on 8 December 2026

The following files were created outside the Git repository:

```text
C:\Users\gowth\ai-helpdesk-copilot-backups\
├── postgres-backup.sql
└── terraform-state-backup.json
```

The PostgreSQL SQL dump was structurally checked and contained **9 ticket records**. The Terraform state backup was parsed as JSON and contained **2 resources**. Terraform state can contain sensitive values; keep both backups private and do not commit them to GitHub.

These checks confirm that the backup files are present and structurally readable. They are not a substitute for periodically performing a separate restore test against a disposable database.

## CI, security scanning, and image publishing

GitHub Actions workflow:

`.github/workflows/tests.yaml`

### Workflow stages

| Stage | Tool | Purpose |
|---|---|---|
| Tests | Pytest | Runs application tests |
| Dependency audit | pip-audit | Checks Python dependencies |
| Secret scan | Gitleaks | Scans for secrets |
| Source-code scan | Bandit | Checks Python source code |
| Image build | Docker | Builds the application image |
| Container scan | Trivy | Scans the built image |
| Image publish | Docker / GHCR | Publishes the verified image on pushes to `main` |

### Container image

The image repository is:

```text
ghcr.io/gowthamthalluri/ai-helpdesk-copilot
```

The workflow publishes a commit-specific tag and a `latest` tag after the configured checks and image scan succeed. Publishing to GHCR was implemented and verified during the project.

### Security controls

The Docker image uses a Python slim base image, runs the application as a non-root user, installs dependencies during the image build, and removes pip from the final runtime image. Debian package updates were applied after Trivy identified fixable HIGH findings.

A local Trivy scan of the rebuilt image reported zero **fixable** HIGH and CRITICAL OS/Python findings. This is not a claim that the image has no vulnerabilities of any severity. See [Security Scan Documentation](docs/security-scan.md) for the recorded findings and decisions.

### Deployment model

CI and GHCR publishing are automated. Deployment to local Minikube is a deliberate manual operation managed through Terraform and Helm. GitHub Actions does not automatically deploy to the local Minikube cluster.

See [CI/CD Pipeline Documentation](docs/ci-cd.md).

## Kubernetes and Minikube

The local cluster used in this project:

| Setting | Value |
|---|---|
| Minikube profile | `helpdesk-local` |
| Kubernetes context | `helpdesk-local` |
| Kubernetes version | `v1.37.0` |
| Minikube version | `v1.39.0` |
| Application namespace | `helpdesk` |
| Monitoring namespace | `monitoring` |
| Consul namespace | `consul-lab` |

### Kubernetes features implemented

- FastAPI Deployment and Service.
- PostgreSQL StatefulSet and Service.
- ConfigMaps and Secrets.
- PersistentVolumeClaims.
- Startup, liveness, and readiness probes.
- Resource requests and limits.
- Horizontal Pod Autoscaler configuration.

### Useful inspection commands

Start the existing cluster when needed:

```bash
minikube start -p helpdesk-local
```

Check the node and workloads:

```bash
kubectl --context=helpdesk-local get nodes
kubectl --context=helpdesk-local get pods -A
kubectl --context=helpdesk-local get pvc -A
```

Access the Helpdesk application:

```bash
kubectl --context=helpdesk-local port-forward \
  -n helpdesk service/helpdesk-helm-ai-helpdesk 8080:80
```

Then open <http://localhost:8080/>. The API endpoints are `/health`, `/ready`, and `/tickets`.

### Final application smoke test

On 8 December 2026, the deployed application was tested through the Kubernetes Service port-forward:

| Endpoint | Observed result |
|---|---|
| `/health` | HTTP 200, `{"status":"healthy"}` |
| `/ready` | HTTP 200, database connected |
| `/tickets` | HTTP 200, 9 ticket records returned |

This verifies application and database connectivity at the time of the test. It does not establish sustained cluster reliability.

## Helm

The application is packaged and deployed using the existing Helm chart.

| Setting | Value |
|---|---|
| Chart | `ai-helpdesk` |
| Chart version | `0.1.0` |
| Release | `helpdesk-helm` |
| Namespace | `helpdesk` |
| Last verified release revision | `8` |

Useful commands, after starting Minikube:

```bash
helm status helpdesk-helm -n helpdesk
helm history helpdesk-helm -n helpdesk
helm test helpdesk-helm -n helpdesk
```

The Helm connection test completed successfully during the final verification.

## Terraform and Consul

Terraform manages the local Kubernetes namespace and the existing Helpdesk Helm release. The working directory is:

```text
terraform-consul-lab/
```

Consul provides the remote Terraform state backend and state locking. Start the cluster before reconnecting to the local Consul service.

```bash
minikube start -p helpdesk-local
kubectl --context=helpdesk-local port-forward \
  -n consul-lab service/consul 8500:8500
```

Keep the port-forward terminal open while running Terraform commands in another terminal. The backend endpoint used by this local setup is `127.0.0.1:8500`.

The current Terraform state was exported on 8 December 2026 to the external backup folder described in [Backups](#backups-and-data-protection). Do not commit Terraform state or state backups: they may contain sensitive values.

### Historical AWS Terraform work

The repository retains historical Terraform work for an AWS network foundation (commit `4934361`). The previous AWS account was closed. This project does not claim to have a current AWS deployment. Do not apply the historical AWS configuration or state to another account without first reviewing and rebuilding the configuration for that environment.

## Monitoring and observability

Prometheus and Grafana were installed in the `monitoring` namespace. Their Helm values files are committed to the repository:

- `monitoring/prometheus-values.yaml`
- `monitoring/grafana-values.yaml`

### Prometheus

The Prometheus configuration includes:

- One Prometheus server replica.
- Seven-day metric retention.
- 2 GiB persistent storage.
- Resource requests and limits.
- kube-state-metrics.
- Node Exporter.
- Alertmanager and Pushgateway disabled.

Prometheus initially discovered eight scrape time series, and the `up` query returned `1` for all eight during the initial validation. This was a point-in-time verification, not a guarantee of continuous availability.

After starting Minikube, Prometheus can be accessed with:

```bash
kubectl --context=helpdesk-local port-forward \
  -n monitoring service/prometheus-server 9090:80
```

Open <http://localhost:9090>.

### Grafana

Grafana was installed with:

- One replica.
- 1 GiB persistent storage.
- Admin credentials supplied through an existing Kubernetes Secret.
- Prometheus configured as the default datasource.
- Startup and readiness probes.
- CPU and memory requests and limits.

The configured datasource URL is:

```text
http://prometheus-server.monitoring.svc.cluster.local
```

After starting Minikube, access Grafana with:

```bash
kubectl --context=helpdesk-local port-forward \
  -n monitoring service/grafana 3000:80
```

Open <http://localhost:3000> and sign in with the admin credentials configured in the Kubernetes Secret. Do not put the password in this README or in Git.

### Consolidated Grafana dashboard

One dashboard contains the following four panels:

1. **Node CPU Utilization** — time series.
2. **Node Memory Utilization** — time series.
3. **Container CPU Usage** — time series.
4. **Prometheus Target Availability** — stat panel.

The exported dashboard JSON is committed at:

`monitoring/dashboards/ai-helpdesk-kubernetes-monitoring.json`

The dashboard was manually imported into Grafana using the UID `ai-helpdesk-k8s-monitoring`. The JSON is retained in GitHub so the dashboard can be imported again. It is not currently configured as an automatically provisioned dashboard.

### Monitoring limitation

The Minikube cluster experienced repeated memory-related restarts. Metrics Server and kube-state-metrics intermittently failed health checks, and the Kubernetes Metrics API was intermittently unavailable. Prometheus and Grafana were running at the final workload inspection, but the high historical restart counts mean sustained monitoring reliability was not demonstrated.

The dashboard covers infrastructure and container metrics. FastAPI-specific Prometheus instrumentation was not added in V1. This is an explicit scope boundary, not an unfinished V1 deliverable.

## Resource limitation and final cluster state

The development laptop has 8 GB of physical RAM. The Minikube Docker container was configured with a 2 GiB memory limit, a 2 GiB memory-and-swap limit, and a 2 CPU limit.

During the combined Helpdesk, PostgreSQL, Consul, Prometheus, and Grafana workload, the Minikube container reached its memory limit. Its cgroup recorded OOM events and process kills. Several workloads accumulated restarts and health-probe timeouts. The evidence confirms memory exhaustion occurred; it does not prove that every individual restart was caused by OOM.

The cluster was stopped safely on 8 December 2026:

```bash
minikube stop -p helpdesk-local
```

The command reported one node stopped. A subsequent `minikube status -p helpdesk-local` reported the host, kubelet, and API server as Stopped. Stopping Minikube preserves the cluster and its persistent volumes; it does not delete them. The cluster can be started again with `minikube start -p helpdesk-local` when needed, subject to available host memory.

Four PVCs were Bound at the final pre-shutdown inspection:

- Consul: `data-consul-0` (1 GiB).
- PostgreSQL: `postgres-data` (1 GiB).
- Grafana: `grafana` (1 GiB).
- Prometheus: `prometheus-server` (2 GiB).

A Bound PVC indicates that the claim is associated with a volume; it is not by itself a full database integrity test. The PostgreSQL and Terraform backup files were separately checked as described above.

## Project documentation

| Document | Description |
|---|---|
| [Project Requirements](docs/requirements.md) | Original application requirements and scope |
| [Project Progress](docs/progress.md) | Implementation history and final status |
| [CI/CD Pipeline](docs/ci-cd.md) | GitHub Actions pipeline and image publishing |
| [Security Scan](docs/security-scan.md) | Trivy findings and security decisions |
| [Architecture PNG](docs/architecture/AI_Helpdesk_Copilot_DevOps_Architecture.png) | Architecture diagram |
| [Architecture SVG](docs/architecture/AI_Helpdesk_Copilot_DevOps_Architecture.svg) | Scalable architecture diagram |
| [Grafana dashboard JSON](monitoring/dashboards/ai-helpdesk-kubernetes-monitoring.json) | Exported four-panel dashboard |

## V1 scope decisions and future extensions

The following items are deliberately outside the completed local DevOps V1 scope. They are not blockers to considering V1 complete:

- Real AWS deployment and AWS-hosted infrastructure.
- Ansible configuration management.
- Argo CD, Flux, or another GitOps controller.
- Loki or a separate centralized logging stack.
- FastAPI-specific Prometheus instrumentation.
- AI-generated ticket summaries, automatic classification, and RAG-based assistance.
- Browser-based end-to-end UI testing beyond the existing API test suite.

These may be implemented in a future version if the project requirements change. The current V1 scope is documented as complete, with the local Minikube reliability limitation explicitly disclosed.

## Repository and container registry

- **GitHub repository:** <https://github.com/GowthamThalluri/ai-helpdesk-copilot>
- **GHCR package:** <https://github.com/GowthamThalluri/ai-helpdesk-copilot/pkgs/container/ai-helpdesk-copilot>

---

**Project objective:** Demonstrate practical DevOps engineering through application containerization, automated CI and security scanning, container-image publishing, Kubernetes orchestration, Helm deployment, Terraform infrastructure management, persistent storage, monitoring, backup and recovery, and production-style troubleshooting.
