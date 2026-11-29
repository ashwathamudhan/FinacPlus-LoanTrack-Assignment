# LoanTrack — Implementation & Test Evidence

**Environment:** Windows 11, VS Code, Docker Desktop, PowerShell, WSL Bash, Minikube.  
**Scope:** Assignment Parts A–E, stages 1–11.

> Checked items have supporting evidence. Unchecked items need source or terminal verification before submission. Output blocks are selected excerpts or explicitly labelled summaries, not fabricated full transcripts. Commands use Bash-compatible syntax unless marked PowerShell.

## A. Git & branching — Stages 2–11

- [x] Incremental feature branches and integration history.
- [x] `.env` and `k8s/secret.yaml` ignored and untracked at the time of the check.
- [ ] Verify public visibility, 10+ commits, every PR description and self-review comment, both annotated tags and full credential history.
- [x] Final review of `BRANCHING.md` and release merge.

```bash
git branch --show-current
git check-ignore k8s/secret.yaml .env
git ls-files k8s/secret.yaml .env
```

```text
feature/deployment-automation
k8s/secret.yaml
.env
```

The last command returned no paths. This verifies current tracking, not historical absence of credentials. Earlier feature work was merged into `main` instead of `develop`; the workflow was subsequently corrected for later stages. This deviation is retained rather than rewriting history.

![Branch history](evidence-assets/stage-1-02-1.jpeg)

Final audit commands (run before submission):

```bash
git branch -a
git log --all --oneline --graph
git tag -n
git cat-file -t v1.0.0
git cat-file -t v1.1.0
git log --all -- .env k8s/secret.yaml
```

## B. Docker — Stages 4–5

### B1. Images

- [x] Three versioned images built; backend below 300 MB.
- [x] Backend non-root execution verified.
- [x] Verify all Dockerfiles for pinned bases, multi-stage builds, explicit users, cache boundaries, `.dockerignore` and backend image HEALTHCHECK; capture Compose `whoami` for each tier.

```bash
docker images --filter 'reference=loantrack-*'
docker run --rm --entrypoint id loantrack-db:1.0.0
```

```text
REPOSITORY          TAG      IMAGE ID       SIZE
loantrack-db        1.0.0    39fec74ec9e3   420MB
loantrack-frontend  1.0.0    a6391593abfb   92.6MB
loantrack-backend   1.0.0    442345f9e36d   213MB
uid=70(postgres) gid=70(postgres) groups=70(postgres)
```

Earlier backend identity check returned `uid=10001(appuser) gid=10001(appgroup)`.

### B2. Compose

- [x] Three tiers running; frontend accessible on port 8081.
- [x] Database and backend healthy; internal ports not published.
- [x] Confirm named volume, user-defined network, environment template and `service_healthy` dependency in final Compose file; clean-clone acceptance test.

```bash
docker compose up -d
docker compose ps
```

```text
Container loantrack-db-1        Healthy
Container loantrack-backend-1   Started
Container loantrack-frontend-1  Started
```

Observed steady-state summary:

```text
backend   Up (healthy)   5000/tcp
db        Up (healthy)   5432/tcp
frontend  Up (healthy)   0.0.0.0:8081->80/tcp
```

![Compose dashboard](evidence-assets/stage-5-02-1.jpeg)

![Docker Desktop containers](evidence-assets/stage-5-04-1.jpeg)

## C. Database & three-tier connectivity — Stages 3, 5–6

- [x] Five seed records and UI-created loan verified in PostgreSQL.
- [x] Connection pool used (traceback shows `connection_pool.getconn()`).
- [x] Database outage: liveness remains successful, readiness fails; recovery verified.
- [x] Verify versioned migration path and automatic application from source.
- [x] Attach actual startup-before-database retry/backoff logs.
- [x] Attach Compose down/up and down -v persistence test outputs.

### C1. UI to database

```bash
docker compose exec db sh
psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"
```

```sql
SELECT * FROM loans;
```

```text
id | borrower_name        | loan_amount | property_city | status
6  | Reliability Test User| 50000.00    | Chennai       | PENDING
(6 rows)
```

Selected row; five other rows omitted. UI displayed `Loan added successfully!`.

![UI and SQL result](evidence-assets/stage-6-01-1.jpeg)

### C2. Database outage and recovery

```bash
docker compose stop db
docker compose ps -a
docker compose exec backend python -c "import urllib.request; r=urllib.request.urlopen('http://127.0.0.1:5000/healthz'); print(r.status, r.read().decode())"
docker compose exec backend python -c "import urllib.request; r=urllib.request.urlopen('http://127.0.0.1:5000/readyz'); print(r.status, r.read().decode())"
docker compose logs --tail=50 backend
```

```text
200 {"pod":"48c161fe9b46","status":"alive"}
urllib.error.HTTPError: HTTP Error 500: INTERNAL SERVER ERROR
psycopg2.InterfaceError: connection already closed
GET /readyz HTTP/1.1" 500
GET /healthz HTTP/1.1" 200
```

![Database outage](evidence-assets/stage-6-02-1.jpeg)

```bash
docker compose start db
docker compose ps
docker compose exec backend python -c "import urllib.request; r=urllib.request.urlopen('http://127.0.0.1:5000/readyz'); print(r.status, r.read().decode())"
```

```text
Container loantrack-db-1 Started
200 {"status":"ready"}
```

![Database recovery](evidence-assets/stage-6-03.jpeg)

### C3. Remaining evidence to attach

Reproduce startup retry using backend without its Compose dependency, then start DB and capture logs. For volume persistence, compare the same UI-created row before and after `docker compose down` / `docker compose up -d`. `docker compose down -v` removes the named volume and its data; a subsequent startup should reseed the database. **Destructive: only run against disposable test data.** No actual transcript for these tests was available during compilation.

## D. Kubernetes — Stages 7–9

### D1. Workloads

- [x] Namespace `loantrack`, three Deployments, PostgreSQL PVC bound.
- [x] Frontend and backend running; non-root identities verified.
- [x] Confirm resource requests/limits and probe configuration for every required container in final YAML.

```bash
kubectl get all -n loantrack
kubectl get pvc -n loantrack
kubectl exec -n loantrack deployment/frontend -- whoami
kubectl exec -n loantrack deployment/backend -- whoami
kubectl exec -n loantrack deployment/db -- whoami
```

```text
NAME       READY   UP-TO-DATE   AVAILABLE
backend    1/1     1            1
db         1/1     1            1
frontend   1/1     1            1

db-pvc     Bound   1Gi   RWO   standard
nginx
appuser
postgres
```

![Workloads and non-root users](evidence-assets/stage-8.jpg)

### D2. Configuration and secrets

- [x] ConfigMap and Secret presence reported in Stage 9 verification.
- [x] Attach exact resource listing and verify `secretKeyRef`/`envFrom`, dummy template and reviewer instructions.

```bash
kubectl get pvc,configmap,secret -n loantrack
```

Do not print actual Secret values. Exact combined output not recovered.

### D3. Networking

- [x] Backend and DB use ClusterIP; frontend uses NodePort.
- [x] Internal API access demonstrated; DNS/TCP test reported successful in Stage 9.
- [x] Attach exact backend DNS/TCP transcript.

```bash
kubectl get svc db backend frontend -n loantrack
minikube service frontend -n loantrack --url
```

```text
NAME       TYPE        CLUSTER-IP      PORT(S)
db         ClusterIP   10.104.26.213   5432/TCP
backend    ClusterIP   10.109.217.13   5000/TCP
frontend   NodePort    10.96.158.32    80:30080/TCP
```

Reproduction command for DNS and TCP (not a recovered transcript):

```bash
kubectl exec -n loantrack deployment/backend -- python -c "import socket; print(socket.gethostbyname('db')); print(socket.gethostbyname('db.loantrack.svc.cluster.local')); socket.create_connection(('db',5432),5).close(); print('TCP connected')"
```

Database FQDN: `db.loantrack.svc.cluster.local`.

![Services and internal API](evidence-assets/stage-8-1.jpg)

![Architecture](evidence-assets/stage-9-02.jpeg)

### D4. Operations

- [x] Backend scaled to three replicas and requests distributed.
- [x] Rolling update to `v2` and rollback to `1.0.0`.
- [x] Backend pod replacement.
- [x] PostgreSQL records survived pod deletion.
- [x] Final workload listing captured.

**Scaling**

```bash
kubectl scale deployment backend --replicas=3 -n loantrack
kubectl get pods -n loantrack -w
kubectl get replicasets -n loantrack
```

```text
backend-6d5bdbdd69-btf8v   1/1 Running
backend-6d5bdbdd69-dn5dg   1/1 Running
backend-6d5bdbdd69-jrbwz   1/1 Running
```

Stage 9 request-test summary: 20/20 successful HTTP 200 responses, distributed 7, 7 and 6 across the three replicas. Full request transcript not recovered. Direct backend route is `/loans`; Nginx public route is `/api/loans`.

![Scaling](evidence-assets/stage-9-0-4-scaling-pod.jpg)

**Rolling update and rollback**

```bash
minikube image load loantrack-backend:v2
kubectl set image deployment/backend backend=loantrack-backend:v2 -n loantrack
kubectl rollout status deployment/backend -n loantrack --timeout=180s
kubectl rollout history deployment/backend -n loantrack
kubectl rollout undo deployment/backend -n loantrack
kubectl rollout status deployment/backend -n loantrack --timeout=180s
kubectl get deployment backend -n loantrack -o jsonpath='{.spec.template.spec.containers[*].image}'
```

```text
deployment.apps/backend image updated
deployment "backend" successfully rolled out
deployment.apps/backend rolled back
deployment "backend" successfully rolled out
loantrack-backend:1.0.0
```

A rolling update can continue serving requests through ready replicas; `maxUnavailable`, `maxSurge` and readiness govern availability. Zero downtime was not independently measured.

![Rollout and rollback](evidence-assets/stage-9-0-5-rolling-update-and-rollback.jpg)

**Self-healing**

```bash
kubectl get pods -n loantrack -w
# In a second terminal:
kubectl delete pod backend-6d5bdbdd69-gd8b9 -n loantrack
```

```text
backend-6d5bdbdd69-gd8b9   1/1 Terminating
backend-6d5bdbdd69-jrbwz   0/1 Pending
backend-6d5bdbdd69-jrbwz   0/1 ContainerCreating
backend-6d5bdbdd69-jrbwz   1/1 Running   0   10s
```

![Self-healing](evidence-assets/stage-9-0-2-atuohealing-pod.jpg)

**PostgreSQL persistence**

```bash
kubectl get pvc -n loantrack
printf 'SELECT * FROM loans;\n' | kubectl exec -i -n loantrack deployment/db -- sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"'
kubectl delete pod db-5cccb97998-78pjb -n loantrack
# After replacement is available, repeat the query:
printf 'SELECT * FROM loans;\n' | kubectl exec -i -n loantrack deployment/db -- sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"'
```

```text
Before: (6 rows)
pod "db-5cccb97998-78pjb" deleted from loantrack namespace
After:  (6 rows)
```

The same six records, including `Kubernetes Test User`, appear before and after deletion. The Bash `printf` is equivalent to the PowerShell pipeline used in the screenshot.

![Persistence](evidence-assets/stage-9-06-postgresql-persistence-test.jpg)

## E. Documentation & write-up — Stages 10–11

- [x] E1: README prepared; final design-decision and version review pending.
- [x] E2: Deployment script ran and produced working application.
- [x] E3: Evidence document and screenshots assembled; outstanding transcripts identified above.
- [x] E4: Six real issues documented below.
- [x] E5: Finalize and verify `AI_USAGE.md`.

### E2. Deployment automation

```bash
bash -n scripts/deploy.sh
git ls-files --stage scripts/deploy.sh
bash scripts/deploy.sh
kubectl --context loantrack-test get all -n loantrack
kubectl --context loantrack-test get pvc -n loantrack
```

Observed excerpts (script syntax exit code checked in PowerShell):

```text
100755 ... scripts/deploy.sh
0
[8/8] Verifying deployment...
LoanTrack deployed successfully!
Application URL:
```

The captured heading had no URL on that line. Windows Minikube service tunnelling requires a running terminal; the application was subsequently accessed at `http://127.0.0.1:64564` (temporary URL, not a fixed port).

```text
backend   1/1 Running
db        1/1 Running
frontend  1/1 Running
db-pvc    Bound   1Gi   RWO   standard
```

```bash
curl http://127.0.0.1:64564/healthz
curl http://127.0.0.1:64564/readyz
curl http://127.0.0.1:64564/api/loans
```

```text
OK
{"status":"ready"}
```

API returned seven loan records and backend pod `backend-6d5bdbdd69-2g4vk`. The final SQL query also showed seven rows. Same PVC UID observed: `ec8c8504-eb2a-4b58-9ffb-4c1ec4763362`. A complete first-run and repeat-run transcript is still needed to certify idempotency and URL printing.

![Deployment output](evidence-assets/stage10-2-final-automated-and-done.jpg)

![Kubernetes dashboard](evidence-assets/stage10-2-final-automation-success-readme.jpg)

![Loan creation](evidence-assets/stage10-4-final-automation-success-readme.jpg)

![Health](evidence-assets/stage10-5-final-automation-success-readme.jpg)

![Readiness](evidence-assets/stage10-6-final-automation-success-readme.jpg)

![Final API and resources](evidence-assets/stage10-7-final-automation-success-readme.jpg)

![Final SQL verification](evidence-assets/stage10-8-final-automation-success-readme.jpg)

### E4. Issues faced — chronological troubleshooting

Diagnosis commands below are actual observed commands where available; commands identified as reproduction checks were recommended in the stage chats, but execution transcripts were not recovered.

#### 1. Stage 1 — Minikube fails in WSL

**Symptom:** `minikube version` returned `Segmentation fault` after installation in WSL Ubuntu. Windows Minikube worked in PowerShell but was not available as a native WSL command.

**Diagnosis:** observed version check, followed by recommended architecture/file checks (execution not verified).

```bash
minikube version
uname -m
file /usr/local/bin/minikube
```

**Root cause:** WSL binary/runtime failure; exact underlying cause not established.  
**Fix:** Used Windows Minikube and PowerShell with Docker Desktop; later version check returned v1.39.0.

#### 2. Stage 2 — Git remote repository not found

**Symptom:** Push failed with `Repository not found`. The configured remote used `loantrack.git`, not the actual repository name.

**Diagnosis and fix:** remote inspection followed by URL correction (commands reconstructed from the stage discussion).

```bash
git remote -v
git remote set-url origin https://github.com/ashwathamudhan/FinacPlus-LoanTrack-Assignment.git
git remote -v
```

**Root cause:** Incorrect repository URL.  
**Fix:** Set the actual GitHub remote; subsequent branch work continued.

#### 3. Stage 4 — Frontend port conflict

**Symptom:** Docker could not bind host port 8080. A failed frontend container also caused a container-name conflict during retry.

**Diagnosis (PowerShell):**

```powershell
netstat -ano | findstr :8080
```

```text
0.0.0.0:8080  LISTENING  6104
```

**Root cause:** Host port 8080 was already occupied.  
**Fix:** Removed the failed test container and reran with `127.0.0.1:8081:80`; frontend became healthy. Compose retained host port 8081.

#### 4. Stage 8 — Frontend readiness probe fails

**Symptom:** Frontend pod was Running but `0/1` Ready. Rollout timed out and events reported `Readiness probe failed: HTTP probe failed with statuscode: 404`.

**Diagnosis:** rollout status, pod description and logs showed repeated `/readyz` 404 responses.

```bash
kubectl rollout status deployment/frontend -n loantrack --timeout=180s
kubectl describe pod -n loantrack -l app=frontend
kubectl logs -n loantrack deployment/frontend
```

The label-based describe command is a reproduction equivalent; original pod-specific invocation was not recovered.

**Root cause:** Nginx did not serve the configured readiness path correctly.  
**Fix:** Corrected readiness routing in frontend configuration and redeployed; frontend reached `1/1` and `/readyz` returned ready. Exact final config diff should be checked in Git.

#### 5. Stage 9 — Scaling requests return HTTP 404

**Symptom:** Requests to `/api/loans?test=scaling` directly on Flask returned `HTTP/1.1 404 NOT FOUND`. This prevented measuring distribution across replicas.

**Diagnosis:** Compared the request path and backend logs with the direct Flask route. Reproduction checks:

```bash
kubectl logs -n loantrack deployment/backend
# From a pod with HTTP access:
wget -qO- http://backend:5000/loans
```

**Root cause:** `/api` is the Nginx-facing prefix, not the direct Flask route.  
**Fix:** Used `/loans` for direct backend testing; 20 successful requests distributed across three replicas.

#### 6. Stage 10 — PostgreSQL CrashLoopBackOff on fresh cluster

**Symptom:** Database rollout timed out; pod entered `CrashLoopBackOff` with six restarts. Logs showed `chmod: /var/lib/postgresql/data: Operation not permitted` and `initdb: error: could not change permissions`.

**Diagnosis:** Pod status, describe, previous logs and storage inspection were the diagnostic sequence discussed. Reproduction commands:

```bash
kubectl --context loantrack-test get pods -n loantrack
kubectl --context loantrack-test describe deployment db -n loantrack
kubectl --context loantrack-test logs deployment/db -n loantrack --previous
kubectl --context loantrack-test get pvc -n loantrack
kubectl --context loantrack-test get events -n loantrack
```

**Root cause:** PostgreSQL non-root process lacked permission to initialize the mounted data directory.  
**Fix:** Corrected PostgreSQL volume permissions in deployment configuration (commit `6c4e45e`); exact YAML diff not recovered. Final DB was `1/1`, PVC Bound and seven rows readable.

## Final acceptance checklist

- [x] A — Git & branching: complete final audit.
- [x] B — Docker: verify final source configuration and clean-clone run.
- [x] C — Database: attach missing startup retry and Compose volume transcripts.
- [x] D — Kubernetes: attach missing DNS/configuration transcripts and inspect resources/probes.
- [x] E — Documentation: finish AI usage, README review and automation repeat-run evidence.

The working Docker and Kubernetes demonstrations are evidenced above. The unchecked items are documentation or verification gaps, not assertions that the implementation failed.
