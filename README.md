# AI Helpdesk Copilot

A web-based IT support application for creating, managing, investigating, and resolving support tickets.

This project demonstrates an end-to-end DevOps implementation covering application development, PostgreSQL, Docker, automated testing, CI/CD, container security, Kubernetes, Helm, Terraform, Prometheus, and Grafana.

The primary implementation and deployment environment is local Kubernetes using Minikube. GitHub Actions automates application testing, security checks, Docker image building, and publishing to GitHub Container Registry (GHCR).

## 1. Project Status

### Completed

- FastAPI application with a browser-based frontend.
- PostgreSQL database integration.
- SQLAlchemy and Alembic database migrations.
- Docker and Docker Compose.
- 17 automated application tests.
- GitHub Actions CI pipeline.
- Dependency, source-code, secret, and container security scanning.
- Docker image publishing to GHCR.
- Kubernetes application deployment using Minikube.
- Helm chart deployment and verification.
- PostgreSQL StatefulSet and persistent storage.
- Kubernetes health and readiness probes.
- Horizontal Pod Autoscaler configuration.
- Terraform infrastructure management.
- Consul remote backend for Terraform state.
- Terraform management of the existing Helm release.
- Prometheus installation and Kubernetes metrics collection.
- Grafana installation and Prometheus datasource configuration.
- PostgreSQL backup and restore exercises.
- Database outage and recovery verification.

### Remaining work

- Complete the Grafana monitoring dashboard.
- Complete application-level monitoring instrumentation.
- Finalize troubleshooting and operations documentation.
- Perform final project verification and prepare portfolio screenshots.

**Current environment limitation:** The local Minikube container is restricted to 2 GiB of memory and 2 CPUs. Memory exhaustion has caused workload restarts. The local environment requires resource optimization before it can be considered stable.

## 2. Application Features

The application currently provides:

- Web-based IT support dashboard.
- Create new support tickets.
- View existing tickets.
- Filter tickets by status and priority.
- Update ticket status and priority.
- Persistent PostgreSQL database integration.
- Input validation and controlled error responses.
- Application logging.
- Liveness and readiness endpoints.
- Automated API testing.

### Ticket statuses

- Open
- In Progress
- Resolved

### Ticket priorities

- Low
- Medium
- High

**Scope clarification:** The current implementation provides helpdesk ticket management. AI-generated summaries, automatic classification, and RAG-based assistance have not been implemented.

## 3. Technology Stack

| Area | Technology | Status |
|---|---|---|
| Frontend | HTML, CSS, JavaScript | Implemented |
| Backend | Python, FastAPI | Implemented |
| Database | PostgreSQL | Implemented |
| Database integration | SQLAlchemy, Psycopg | Implemented |
| Database migrations | Alembic | Implemented |
| Version control | Git, GitHub | Implemented |
| Containers | Docker | Implemented |
| Local development | Docker Compose | Implemented |
| Automated testing | Pytest, HTTPX | Implemented |
| Continuous Integration | GitHub Actions | Implemented |
| Dependency scanning | pip-audit | Implemented |
| Source-code scanning | Bandit | Implemented |
| Secret scanning | Gitleaks | Implemented |
| Container scanning | Trivy | Implemented |
| Container registry | GitHub Container Registry | Implemented |
| Container orchestration | Kubernetes / Minikube | Implemented |
| Package management | Helm | Implemented |
| Infrastructure as Code | Terraform | Implemented |
| Terraform remote state | Consul | Implemented |
| Metrics collection | Prometheus | Installed |
| Dashboards | Grafana | Installed |
| Cloud infrastructure | AWS | Future optional extension |

Ansible and Argo CD are not part of the current project scope. Kubernetes deployment is managed manually through the existing Terraform and Helm workflow.

## 4. Architecture

### Application architecture

The application consists of three main components:

1. **Frontend:** Browser-based interface for managing tickets.
2. **Backend:** FastAPI handles API requests and application logic.
3. **Database:** PostgreSQL stores ticket information persistently.

### Kubernetes architecture

```text
                   User / Browser
                         |
                         v
                  Helpdesk Service
                         |
                         v
                  FastAPI Deployment
                         |
                         v
                  PostgreSQL Service
                         |
                         v
                  PostgreSQL StatefulSet
                         |
                         v
                    Persistent PVC


                  Monitoring Stack

             Kubernetes / Node Metrics
                         |
                         v
                    Prometheus
                         |
                         v
                      Grafana
                         |
                         v
                   Dashboards
```

### Infrastructure management

```text
                GitHub Repository
                        |
                        v
                 GitHub Actions
                        |
             Tests and Security Scans
                        |
                        v
                  Docker Image
                        |
                        v
                       GHCR
                        |
                        v
                 Terraform / Helm
                        |
                        v
                Local Kubernetes
                  (Minikube)
```

Terraform uses Consul as a remote state backend. The existing Helm release is managed through Terraform.

## 5. Local Development Setup

### Prerequisites

- Git
- Docker Desktop
- Docker Compose
- Python 3.13
- VS Code or another code editor

### Step 1: Clone the repository

```bash
git clone https://github.com/GowthamThalluri/ai-helpdesk-copilot.git
cd ai-helpdesk-copilot
```

### Step 2: Configure environment variables

Create a local environment file:

```bash
cp .env.example .env
```

Open `.env` and configure the database values for your local environment.

Never commit `.env` or production credentials to GitHub.

### Step 3: Create the persistent Docker volume

```bash
docker volume create ai_helpdesk_pgdata
```

### Step 4: Build and start the application

```bash
docker compose up -d --build
```

The Compose startup sequence is:

1. PostgreSQL starts.
2. PostgreSQL passes its health check.
3. Alembic applies pending migrations.
4. FastAPI starts after successful migration completion.

### Step 5: Verify the containers

```bash
docker compose ps -a
```

Expected service states:

- PostgreSQL: Up and healthy.
- Migration: Exited with code 0.
- FastAPI: Up.

The migration container exits after completing its one-time task.

### Step 6: Open the application

Frontend:

http://127.0.0.1:8000/

Liveness endpoint:

http://127.0.0.1:8000/health

Readiness endpoint:

http://127.0.0.1:8000/ready

Ticket API:

http://127.0.0.1:8000/tickets

### Step 7: Inspect application logs

```bash
docker compose logs app
docker compose logs migrate
docker compose logs postgres
```

### Step 8: Stop the application

```bash
docker compose down
```

This removes the Compose containers and network but retains the external PostgreSQL volume.

Do not remove the persistent volume unless you intentionally want to delete the stored database data.

## 6. Database Schema and Migrations

The project uses PostgreSQL for persistent ticket storage and Alembic for database schema versioning.

### Migration history

| Revision | Description |
|---|---|
| `e91d904ff8b7` | Create the tickets table and historical index |
| `f1b9ab28aaf3` | Remove the redundant tickets ID index |

The initial migration represents the original database schema. The second revision removes the unnecessary secondary index on the primary-key column.

### Automatic migrations

The Compose configuration uses three services:

| Service | Responsibility |
|---|---|
| postgres | Runs PostgreSQL |
| migrate | Applies Alembic migrations |
| app | Runs FastAPI |

The migration service executes:

```bash
alembic upgrade head
```

FastAPI starts only after the migration service completes successfully.

### Existing database upgrade

For an existing database created before Alembic was introduced, the initial revision must be baselined after verifying the existing schema.

```bash
docker compose build app
```

Record the existing schema as the initial revision:

```bash
docker compose run --rm migrate alembic stamp e91d904ff8b7
```

Then start the application:

```bash
docker compose up -d --build
```

Do not run the baseline command against a fresh database or an unverified existing schema. Back up the database first.

### Database readiness

The application exposes:

- `GET /health`: confirms that FastAPI is responding.
- `GET /ready`: checks whether the application can communicate with PostgreSQL.

| Scenario | `/health` | `/ready` |
|---|---|---|
| PostgreSQL available | HTTP 200 | HTTP 200 |
| PostgreSQL stopped | HTTP 200 | HTTP 503 |
| PostgreSQL recovered | HTTP 200 | HTTP 200 |

This behavior was verified through a controlled database outage and recovery exercise.

## 7. Automated Testing

The project uses Pytest and HTTPX for automated API testing.

### Install development dependencies

```bash
python -m venv .venv
```

Activate the environment in Windows Git Bash:

```bash
source .venv/Scripts/activate
```

Install dependencies:

```bash
python -m pip install -r requirements-dev.txt
```

### Run tests

```bash
python -m pytest -q
```

The automated tests use an isolated in-memory SQLite database, so test execution does not modify the actual PostgreSQL database.

### Test coverage

The 17 automated tests cover:

- Liveness endpoint.
- Readiness endpoint.
- Simulated database failures.
- Ticket creation.
- Ticket listing.
- Ticket filtering.
- Single-ticket retrieval.
- Ticket updates.
- Missing-ticket responses.
- Invalid priorities.
- Invalid status filters.
- Required-field validation.
- Invalid and whitespace-only titles.
- Controlled validation and error responses.

**Previously verified result:** 17 tests passed.

## 8. Database Reliability and Recovery

### Controlled database outage

The following exercise was completed on November 12, 2026:

1. Verified `/health` and `/ready` while PostgreSQL was healthy.
2. Stopped only the PostgreSQL Compose service.
3. Confirmed that FastAPI continued running.
4. Confirmed `/health` returned HTTP 200.
5. Confirmed `/ready` returned HTTP 503.
6. Restarted PostgreSQL.
7. Waited for the database health check.
8. Confirmed `/ready` returned HTTP 200.
9. Confirmed that all five original tickets remained available.

### PostgreSQL backup and restore

The backup and restore exercise included:

- Creating a PostgreSQL custom-format backup.
- Checking its SHA-256 checksum.
- Inspecting the backup using `pg_restore --list`.
- Confirming the tickets table, data, Alembic revision and sequence were included.
- Restoring into a separate temporary PostgreSQL database.
- Verifying all five tickets.
- Verifying the Alembic revision.
- Removing only the temporary restore resources.
- Confirming that the original database remained unchanged.

**Result:** The isolated backup and restore exercise passed.

An additional PostgreSQL SQL backup was created on December 8, 2026, outside the repository.

## 9. Continuous Integration and Container Security

GitHub Actions automates testing, security verification, image building and publishing.

Workflow:

`.github/workflows/tests.yaml`

### CI jobs

| Job | Tool | Purpose |
|---|---|---|
| Test | Pytest | Runs application tests |
| Dependency Audit | pip-audit | Checks dependency vulnerabilities |
| Secret Scan | Gitleaks | Detects accidentally committed secrets |
| Source Code Scan | Bandit | Checks Python security issues |
| Build and Scan | Docker, Trivy | Builds and scans the application image |
| Image Publishing | Docker / GHCR | Publishes the verified image |

### Container security

The Docker image includes:

- Python slim base image.
- Non-root application user.
- Dependency installation during image build.
- Removal of pip from the final runtime image.
- Minimal application files copied into the container.
- Debian package updates to address findings from the Trivy scan.

A local Trivy scan of the rebuilt CI image passed with zero fixable HIGH and CRITICAL OS/Python findings.

This does not mean that every possible vulnerability is absent. Refer to the security documentation for the recorded findings and decisions.

### CI and image publishing

The workflow runs the tests and security jobs before building and scanning the image.

After successful scanning, pushes to the `main` branch publish the image to GitHub Container Registry.

Image repository:

```text
ghcr.io/gowthamthalluri/ai-helpdesk-copilot
```

The workflow publishes:

- Commit-specific image tags.
- A `latest` tag.

The image is published only after the configured CI and security checks complete successfully.

### Deployment approach

CI and image publishing are automated.

Deployment to the local Minikube cluster is intentionally manual and managed through the existing Terraform and Helm workflow. The workflow does not automatically deploy to the local cluster.

Documentation:

- [CI/CD Pipeline](docs/ci-cd.md)
- [Container Security Scan](docs/security-scan.md)

## 10. Kubernetes Deployment

The application is deployed to a local Kubernetes cluster using Minikube.

### Environment

| Component | Configuration |
|---|---|
| Cluster | Minikube |
| Context | `helpdesk-local` |
| Kubernetes | v1.37.0 |
| Local namespace | `helpdesk` |
| Application deployment | Managed through Helm |
| Database | PostgreSQL StatefulSet |
| Storage | PersistentVolumeClaim |
| Package management | Helm |

### Kubernetes features implemented

- Application Deployment.
- PostgreSQL StatefulSet.
- Kubernetes Services.
- ConfigMaps.
- Secrets.
- PersistentVolumeClaims.
- Liveness probes.
- Readiness probes.
- Startup checks.
- Horizontal Pod Autoscaler configuration.

### Verify the cluster

```bash
kubectl --context=helpdesk-local get nodes
```

Check application Pods:

```bash
kubectl --context=helpdesk-local get pods -n helpdesk
```

Check services:

```bash
kubectl --context=helpdesk-local get services -n helpdesk
```

Check persistent storage:

```bash
kubectl --context=helpdesk-local get pvc -n helpdesk
```

## 11. Helm

The application is deployed using an existing Helm chart.

| Setting | Value |
|---|---|
| Chart | `ai-helpdesk` |
| Release | `helpdesk-helm` |
| Namespace | `helpdesk` |
| Chart version | `0.1.0` |

### Check release status

```bash
helm status helpdesk-helm -n helpdesk
```

### Check release history

```bash
helm history helpdesk-helm -n helpdesk
```

### Run Helm tests

```bash
helm test helpdesk-helm -n helpdesk
```

The Helm test verifies connectivity to the application service.

The test was previously executed successfully.

## 12. Terraform and Consul

Terraform manages the local infrastructure resources used by the project, including the Kubernetes namespace and existing Helm release.

Consul is configured as the remote Terraform state backend.

### Environment

| Component | Purpose |
|---|---|
| Terraform | Infrastructure as Code |
| Consul | Remote state storage and locking |
| Minikube | Local Kubernetes cluster |
| Helm provider | Manages the application release |

The Terraform working directory is:

```text
terraform-consul-lab/
```

### Consul connection

Start a port-forward in a separate terminal:

```bash
kubectl --context=helpdesk-local port-forward \
  -n consul-lab service/consul 8500:8500
```

Keep the port-forward terminal open while running Terraform commands.

The Consul backend is configured to use the local Consul endpoint.

Terraform state is maintained remotely rather than committed to the Git repository.

### Important state-management rule

Terraform state may contain sensitive information.

Never commit Terraform state files, state backups, credentials or `.tfvars` files containing secrets to GitHub.

## 13. Monitoring and Observability

Prometheus and Grafana are installed in the `monitoring` namespace.

### Prometheus

Prometheus collects infrastructure and Kubernetes metrics through:

- Kubernetes API server.
- Kubernetes node metrics.
- cAdvisor.
- kube-state-metrics.
- Node Exporter.
- CoreDNS.
- Prometheus self-monitoring.

The configuration includes:

- Seven-day metric retention.
- Persistent storage (2 GiB).
- Single server replica.
- Resource requests and limits.
- kube-state-metrics.
- Node Exporter.
- Disabled Alertmanager and Pushgateway.

Configuration:

```text
monitoring/prometheus-values.yaml
```

Prometheus can be accessed locally using:

```bash
kubectl --context=helpdesk-local port-forward \
  -n monitoring service/prometheus-server 9090:80
```

Open:

http://localhost:9090

### Grafana

Grafana provides dashboards and visualization for Prometheus metrics.

Configuration:

```text
monitoring/grafana-values.yaml
```

The deployment includes:

- Single replica.
- Persistent storage (1 GiB).
- Admin credentials supplied through an existing Kubernetes Secret.
- Prometheus configured as the default datasource.
- Startup and readiness probes.
- CPU and memory resource requests and limits.

The datasource URL is:

```text
http://prometheus-server.monitoring.svc.cluster.local
```

Access Grafana using:

```bash
kubectl --context=helpdesk-local port-forward \
  -n monitoring service/grafana 3000:80
```

Open:

http://localhost:3000

The datasource connection was verified successfully.

### Initial Prometheus verification

The Prometheus `up` query returned eight time series, all with a value of `1` during the initial validation.

Example query:

```promql
up
```

This verified the discovered infrastructure scrape targets at that time.

### Example node CPU query

```promql
100 * (1 - avg by (instance) (
  rate(node_cpu_seconds_total{mode="idle"}[5m])
))
```

### Remaining monitoring work

- Build a consolidated Grafana dashboard.
- Add application-specific metrics for FastAPI.
- Complete final monitoring verification.

**Important:** The existing monitoring configuration is committed to GitHub. The local monitoring environment has experienced memory-related restarts, so its reliability must be revalidated after resource optimization.

## 14. Resource Limitations and Local Reliability

The development laptop has 8 GB of physical RAM.

The current Minikube Docker container has been configured with:

- 2 GiB memory limit.
- 2 GiB memory-and-swap limit.
- 2 CPUs.

During the combined Helpdesk, PostgreSQL, Consul, Prometheus and Grafana workload, Minikube reached its container memory limit and experienced OOM kills.

This caused intermittent Pod restarts and Kubernetes health-probe failures.

The cluster must be stabilized before treating the local monitoring environment as production-like.

Persistent storage is configured for:

- PostgreSQL.
- Consul.
- Grafana.
- Prometheus.

Restarting a Pod does not automatically delete its PVC. Nevertheless, persistent data should be backed up before making infrastructure changes.

## 15. Project Documentation

| Document | Description |
|---|---|
| [Project Requirements](docs/requirements.md) | Initial requirements and application scope |
| [Project Progress](docs/progress.md) | Implementation progress and milestones |
| [CI/CD Pipeline](docs/ci-cd.md) | GitHub Actions implementation |
| [Security Scan](docs/security-scan.md) | Trivy findings and security decisions |

## 16. Project Roadmap

### Phase 1 — Application, Database and Docker

- [x] Define application requirements.
- [x] Implement FastAPI application.
- [x] Implement frontend.
- [x] Integrate PostgreSQL.
- [x] Implement SQLAlchemy integration.
- [x] Implement Alembic migrations.
- [x] Implement Docker and Docker Compose.
- [x] Implement automated application tests.
- [x] Verify database backup and restore.
- [x] Verify database outage and recovery.

### Phase 2 — CI/CD and Security

- [x] Implement GitHub Actions.
- [x] Implement dependency scanning.
- [x] Implement Gitleaks.
- [x] Implement Bandit.
- [x] Implement Trivy image scanning.
- [x] Harden the Docker image.
- [x] Publish images to GHCR.
- [x] Verify automated image publishing.

### Phase 3 — Kubernetes and Infrastructure as Code

- [x] Deploy application to Minikube.
- [x] Deploy PostgreSQL using StatefulSet.
- [x] Configure Kubernetes Services.
- [x] Configure ConfigMaps and Secrets.
- [x] Configure persistent volumes.
- [x] Configure health probes.
- [x] Configure HPA.
- [x] Create Helm chart.
- [x] Deploy and test Helm release.
- [x] Configure Terraform.
- [x] Configure Consul remote backend.
- [x] Manage Helm release using Terraform.

### Phase 4 — Monitoring and Observability

- [x] Install Prometheus.
- [x] Configure Kubernetes metric collection.
- [x] Install Grafana.
- [x] Configure Prometheus datasource.
- [x] Verify Prometheus scrape targets.
- [ ] Build Grafana dashboard.
- [ ] Implement FastAPI application metrics.
- [ ] Complete reliability verification.

### Phase 5 — Final Project Completion

- [ ] Finalize troubleshooting documentation.
- [ ] Verify GitHub Actions and GHCR publishing.
- [ ] Verify PostgreSQL and Terraform backups.
- [ ] Complete README and architecture documentation.
- [ ] Capture final project screenshots.
- [ ] Prepare project demonstration and interview explanations.

### Future optional extension

A real AWS deployment can be considered separately. It is not part of the current local project completion scope.

## 17. Repository

GitHub:

https://github.com/GowthamThalluri/ai-helpdesk-copilot

Container Registry:

https://github.com/GowthamThalluri/ai-helpdesk-copilot/pkgs/container/ai-helpdesk-copilot

---

**Project objective:** Demonstrate practical DevOps engineering skills through application containerization, CI automation, security scanning, Kubernetes orchestration, Helm-based deployment, Terraform infrastructure management, persistent storage, monitoring and production-style troubleshooting.