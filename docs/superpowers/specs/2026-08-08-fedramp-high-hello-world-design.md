# Design: FedRAMP High "Hello World" Reference Deployment

Date: 2026-08-08
Status: Approved

## Goal

Rebuild the existing trivial Python hello-world app into a minimal, hardened
Go service deployed on Kubernetes that demonstrates technical implementation
of the controls in the FedRAMP High baseline (NIST SP 800-53 Rev 5), backed
by a Markdown SSP (`docs/SSP.md`) that cites concrete evidence (file/line) in
this repo for each control.

## Non-goals / honesty caveats (must be stated in the SSP itself)

- This is a **reference/demonstration artifact**, not a real ATO package. A
  real FedRAMP High authorization requires a 3PAO assessment, an actual
  organization with real policies, a POA&M process, continuous monitoring
  infrastructure, and OSCAL-formatted submissions to the FedRAMP PMO. None of
  that exists here.
- Org-level and physical/environmental controls (PE, most PS, parts of MP,
  physical aspects of CP/MA) are attributed as **Inherited** from a generic,
  unnamed "FedRAMP High-authorized IaaS" (e.g. AWS GovCloud, Azure
  Government) per the standard shared-responsibility model. No specific
  vendor is named or verified.
- The SSP covers **base controls** (e.g. `AC-2`, `SC-8`) from the FedRAMP High
  baseline. Control enhancements required at High (e.g. `AC-2(1)`) are folded
  into the base control's narrative rather than itemized as separate rows,
  to avoid citing exact enhancement numbers from memory in a document that
  is supposed to be evidence-backed. This limitation is stated explicitly in
  the SSP's methodology section.
- FIPS 199 categorization: the system genuinely processes no PII/CUI and
  would categorize Low/Low/Low in reality. It is being run through the High
  baseline anyway per explicit exercise scope, which the SSP states plainly.

## Architecture

### Application

Single Go 1.24+ binary, stdlib `net/http` only — no third-party HTTP
framework, to minimize dependency/CVE surface (CM-7, SA-15, SR-3).

Routes:
- `GET /` → `200 text/plain "Hello, World!\n"`
- `GET /healthz` → liveness (process is up)
- `GET /readyz` → readiness (process can serve traffic)
- anything else → `404`, anything non-GET → `405`

Cross-cutting middleware (applied to all routes):
- **Access logging**: one structured JSON line per request to stdout —
  `timestamp, request_id, method, path, status, duration_ms, remote_addr,
  user_agent`. This is the AU-family evidence; the SSP documents that a
  cluster-level log pipeline (Fluent Bit/CloudWatch/etc., inherited/external)
  is expected to ship stdout to a SIEM — this repo can only prove it emits
  structured, parseable audit events, not that a downstream SIEM exists.
- **Panic recovery**: recovers panics, logs them, returns bare `500` with no
  stack trace or internal detail in the response body (SI-11).
- **Security response headers**: `Strict-Transport-Security`,
  `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`,
  `Content-Security-Policy: default-src 'none'`,
  `Referrer-Policy: no-referrer`.
- **Server timeouts**: `ReadHeaderTimeout`, `ReadTimeout`, `WriteTimeout`,
  `IdleTimeout` all set to mitigate slowloris-style resource exhaustion
  (SC-5).

TLS: the server listens on `:8443` with TLS 1.2 minimum, certificate and key
loaded from files (mounted from a k8s Secret in deployment). The binary is
built with Go's native FIPS 140-3 mode (`GOFIPS140=latest` build-time
setting, Go ≥1.24) so the crypto module backing TLS is FIPS-validated
(SC-13). No plaintext HTTP listener in production config.

Graceful shutdown: on `SIGTERM`, stop accepting new connections, drain
in-flight requests within a bounded timeout, then exit — required for clean
rolling updates under the Deployment strategy (CP-10, availability).

### Repository layout

```
app/
  main.go            # server, routes, middleware, TLS/FIPS setup
  main_test.go        # unit tests for handlers, headers, health endpoints
  go.mod
Dockerfile             # multi-stage: golang:1.24 builder -> distroless nonroot
k8s/
  kustomization.yaml
  namespace.yaml
  serviceaccount.yaml
  deployment.yaml
  service.yaml
  networkpolicy.yaml
  poddisruptionbudget.yaml
  hpa.yaml
  resourcequota.yaml
.github/workflows/ci.yml
docs/SSP.md
SECURITY.md
README.md
```

### Container

Multi-stage `Dockerfile`:
1. `golang:1.24` builder stage: `CGO_ENABLED=0 GOFIPS140=latest go build` a
   static binary.
2. `gcr.io/distroless/static-debian12:nonroot` final stage: copy the binary
   only. No shell, no package manager, runs as uid/gid 65532 by default.

### Kubernetes (`k8s/`, kustomize base)

- `namespace.yaml` — labeled `pod-security.kubernetes.io/enforce: restricted`
  (native Pod Security Admission, no extra controller needed — CM-6, CM-7,
  AC-6).
- `serviceaccount.yaml` — dedicated SA, `automountServiceAccountToken: false`
  (AC-6).
- `deployment.yaml` — 2 replicas, `topologySpreadConstraints`; pod
  `securityContext`: `runAsNonRoot: true`, fixed uid/gid 65532,
  `seccompProfile: RuntimeDefault`; container `securityContext`:
  `allowPrivilegeEscalation: false`, `readOnlyRootFilesystem: true`,
  `capabilities: drop: [ALL]`; explicit `resources.requests/limits`;
  `livenessProbe`/`readinessProbe`/`startupProbe` on `/healthz`/`/readyz`
  over HTTPS; TLS secret mounted read-only at a fixed path.
- `service.yaml` — `ClusterIP`, port 8443.
- `networkpolicy.yaml` — default-deny ingress and egress for the namespace,
  plus explicit allow rules (ingress to 8443 from the ingress-controller
  namespace, egress to kube-dns only) (SC-7, AC-4).
- `poddisruptionbudget.yaml` — `minAvailable: 1`.
- `hpa.yaml` — CPU-based autoscaling, min 2 / max 5.
- `resourcequota.yaml` — namespace-level compute/object count caps.

### CI/CD (`.github/workflows/ci.yml`)

Sequential job: `go vet` → `go test -race -cover` → `gosec` (SAST, RA-5/SA-11)
→ `govulncheck` (dependency/vuln scan, RA-5/SI-2) → `docker build` → `trivy`
image scan failing the build on HIGH/CRITICAL (RA-5) → `syft` SBOM generation
in SPDX format, uploaded as a build artifact (SR-4, SA-22) → `cosign`
keyless signing of the built image (SI-7, SR-11), gated on running on the
main branch so PRs don't attempt signing.

### docs/SSP.md structure

1. System identification (name, description, impact level HIGH, purpose)
2. FIPS 199 categorization and its caveat (see non-goals above)
3. Authorization boundary description (what's in scope: the app, its
   container, the k8s namespace/manifests, the CI pipeline; what's out of
   scope: the underlying cluster control plane, IaaS, network fabric)
4. Shared responsibility model summary (Customer vs CSP vs Shared) with the
   generic-IaaS assumption stated explicitly
5. Methodology: status taxonomy — **Implemented** (this repo directly
   implements it), **Inherited** (provided by the assumed underlying
   FedRAMP High CSP), **Not Applicable** (with justification — e.g. no
   authentication subsystem exists because there are no user accounts or
   CUI/PII), **Hybrid** (shared between this repo and the platform); how
   High-baseline enhancements are folded into base-control narratives;
   evidence citation format (`file:line`)
6. Control implementation summary table: one row per family (AC, AT, AU, CA,
   CM, CP, IA, IR, MA, MP, PE, PL, PM, PS, RA, SA, SC, SI, SR) with counts of
   Implemented/Inherited/N-A/Hybrid
7. Per-family detailed sections, one subsection per base control in that
   family's High baseline, each with: title, status, responsible role,
   narrative, evidence citation
8. Appendix: POA&M stub (empty table + process description), continuous
   monitoring plan stub (what would need to run in production: vuln
   rescanning cadence, log review cadence, annual assessment)

## Testing plan

- Go unit tests (`app/main_test.go`): each route returns expected
  status/body; security headers present on every response; `/healthz` and
  `/readyz` return 200; non-GET returns 405; unknown path returns 404.
- `go vet ./...` clean.
- Manifest validation: `kustomize build k8s/` (or `kubectl kustomize`)
  succeeds and produces valid-looking YAML; `kubectl apply --dry-run=client`
  if a cluster/kubeconfig context is available locally, otherwise
  server-side validation is skipped and noted as such rather than faked.
- `docker build` locally if Docker is available; otherwise note that build
  was not executed locally and rely on the CI workflow definition as the
  evidence artifact.

## Parallelization plan for implementation

These workstreams touch disjoint files and can be built concurrently by
separate subagents once the plan is written:

1. **App**: `app/main.go`, `app/main_test.go`, `app/go.mod`
2. **Container**: `Dockerfile`
3. **Kubernetes manifests**: everything under `k8s/`
4. **CI workflow**: `.github/workflows/ci.yml`, `SECURITY.md`
5. **SSP document**: `docs/SSP.md` (largest single piece of work — this one
   depends on knowing final file paths/line numbers from workstreams 1-4, so
   it should be drafted from the agreed design/plan and then reconciled
   against the actual files once 1-4 land, or run last)

`README.md` update happens last, after all pieces exist, to describe the
real, final commands.
