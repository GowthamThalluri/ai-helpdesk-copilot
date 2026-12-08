# AI Helpdesk Copilot — Project Progress

**Last updated:** 8 December 2026

## 1. Overall Project Status

The AI Helpdesk Copilot V1 DevOps implementation is substantially complete. The project covers application development, PostgreSQL, Docker, automated testing, GitHub Actions, container security, GHCR image publishing, Kubernetes, Helm, Terraform, Consul, Prometheus, and Grafana.

The primary implementation environment is Windows Git Bash, Docker Desktop, WSL2, and the existing Minikube cluster. A real AWS deployment is deferred as an optional future extension.

### Completed major milestones

- FastAPI application, browser-based frontend, and PostgreSQL integration.
- SQLAlchemy database integration and Alembic migrations.
- Dockerfile, non-root runtime, and Docker Compose.
- 17 automated application tests.
- Database readiness, controlled outage, and recovery verification.
- PostgreSQL backup archive inspection and isolated restore verification.
- GitHub Actions tests and security pipeline.
- Dependency, secret, source-code, and container security scanning.
- Docker image publishing to GitHub Container Registry (GHCR).
- Kubernetes deployment using Minikube.
- PostgreSQL StatefulSet and persistent storage.
- Kubernetes Services, ConfigMaps, Secrets, health probes, and HPA configuration.
- Helm chart deployment and successful Helm connection test.
- Terraform management of the local Kubernetes namespace and Helpdesk Helm release.
- Consul remote Terraform state backend.
- Prometheus installation and Kubernetes infrastructure metric collection.
- Grafana installation and Prometheus datasource configuration.
- Four-panel Grafana Kubernetes monitoring dashboard.
- Dashboard JSON committed to GitHub.
- Updated README and architecture diagrams in PNG and SVG formats.

### Application verification — 8 December 2026

The deployed application was tested through Kubernetes port-forwarding:

| Endpoint | Result | Meaning |
|---|---|---|
| `/health` | HTTP 200 | FastAPI process responded |
| `/ready` | HTTP 200 | PostgreSQL connection succeeded |
| `/tickets` | HTTP 200 | Ticket API returned 9 records |

The Helpdesk Helm release was reported as `deployed`, revision 8. Its Helm connection test completed successfully.

### GitHub milestones

| Commit | Work |
|---|---|
| `ead2086` | Add Prometheus and Grafana monitoring configuration |
| `b9b1b54` | Update README with completed DevOps implementation |
| `8353d7a` | Add consolidated Grafana Kubernetes dashboard |
| `6efe1cb` | Add DevOps architecture diagrams |

The local repository was reported clean and synchronized with `origin/main` after commit `6efe1cb`. GitHub Actions success was explicitly confirmed by the user for commit `8353d7a`. The workflow result for `6efe1cb` was not separately recorded in this progress file.

### Current infrastructure condition

The Minikube node was reported `Ready`. The Helpdesk application, PostgreSQL, Consul, Prometheus, Grafana, Metrics Server, kube-state-metrics, and Node Exporter were all reported `Running` and Ready at the latest cluster inventory shared in this project session. All four PVCs were reported `Bound` at that check.

However, the cluster has experienced significant resource pressure and repeated workload restarts:

- Minikube Docker memory limit: 2 GiB.
- Minikube Docker CPU limit: 2 CPUs.
- The Minikube cgroup reached its memory limit and recorded OOM events and process kills.
- PostgreSQL, the Helpdesk application, Grafana, Metrics Server, and kube-state-metrics accumulated restarts.
- Metrics Server and kube-state-metrics intermittently failed health probes.
- The Kubernetes Metrics API was intermittently unavailable.

At one check, Docker reported Minikube using 1.587 GiB of its 2 GiB limit after some Windows applications were closed. This was an improvement, not proof of long-term stability.

The application smoke test passed, but sustained cluster reliability has not yet been demonstrated. The local cluster needs to be stopped safely after final checks to recover laptop memory.

### Project scope decisions

The following are not part of the current V1 scope:

- Ansible.
- Argo CD, Flux, or another GitOps controller.
- Loki or an additional centralized logging stack.
- FastAPI-specific Prometheus instrumentation.
- Real AWS deployment.
- Additional AI functions such as ticket summarization, automatic classification, or RAG-based assistance.

These can be evaluated as separate future enhancements. They are not blockers to completing the current local DevOps portfolio version.

---

## 2. Application Development — Completed

### Frontend

- Created the dashboard using HTML and CSS.
- Implemented JavaScript for ticket creation, listing, filtering, and updates.
- Configured FastAPI to serve the frontend files and static assets.
- Verified dashboard access through FastAPI.
- Tested ticket creation through the UI.
- Tested status filtering and priority filtering.
- Tested combined filtering.
- Tested ticket status and priority updates through the UI.
- Verified that UI changes persist in PostgreSQL.

### Backend

- Implemented the FastAPI application.
- Implemented ticket creation, listing, filtering, single-ticket retrieval, and updates.
- Added handling for nonexistent tickets and invalid requests.
- Added validation for missing and invalid input values.
- Configured the application to serve frontend static assets.
- Added `/health` to report whether the FastAPI process is responding.
- Added `/ready` to check whether PostgreSQL is reachable.

### Application logging and hardening

- Added Python logging using the standard logging library.
- Added informational logs for ticket creation and updates.
- Added warning logs for requested tickets that do not exist.
- Added whitespace trimming and input validation.
- Documented appropriate HTTP error responses in the FastAPI OpenAPI specification.
- Logged readiness-check database failures without returning internal database details to clients.

**Scope clarification:** The current application provides helpdesk ticket management. AI-powered ticket summarization, classification, and RAG assistance have not been implemented.

---

## 3. PostgreSQL and Database Integration — Completed

### Database implementation

- Integrated PostgreSQL with FastAPI.
- Installed and configured SQLAlchemy.
- Installed and configured Psycopg.
- Created the SQLAlchemy ticket model.
- Configured PostgreSQL connections and database sessions.
- Configured environment variables for database connectivity.
- Configured the application to use the PostgreSQL service hostname in Docker.
- Implemented persistent ticket storage.
- Verified ticket creation, retrieval, filtering, and updates.
- Verified database records directly through PostgreSQL.
- Verified ticket persistence after application and container restarts.

### Existing database and schema history

The original database used:

- Database: `helpdesk_db`
- Table: `tickets`
- Original records before the later test entries: 5

The original schema was inspected before introducing Alembic. It contained seven ticket columns, an integer primary key, a PostgreSQL sequence for automatic ID generation, a timestamp-with-time-zone column for `created_at`, a primary-key index, and an additional secondary index named `ix_tickets_id`.

### Backup and restore verification completed earlier

- Created a PostgreSQL custom-format backup before the schema migration.
- Validated the backup using `pg_restore --list`.
- Compared original and copied backup SHA-256 checksums.
- Restored into a separate temporary PostgreSQL database and verified five tickets.
- Verified the restored Alembic revision was `f1b9ab28aaf3`.
- Removed only the temporary restore resources.
- Confirmed the original database remained intact.

### Additional backup created on 8 December 2026

A SQL-format backup was created outside the repository:

`%USERPROFILE%/ai-helpdesk-copilot-backups/postgres-backup.sql`

The file was reported as approximately 7.0 KB. Its non-zero size was checked. A restore test of this specific SQL-format backup has not been recorded; the earlier custom-format backup/restore exercise is separately documented above.

**Status:** PostgreSQL integration, persistence, migration, outage/recovery, and earlier isolated backup/restore verification completed. The latest SQL backup should remain outside Git.

---

## 4. Automated Testing — Completed

- Created `requirements-dev.txt`.
- Added automated API tests in `tests/test_tickets.py`.
- Configured an isolated in-memory SQLite database for testing.
- Ensured test execution does not modify the actual PostgreSQL database.
- Tested liveness and readiness endpoints.
- Tested readiness returning HTTP 503 for a simulated database failure.
- Tested ticket creation, listing, filtering, single-ticket retrieval, and updates.
- Tested missing-ticket and invalid-request responses.
- Tested invalid priorities, invalid status filters, missing required fields, and whitespace-only inputs.
- Resolved the Starlette test-client deprecation warning by updating test dependencies.
- Verified dependencies using `python -m pip check`.

**Previously verified local result:**

```text
17 passed
```

The tests were executed using:

```bash
python -m pytest -q
```

**Status:** 17 automated tests passed in the recorded local verification.

---

## 5. Docker and Docker Compose — Completed

### Application containerization

- Created `.dockerignore` to exclude local secrets, virtual environments, test artifacts, Git metadata, and unnecessary files.
- Created a Dockerfile using `python:3.13-slim`.
- Configured the application to run as a non-root user.
- Installed application dependencies during image construction.
- Removed pip from the final runtime image after dependency installation.
- Verified that pip was absent while required application dependencies remained available.
- Built versioned application images, including `ai-helpdesk-copilot:1.0`, `:1.1`, and the locally verified security-fix image `:1.2`.
- Added retry and timeout settings to Docker dependency installation.
- Explicitly configured the official PyPI package index for image builds.
- Updated Debian packages after Trivy identified fixable HIGH findings.

### Docker networking and persistence

- Configured application-to-PostgreSQL communication through Docker networking.
- Used the PostgreSQL service hostname for application database connectivity.
- Configured database environment variables.
- Reused the named volume `ai_helpdesk_pgdata`.
- Verified ticket records survived container recovery and restart.

### Docker Compose

- Created `compose.yaml` for FastAPI and PostgreSQL.
- Added a one-off `migrate` service for Alembic.
- Configured environment variables, published ports, persistent database storage, PostgreSQL health checks, service dependencies, and restart policies.
- Reused the existing external PostgreSQL volume to preserve database records.
- Verified `docker compose config --quiet` succeeds.
- Verified PostgreSQL becomes healthy.
- Confirmed the application is available at `127.0.0.1:8000`.
- Verified `/health`, `/ready`, and `GET /tickets` through the Compose application.

The Compose migration service runs `alembic upgrade head` and exits after completing its one-time task. Exit status `0` indicates success.

**Status:** Dockerfile, non-root runtime, image build, networking, persistent storage, and Docker Compose implementation completed.

---

## 6. Database Schema Migrations Using Alembic — Implemented and Verified

### Migration history

| Revision | Description |
|---|---|
| `e91d904ff8b7` | Create the tickets table and historical secondary index |
| `f1b9ab28aaf3` | Remove the redundant tickets ID index |

The original SQLAlchemy model explicitly requested an additional index on the primary-key column through `index=True`. PostgreSQL already creates an index for a primary key, so the unnecessary secondary index was removed from the current model. The migration history preserves the original schema as Revision 1 and removes the redundant index through Revision 2.

### Fresh-database verification — 12 November 2026

- Confirmed that a separate temporary PostgreSQL database initially contained no tables.
- Executed `alembic upgrade head` using the application Docker image.
- Verified revisions `e91d904ff8b7` and `f1b9ab28aaf3` ran successfully in order.
- Confirmed `alembic current` reported `f1b9ab28aaf3 (head)`.
- Inspected the resulting `tickets` table and primary-key index.
- Started a separate FastAPI container against the migrated database.
- Verified `/health` returned HTTP 200.
- Verified `/tickets` returned HTTP 200 with an empty list, as expected for a fresh database.
- Removed only the temporary test resources.
- Rechecked the original Compose application and confirmed all five original tickets remained present.

### Existing database baseline

The original PostgreSQL database already contained the tickets table and five records. The initial migration was baselined after inspection and backup using:

```bash
alembic stamp e91d904ff8b7
```

This recorded Revision 1 without executing its table-creation operation. The next migration was applied using:

```bash
alembic upgrade head
```

Only Revision 2 executed against the existing database.

Final original database verification recorded five tickets and Alembic revision `f1b9ab28aaf3`. The primary key remained in place and the redundant secondary index was removed.

### Docker Compose migration integration

The Dockerfile includes `migrations/` and `alembic.ini`. The Compose configuration contains a dedicated migration service. FastAPI starts only after the migration service completes successfully.

**Status:** Alembic implementation, existing-database baseline, fresh-database migration, and original database preservation verified.

---

## 7. Database Readiness, Outage, Recovery, and Backup/Restore — Verified

This reliability milestone was completed on 12 November 2026.

### Readiness endpoint

- Added `GET /ready` to execute a lightweight database query.
- Returns HTTP 200 with `{"status":"ready","database":"connected"}` when PostgreSQL is reachable.
- Returns HTTP 503 with a controlled database-unavailable response when a SQLAlchemy database error occurs.
- Added automated tests for successful readiness and simulated database failure.

### Controlled PostgreSQL outage and recovery

- Confirmed `/health` and `/ready` returned HTTP 200 while PostgreSQL was healthy.
- Stopped only the PostgreSQL Compose service using `docker compose stop postgres`.
- Confirmed FastAPI remained running and `/health` returned HTTP 200.
- Confirmed `/ready` returned HTTP 503 while PostgreSQL was stopped.
- Restarted PostgreSQL using `docker compose start postgres`.
- Waited for the PostgreSQL health check to report `healthy`.
- Confirmed `/ready` returned HTTP 200 after recovery.
- Confirmed all five original tickets remained available.

### PostgreSQL backup and restore

- Created a PostgreSQL custom-format backup.
- Inspected it using `pg_restore --list`.
- Restored it into a separate temporary PostgreSQL database.
- Verified the tickets table, data, `alembic_version`, sequence, and five original ticket records.
- Removed only the temporary restore resources.
- Rechecked the original database and confirmed it remained intact.

**Status:** Readiness behavior, controlled outage/recovery, backup archive inspection, and isolated restore verification completed.

---

## 8. Continuous Integration, Image Publishing, and Deployment — Implemented

GitHub Actions automates application testing, security checks, Docker image building, image scanning, and publishing.

Workflow:

`.github/workflows/tests.yaml`

### CI and security jobs

| Job | Tool | Purpose |
|---|---|---|
| Test | Pytest | Runs automated application tests |
| Dependency Audit | pip-audit | Checks vulnerable dependencies |
| Secret Scan | Gitleaks | Scans repository history for secrets |
| Source Code Scan | Bandit | Checks Python source code |
| Build and Scan | Docker, Trivy | Builds and scans the application image |
| Image Publishing | Docker / GHCR | Publishes the verified image |

### GHCR image publishing

Image repository:

`ghcr.io/gowthamthalluri/ai-helpdesk-copilot`

The workflow publishes commit-specific tags and `latest` for pushes to `main` after the configured build and security steps. Both tags were pulled locally and verified to refer to the same image digest during the publishing milestone.

The deployed Helpdesk Helm release was switched to the GHCR image and a commit-specific tag.

### Deployment approach

CI and image publishing are automated. Deployment to the local Minikube cluster is intentionally performed manually through the existing Terraform and Helm workflow. GitHub Actions does not automatically deploy to Minikube.

### Verification record

- GHCR publishing was verified during its implementation milestone.
- A successful GitHub Actions result was explicitly confirmed for commit `8353d7a`.
- Commit `6efe1cb` added the architecture diagrams. Its individual workflow result was not separately recorded here.
- The Helpdesk Helm connection test completed successfully.

Documentation: `docs/ci-cd.md`.

**Status:** CI and GHCR publishing implemented. Local Kubernetes deployment remains a deliberate manual operation.

---

## 9. Security and Container Hardening — Implemented

### Dependency security

- Added pip-audit to the CI pipeline.
- Configured automated dependency auditing.

### Source-code security

- Added Bandit.
- Configured automated Python source-code security checks.

### Secret security

- Added Gitleaks.
- Configured repository-history secret scanning.
- Added `.env` to `.gitignore`.
- Added `.env.example` with safe placeholder values.

### Container security

- Added Trivy image vulnerability scanning.
- Configured vulnerability report generation and artifact retention.
- Configured a CI gate for fixable HIGH and CRITICAL findings.
- Updated Debian packages after Trivy identified two fixable HIGH findings in `zlib1g`.
- Verified the fixed package version in the rebuilt image.
- Removed pip from the final runtime image.
- Configured a non-root application user.

A successful Trivy gate does not mean that every possible vulnerability is absent. Review `docs/security-scan.md` for recorded findings and decisions.

**Status:** Security checks and container hardening implemented. Findings and decisions are documented.

---

## 10. Kubernetes and Minikube — Implemented, Reliability Recheck Required

### Environment

| Component | Configuration |
|---|---|
| Minikube profile/context | `helpdesk-local` |
| Kubernetes version | v1.37.0 |
| Minikube version | v1.39.0 |
| Driver | Docker |
| Application namespace | `helpdesk` |
| Monitoring namespace | `monitoring` |
| Consul namespace | `consul-lab` |

### Implemented Kubernetes resources and features

- FastAPI Deployment.
- PostgreSQL StatefulSet.
- Kubernetes Services.
- ConfigMaps and Secrets.
- PersistentVolumeClaims.
- Liveness, readiness, and startup checks where configured.
- Resource requests and limits.
- Horizontal Pod Autoscaler configuration.

### Latest recorded storage claims

| Namespace | PVC | Last recorded state | Capacity |
|---|---|---|---:|
| `consul-lab` | `data-consul-0` | Bound | 1 GiB |
| `helpdesk` | `postgres-data` | Bound | 1 GiB |
| `monitoring` | `grafana` | Bound | 1 GiB |
| `monitoring` | `prometheus-server` | Bound | 2 GiB |

These claims were reported Bound during the final cluster inventory shared on 8 December 2026. Check them again before any destructive operation.

### Latest application smoke test

The Kubernetes Service was port-forwarded to local port 8080. On 8 December 2026:

- `GET /health` returned HTTP 200 with `{"status":"healthy"}`.
- `GET /ready` returned HTTP 200 with PostgreSQL connected.
- `GET /tickets` returned HTTP 200 and 9 records.

### Resource-pressure limitation

The Minikube Docker container was configured with a 2 GiB memory limit, 2 GiB memory-and-swap limit, and 2 CPUs. Cgroup counters recorded OOM events and killed processes. Several workloads accumulated restarts, including PostgreSQL, the Helpdesk application, Grafana, Metrics Server, kube-state-metrics, and Kubernetes system components.

This means that a `Running` or `Ready` result at one instant does not establish sustained stability. Avoid repeated installations or upgrades. Preserve PVCs and backups. The immediate final operation is to stop Minikube safely after required checks.

**Status:** Kubernetes deployment and application smoke tests completed. Sustained cluster reliability remains a limitation due to local resource constraints.

---

## 11. Helm — Implemented

### Helpdesk application

| Setting | Value |
|---|---|
| Chart | `ai-helpdesk` |
| Chart version | `0.1.0` |
| Release | `helpdesk-helm` |
| Namespace | `helpdesk` |
| Last recorded revision | `8` |
| Last recorded status | `deployed` |

The Helm connection test completed successfully.

Useful checks:

```bash
helm status helpdesk-helm -n helpdesk
helm history helpdesk-helm -n helpdesk
helm test helpdesk-helm -n helpdesk
```

### Grafana

| Setting | Value |
|---|---|
| Chart | `grafana` |
| Chart version | `14.7.1` |
| Application version | `13.3.2` |
| Release | `grafana` |
| Namespace | `monitoring` |
| Last recorded revision | `2` |
| Last recorded status | `deployed` |

**Status:** Helpdesk and Grafana Helm releases were reported deployed. Do not uninstall releases or delete their PVCs as part of final cleanup unless intentionally removing the environment.

---

## 12. Terraform and Consul — Implemented

Terraform manages local Kubernetes resources, including the Helpdesk namespace and existing Helm release.

Working directory:

`terraform-consul-lab/`

Consul runs in namespace `consul-lab` and stores remote Terraform state. Terraform commands that need the backend require the Consul port-forward in a separate terminal:

```bash
kubectl --context=helpdesk-local port-forward \
  -n consul-lab service/consul 8500:8500
```

The configured local backend endpoint is `127.0.0.1:8500`.

### State backup

On 8 December 2026, the Terraform state was exported outside the repository:

`%USERPROFILE%/ai-helpdesk-copilot-backups/terraform-state-backup.json`

The file was reported as approximately 6.5 KB. It may contain sensitive values and must not be committed to Git.

### Historical AWS configuration

Historical AWS Terraform configuration was committed in the repository under commit `4934361` and documented a VPC, six subnets, Internet Gateway, route tables, and security groups. The original AWS account was subsequently closed. Do not run that historical configuration or state against another account or environment without a fresh review and configuration.

**Status:** Local Terraform/Consul implementation completed and used to manage the Helpdesk Helm release. AWS deployment is deferred.

---

## 13. Monitoring and Observability — Installed; Dashboard Committed

Prometheus and Grafana are installed in namespace `monitoring`.

### Prometheus

Prometheus collects infrastructure and Kubernetes metrics through configured scrape targets, including Kubernetes API server, node, cAdvisor, kube-state-metrics, Node Exporter, CoreDNS, and Prometheus self-monitoring.

Configuration:

`monitoring/prometheus-values.yaml`

Key settings include:

- Seven-day metric retention.
- 2 GiB persistent storage.
- One Prometheus server replica.
- Resource requests and limits.
- kube-state-metrics enabled.
- Node Exporter enabled.
- Alertmanager disabled.
- Pushgateway disabled.

Useful port-forward command:

```bash
kubectl --context=helpdesk-local port-forward \
  -n monitoring service/prometheus-server 9090:80
```

Open `http://localhost:9090`.

### Grafana

Configuration:

`monitoring/grafana-values.yaml`

Key settings include:

- One Grafana replica.
- 1 GiB persistent storage.
- Admin credentials supplied through the existing `grafana-admin` Kubernetes Secret.
- Prometheus configured as the default datasource.
- Startup and readiness probes.
- CPU and memory requests and limits.

Prometheus datasource URL:

`http://prometheus-server.monitoring.svc.cluster.local`

Useful port-forward command:

```bash
kubectl --context=helpdesk-local port-forward \
  -n monitoring service/grafana 3000:80
```

Open `http://localhost:3000`.

### Consolidated Grafana dashboard

Dashboard title: `AI Helpdesk Copilot - Kubernetes Monitoring`

Dashboard UID: `ai-helpdesk-k8s-monitoring`

Committed JSON:

`monitoring/dashboards/ai-helpdesk-kubernetes-monitoring.json`

The dashboard contains four panels:

1. Node CPU Utilization — time series.
2. Node Memory Utilization — time series.
3. Container CPU Usage — time series.
4. Prometheus Target Availability — stat.

The Prometheus datasource connection was tested successfully. The Prometheus `up` query previously returned eight infrastructure time series with a value of `1` during initial target verification. The dashboard JSON was exported, validated, imported with a new UID, and committed to GitHub.

### Monitoring limitations

Metrics Server and kube-state-metrics have experienced repeated restarts and health-probe failures under local resource pressure. The Kubernetes Metrics API was intermittently unavailable. At some checks, the monitoring Pods returned to Ready, but restart counts remained high.

FastAPI-specific Prometheus instrumentation has not been implemented. Application-level metrics and alerting are deferred from this V1 scope.

**Status:** Prometheus, Grafana, datasource, infrastructure queries, and consolidated dashboard implemented. Sustained monitoring reliability requires a later recheck on a resource-stable cluster.

---

## 14. Architecture and Repository Documentation

| File | Purpose |
|---|---|
| `README.md` | Project overview, setup instructions, architecture, and status |
| `docs/requirements.md` | Original application requirements |
| `docs/progress.md` | Implementation progress, verification, and remaining work |
| `docs/ci-cd.md` | GitHub Actions workflow and CI/CD implementation |
| `docs/security-scan.md` | Trivy findings and security decisions |
| `docs/architecture/AI_Helpdesk_Copilot_DevOps_Architecture.png` | Architecture diagram for viewing and presentations |
| `docs/architecture/AI_Helpdesk_Copilot_DevOps_Architecture.svg` | Scalable vector architecture diagram |
| `monitoring/prometheus-values.yaml` | Prometheus Helm configuration |
| `monitoring/grafana-values.yaml` | Grafana Helm configuration |
| `monitoring/dashboards/ai-helpdesk-kubernetes-monitoring.json` | Four-panel Grafana dashboard |

The architecture diagram and Grafana dashboard JSON were committed to GitHub.

---

## 15. Final Project Completion Checklist

### Completed

- [x] Implement FastAPI application and frontend.
- [x] Integrate PostgreSQL and SQLAlchemy.
- [x] Implement Alembic migrations.
- [x] Implement Dockerfile, non-root runtime, and Docker Compose.
- [x] Implement 17 automated application tests.
- [x] Verify controlled PostgreSQL outage and recovery.
- [x] Verify PostgreSQL custom-format backup and isolated restore.
- [x] Implement GitHub Actions testing and security scanning.
- [x] Publish commit-specific and latest images to GHCR.
- [x] Deploy the application to Minikube.
- [x] Deploy PostgreSQL with persistent storage.
- [x] Configure Kubernetes Services, ConfigMaps, Secrets, probes, and HPA.
- [x] Deploy the Helpdesk Helm chart and pass its connection test.
- [x] Configure Terraform with Consul remote state.
- [x] Manage the Helpdesk Helm release through Terraform.
- [x] Install Prometheus and Grafana.
- [x] Configure Prometheus as Grafana's datasource.
- [x] Create and commit the four-panel Grafana dashboard.
- [x] Update the main README.
- [x] Commit architecture diagrams in PNG and SVG formats.
- [x] Create a PostgreSQL SQL backup outside the repository.
- [x] Create a Terraform state backup outside the repository.
- [x] Verify `/health`, `/ready`, and `/tickets` through Kubernetes.

### Remaining finalization tasks

- [ ] Verify the contents and non-zero size of both latest backup files.
- [ ] Confirm the current Git working tree is clean and synchronized with `origin/main`.
- [ ] Review `docs/ci-cd.md` and `docs/security-scan.md` for outdated statements.
- [ ] Commit this progress-document update.
- [ ] Stop Minikube safely after the final required cluster checks.
- [ ] Inspect Docker disk usage and remove only clearly unnecessary resources.

---

## 16. Working Rules

- Use VS Code for editing and Windows Git Bash for Git and project commands.
- Keep `.env`, credentials, database backups, and Terraform state backups out of Git.
- Do not delete persistent database volumes unless explicitly intended.
- Back up databases before schema or infrastructure changes.
- Do not run historical AWS Terraform configuration against another account or environment.
- Do not add Ansible, Argo CD, Loki, or other new technologies to the current V1 scope.
- Do not mark a reliability task complete without verifying the relevant service.
- Stop Minikube safely when the final project checks and demonstration are complete.
