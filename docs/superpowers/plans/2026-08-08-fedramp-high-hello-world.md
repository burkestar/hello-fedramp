# FedRAMP High Hello World Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild the trivial hello-world app as a hardened Go/Kubernetes service and produce an evidence-backed Markdown SSP documenting FedRAMP High (NIST SP 800-53 Rev 5) control implementation.

**Architecture:** A dependency-free Go 1.24+ HTTPS server (distroless container, native FIPS 140-3 build) deployed via hardened kustomize manifests, built/scanned/signed by a GitHub Actions pipeline, documented by `docs/SSP.md`.

**Tech Stack:** Go (stdlib `net/http` only, zero third-party deps), Docker (distroless nonroot base), Kubernetes + kustomize, GitHub Actions + gosec/govulncheck/trivy/syft/cosign.

## Global Constraints

- Go module name: `hello-fedramp`; Go directive: `go 1.24`; toolchain available locally is go1.26.2 (backward compatible).
- Zero third-party Go dependencies — stdlib only. No `go.sum` needed.
- App binary listens HTTPS-only on `:8443`, TLS min version 1.2, cert/key read from `TLS_CERT_FILE`/`TLS_KEY_FILE` env vars defaulting to `/etc/tls/tls.crt` / `/etc/tls/tls.key`.
- Routes (Go 1.22+ enhanced ServeMux patterns): `GET /{$}` (exact root only), `GET /healthz`, `GET /readyz`. Everything else falls through to the mux's automatic 404/405.
- Namespace: `hello-fedramp`. Common label on all resources/pods: `app.kubernetes.io/name: hello-fedramp`. ServiceAccount/Deployment/Service/PDB/HPA all named `hello-fedramp`. TLS Secret name: `hello-fedramp-tls` (assumed pre-provisioned by ops/cert-manager — not created by this repo).
- Container image reference used in manifests: `hello-fedramp:latest` (locally built, `imagePullPolicy: IfNotPresent`, matching the existing repo convention in the current `k8s.yaml`).
- Docker/kubectl are installed locally but the Docker daemon is not running and there is no reachable cluster in this environment — `docker build` and any cluster-contacting `kubectl` command cannot be executed here. Use `go build`/`go vet`/`go test` (all work locally) and `kubectl kustomize k8s/` (renders client-side, no cluster needed) for verification. Note anything unverifiable rather than claiming it passed.
- No emojis in any file.

---

### Task 1: Go application

**Files:**
- Create: `app/go.mod`
- Create: `app/main.go`
- Create: `app/main_test.go`
- Delete: `app.py` (superseded)

**Interfaces:**
- Produces: an HTTPS server binary built from `app/` that later tasks (Dockerfile, k8s manifests, SSP) reference by its routes (`/`, `/healthz`, `/readyz`), its port (8443), and its env vars (`ADDR`, `TLS_CERT_FILE`, `TLS_KEY_FILE`).

- [ ] **Step 1: Write `app/go.mod`**

```
module hello-fedramp

go 1.24

godebug fips140=on
```

- [ ] **Step 2: Write the failing tests in `app/main_test.go`**

```go
package main

import (
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestHelloHandler(t *testing.T) {
	rr := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "/", nil)
	newMux().ServeHTTP(rr, req)

	if rr.Code != http.StatusOK {
		t.Fatalf("status = %d, want %d", rr.Code, http.StatusOK)
	}
	if got, want := rr.Body.String(), "Hello, World!\n"; got != want {
		t.Fatalf("body = %q, want %q", got, want)
	}
}

func TestHealthz(t *testing.T) {
	rr := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "/healthz", nil)
	newMux().ServeHTTP(rr, req)

	if rr.Code != http.StatusOK {
		t.Fatalf("status = %d, want %d", rr.Code, http.StatusOK)
	}
}

func TestReadyz(t *testing.T) {
	rr := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "/readyz", nil)
	newMux().ServeHTTP(rr, req)

	if rr.Code != http.StatusOK {
		t.Fatalf("status = %d, want %d", rr.Code, http.StatusOK)
	}
}

func TestUnknownPathIs404(t *testing.T) {
	rr := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "/nope", nil)
	newMux().ServeHTTP(rr, req)

	if rr.Code != http.StatusNotFound {
		t.Fatalf("status = %d, want %d", rr.Code, http.StatusNotFound)
	}
}

func TestWrongMethodIs405(t *testing.T) {
	rr := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodPost, "/", nil)
	newMux().ServeHTTP(rr, req)

	if rr.Code != http.StatusMethodNotAllowed {
		t.Fatalf("status = %d, want %d", rr.Code, http.StatusMethodNotAllowed)
	}
}

func TestSecurityHeadersPresent(t *testing.T) {
	rr := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "/", nil)
	withSecurityHeaders(newMux()).ServeHTTP(rr, req)

	for _, h := range []string{
		"Strict-Transport-Security",
		"X-Content-Type-Options",
		"X-Frame-Options",
		"Content-Security-Policy",
		"Referrer-Policy",
	} {
		if rr.Header().Get(h) == "" {
			t.Errorf("missing header %s", h)
		}
	}
}

func TestPanicRecoveryReturns500WithoutLeakingDetail(t *testing.T) {
	panicky := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		panic("boom: internal secret detail")
	})
	rr := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "/", nil)
	withRecovery(panicky).ServeHTTP(rr, req)

	if rr.Code != http.StatusInternalServerError {
		t.Fatalf("status = %d, want %d", rr.Code, http.StatusInternalServerError)
	}
	if got := rr.Body.String(); got == "boom: internal secret detail" {
		t.Fatalf("response leaked panic detail: %q", got)
	}
}
```

- [ ] **Step 3: Run tests to verify they fail**

Run: `cd app && go test ./... -v`
Expected: FAIL — `newMux`, `withSecurityHeaders`, `withRecovery` undefined.

- [ ] **Step 4: Write `app/main.go`**

```go
// Command server is a minimal, FedRAMP-High-hardened "Hello, World!" HTTPS
// service: TLS-only, structured JSON audit logging, no third-party
// dependencies. See docs/SSP.md for the control mapping this implements.
package main

import (
	"context"
	"crypto/rand"
	"crypto/tls"
	"encoding/hex"
	"encoding/json"
	"errors"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"
)

const (
	defaultAddr       = ":8443"
	defaultCertFile   = "/etc/tls/tls.crt"
	defaultKeyFile    = "/etc/tls/tls.key"
	readHeaderTimeout = 5 * time.Second
	readTimeout       = 10 * time.Second
	writeTimeout      = 10 * time.Second
	idleTimeout       = 60 * time.Second
	shutdownGrace     = 15 * time.Second
)

func main() {
	logger := log.New(os.Stdout, "", 0)

	addr := envOr("ADDR", defaultAddr)
	certFile := envOr("TLS_CERT_FILE", defaultCertFile)
	keyFile := envOr("TLS_KEY_FILE", defaultKeyFile)

	handler := withRecovery(withSecurityHeaders(withAccessLog(logger, newMux())))

	srv := &http.Server{
		Addr:              addr,
		Handler:           handler,
		ReadHeaderTimeout: readHeaderTimeout,
		ReadTimeout:       readTimeout,
		WriteTimeout:      writeTimeout,
		IdleTimeout:       idleTimeout,
		TLSConfig: &tls.Config{
			MinVersion: tls.VersionTLS12,
		},
	}

	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	go func() {
		logger.Printf(`{"event":"listening","addr":%q}`, addr)
		if err := srv.ListenAndServeTLS(certFile, keyFile); err != nil && !errors.Is(err, http.ErrServerClosed) {
			logger.Fatalf(`{"event":"listen_error","error":%q}`, err.Error())
		}
	}()

	<-ctx.Done()
	stop()

	shutdownCtx, cancel := context.WithTimeout(context.Background(), shutdownGrace)
	defer cancel()
	if err := srv.Shutdown(shutdownCtx); err != nil {
		logger.Printf(`{"event":"shutdown_error","error":%q}`, err.Error())
	}
}

func newMux() *http.ServeMux {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /{$}", helloHandler)
	mux.HandleFunc("GET /healthz", healthzHandler)
	mux.HandleFunc("GET /readyz", readyzHandler)
	return mux
}

func helloHandler(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "text/plain; charset=utf-8")
	w.WriteHeader(http.StatusOK)
	_, _ = w.Write([]byte("Hello, World!\n"))
}

func healthzHandler(w http.ResponseWriter, r *http.Request) {
	w.WriteHeader(http.StatusOK)
}

func readyzHandler(w http.ResponseWriter, r *http.Request) {
	w.WriteHeader(http.StatusOK)
}

func withSecurityHeaders(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		h := w.Header()
		h.Set("Strict-Transport-Security", "max-age=63072000; includeSubDomains")
		h.Set("X-Content-Type-Options", "nosniff")
		h.Set("X-Frame-Options", "DENY")
		h.Set("Content-Security-Policy", "default-src 'none'")
		h.Set("Referrer-Policy", "no-referrer")
		next.ServeHTTP(w, r)
	})
}

func withRecovery(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		defer func() {
			if rec := recover(); rec != nil {
				log.Printf(`{"event":"panic_recovered","path":%q}`, r.URL.Path)
				w.WriteHeader(http.StatusInternalServerError)
			}
		}()
		next.ServeHTTP(w, r)
	})
}

type accessLogEntry struct {
	Time       string `json:"time"`
	RequestID  string `json:"request_id"`
	Method     string `json:"method"`
	Path       string `json:"path"`
	Status     int    `json:"status"`
	DurationMS int64  `json:"duration_ms"`
	RemoteAddr string `json:"remote_addr"`
	UserAgent  string `json:"user_agent"`
}

type statusRecorder struct {
	http.ResponseWriter
	status int
}

func (s *statusRecorder) WriteHeader(code int) {
	s.status = code
	s.ResponseWriter.WriteHeader(code)
}

func withAccessLog(logger *log.Logger, next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		start := time.Now()
		rec := &statusRecorder{ResponseWriter: w, status: http.StatusOK}
		next.ServeHTTP(rec, r)

		entry := accessLogEntry{
			Time:       start.UTC().Format(time.RFC3339Nano),
			RequestID:  newRequestID(),
			Method:     r.Method,
			Path:       r.URL.Path,
			Status:     rec.status,
			DurationMS: time.Since(start).Milliseconds(),
			RemoteAddr: r.RemoteAddr,
			UserAgent:  r.UserAgent(),
		}
		if b, err := json.Marshal(entry); err == nil {
			logger.Println(string(b))
		}
	})
}

func newRequestID() string {
	b := make([]byte, 16)
	if _, err := rand.Read(b); err != nil {
		return "unavailable"
	}
	return hex.EncodeToString(b)
}

func envOr(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}
```

- [ ] **Step 5: Run tests to verify they pass**

Run: `cd app && go vet ./... && go test ./... -race -cover -v`
Expected: PASS, all tests green.

- [ ] **Step 6: Remove the superseded Python app**

Run: `git rm app.py`

- [ ] **Step 7: Commit**

```bash
git add app/go.mod app/main.go app/main_test.go
git commit -m "Rebuild hello-world as hardened Go/HTTPS service

Replaces the Python stdlib server with a dependency-free Go 1.24+
HTTPS-only service: TLS 1.2+, FIPS 140-3 build mode, structured JSON
access logging, panic recovery, security response headers, and
graceful shutdown.

Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>"
```

---

### Task 2: Container image

**Files:**
- Modify: `Dockerfile` (full rewrite)

**Interfaces:**
- Consumes: `app/go.mod`, `app/main.go` from Task 1 (module `hello-fedramp`, package `main`, no deps).
- Produces: an image whose entrypoint is `/server`, listening on 8443, running as the distroless `nonroot` user (uid/gid 65532) — later referenced by `k8s/deployment.yaml`.

- [ ] **Step 1: Write `Dockerfile`**

```dockerfile
# syntax=docker/dockerfile:1
FROM golang:1.24 AS build
WORKDIR /src
COPY app/go.mod ./
COPY app/main.go ./
ENV CGO_ENABLED=0 GOOS=linux GOFIPS140=latest
RUN go build -trimpath -ldflags="-s -w" -o /out/server .

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /out/server /server
USER nonroot:nonroot
EXPOSE 8443
ENTRYPOINT ["/server"]
```

- [ ] **Step 2: Attempt a local build to validate syntax**

Run: `docker build -t hello-fedramp:latest .`
Expected: either a successful build, or a Docker-daemon-not-running error. If the daemon isn't reachable, record that the build could not be verified locally in this environment rather than claiming it passed — do not skip this step, just report the actual outcome truthfully.

- [ ] **Step 3: Commit**

```bash
git add Dockerfile
git commit -m "Harden Dockerfile: multi-stage build, distroless nonroot, FIPS

Static binary built with GOFIPS140=latest for Go's native FIPS 140-3
crypto module; final image has no shell, no package manager, and runs
as the distroless nonroot user.

Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>"
```

---

### Task 3: Kubernetes manifests

**Files:**
- Delete: `k8s.yaml` (superseded)
- Create: `k8s/kustomization.yaml`
- Create: `k8s/namespace.yaml`
- Create: `k8s/serviceaccount.yaml`
- Create: `k8s/deployment.yaml`
- Create: `k8s/service.yaml`
- Create: `k8s/networkpolicy.yaml`
- Create: `k8s/poddisruptionbudget.yaml`
- Create: `k8s/hpa.yaml`
- Create: `k8s/resourcequota.yaml`

**Interfaces:**
- Consumes: image `hello-fedramp:latest` from Task 2; app port 8443, routes `/healthz` `/readyz` from Task 1.
- Produces: namespace `hello-fedramp`, label `app.kubernetes.io/name: hello-fedramp`, Service `hello-fedramp` port 8443 — cited by the SSP as evidence.

- [ ] **Step 1: Write `k8s/namespace.yaml`**

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: hello-fedramp
  labels:
    pod-security.kubernetes.io/enforce: restricted
    pod-security.kubernetes.io/audit: restricted
    pod-security.kubernetes.io/warn: restricted
```

- [ ] **Step 2: Write `k8s/serviceaccount.yaml`**

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: hello-fedramp
  namespace: hello-fedramp
automountServiceAccountToken: false
```

- [ ] **Step 3: Write `k8s/deployment.yaml`**

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: hello-fedramp
  namespace: hello-fedramp
  labels:
    app.kubernetes.io/name: hello-fedramp
spec:
  replicas: 2
  revisionHistoryLimit: 3
  selector:
    matchLabels:
      app.kubernetes.io/name: hello-fedramp
  template:
    metadata:
      labels:
        app.kubernetes.io/name: hello-fedramp
    spec:
      serviceAccountName: hello-fedramp
      automountServiceAccountToken: false
      securityContext:
        runAsNonRoot: true
        runAsUser: 65532
        runAsGroup: 65532
        fsGroup: 65532
        seccompProfile:
          type: RuntimeDefault
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: kubernetes.io/hostname
          whenUnsatisfiable: ScheduleAnyway
          labelSelector:
            matchLabels:
              app.kubernetes.io/name: hello-fedramp
      containers:
        - name: hello-fedramp
          image: hello-fedramp:latest
          imagePullPolicy: IfNotPresent
          ports:
            - name: https
              containerPort: 8443
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            capabilities:
              drop: ["ALL"]
          resources:
            requests:
              cpu: 50m
              memory: 32Mi
            limits:
              cpu: 200m
              memory: 64Mi
          livenessProbe:
            httpGet:
              path: /healthz
              port: https
              scheme: HTTPS
            initialDelaySeconds: 5
            periodSeconds: 10
          readinessProbe:
            httpGet:
              path: /readyz
              port: https
              scheme: HTTPS
            initialDelaySeconds: 3
            periodSeconds: 5
          startupProbe:
            httpGet:
              path: /healthz
              port: https
              scheme: HTTPS
            failureThreshold: 12
            periodSeconds: 5
          volumeMounts:
            - name: tls
              mountPath: /etc/tls
              readOnly: true
            - name: tmp
              mountPath: /tmp
      volumes:
        - name: tls
          secret:
            secretName: hello-fedramp-tls
            defaultMode: 0440
        - name: tmp
          emptyDir:
            sizeLimit: 16Mi
```

- [ ] **Step 4: Write `k8s/service.yaml`**

```yaml
apiVersion: v1
kind: Service
metadata:
  name: hello-fedramp
  namespace: hello-fedramp
  labels:
    app.kubernetes.io/name: hello-fedramp
spec:
  type: ClusterIP
  selector:
    app.kubernetes.io/name: hello-fedramp
  ports:
    - name: https
      port: 8443
      targetPort: https
```

- [ ] **Step 5: Write `k8s/networkpolicy.yaml`**

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-all
  namespace: hello-fedramp
spec:
  podSelector: {}
  policyTypes: ["Ingress", "Egress"]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-https-ingress
  namespace: hello-fedramp
spec:
  podSelector:
    matchLabels:
      app.kubernetes.io/name: hello-fedramp
  policyTypes: ["Ingress"]
  ingress:
    - ports:
        - protocol: TCP
          port: 8443
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-dns-egress
  namespace: hello-fedramp
spec:
  podSelector:
    matchLabels:
      app.kubernetes.io/name: hello-fedramp
  policyTypes: ["Egress"]
  egress:
    - to:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: kube-system
      ports:
        - protocol: UDP
          port: 53
        - protocol: TCP
          port: 53
```

- [ ] **Step 6: Write `k8s/poddisruptionbudget.yaml`**

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: hello-fedramp
  namespace: hello-fedramp
spec:
  minAvailable: 1
  selector:
    matchLabels:
      app.kubernetes.io/name: hello-fedramp
```

- [ ] **Step 7: Write `k8s/hpa.yaml`**

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: hello-fedramp
  namespace: hello-fedramp
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: hello-fedramp
  minReplicas: 2
  maxReplicas: 5
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
```

- [ ] **Step 8: Write `k8s/resourcequota.yaml`**

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: hello-fedramp-quota
  namespace: hello-fedramp
spec:
  hard:
    requests.cpu: "1"
    requests.memory: 512Mi
    limits.cpu: "2"
    limits.memory: 1Gi
    pods: "10"
---
apiVersion: v1
kind: LimitRange
metadata:
  name: hello-fedramp-limits
  namespace: hello-fedramp
spec:
  limits:
    - type: Container
      default:
        cpu: 200m
        memory: 64Mi
      defaultRequest:
        cpu: 50m
        memory: 32Mi
```

- [ ] **Step 9: Write `k8s/kustomization.yaml`**

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - namespace.yaml
  - serviceaccount.yaml
  - deployment.yaml
  - service.yaml
  - networkpolicy.yaml
  - poddisruptionbudget.yaml
  - hpa.yaml
  - resourcequota.yaml
```

- [ ] **Step 10: Validate the manifests render and pass client-side schema validation**

Run: `kubectl kustomize k8s/ | kubectl apply --dry-run=client -f -`
Expected: every resource prints `... (dry run)` with no errors. If no cluster context is reachable and this errors purely on connection (not schema), fall back to `kubectl kustomize k8s/ > /dev/null` to confirm it at least renders, and note that server/client dry-run validation was not fully verifiable in this environment.

- [ ] **Step 11: Remove the superseded flat manifest and commit**

```bash
git rm k8s.yaml
git add k8s/
git commit -m "Replace flat k8s manifest with hardened kustomize base

Namespace-scoped restricted Pod Security Admission, non-root/read-only
rootfs/dropped-capabilities Deployment, default-deny NetworkPolicy with
explicit allows, PDB, HPA, and namespace ResourceQuota/LimitRange.

Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>"
```

---

### Task 4: CI/CD pipeline and vulnerability disclosure policy

**Files:**
- Create: `.github/workflows/ci.yml`
- Create: `SECURITY.md`

**Interfaces:**
- Consumes: `app/` module layout from Task 1, `Dockerfile` from Task 2.
- Produces: a pipeline definition and a disclosure policy — both cited directly as SSP evidence (no runtime dependency on other tasks' code).

- [ ] **Step 1: Write `.github/workflows/ci.yml`**

```yaml
name: ci

on:
  push:
    branches: [main]
  pull_request:

permissions:
  contents: read

jobs:
  build-test-scan:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      packages: write
      id-token: write
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-go@v5
        with:
          go-version: '1.24'

      - name: go vet
        working-directory: app
        run: go vet ./...

      - name: go test
        working-directory: app
        run: go test -race -cover ./...

      - name: gosec (SAST)
        uses: securego/gosec@master
        with:
          args: ./app/...

      - name: govulncheck (dependency/vuln scan)
        run: |
          go install golang.org/x/vuln/cmd/govulncheck@latest
          cd app && govulncheck ./...

      - name: docker build
        run: docker build -t hello-fedramp:${{ github.sha }} .

      - name: trivy image scan
        uses: aquasecurity/trivy-action@master
        with:
          image-ref: hello-fedramp:${{ github.sha }}
          severity: HIGH,CRITICAL
          exit-code: '1'

      - name: generate SBOM (SPDX)
        uses: anchore/sbom-action@v0
        with:
          image: hello-fedramp:${{ github.sha }}
          format: spdx-json
          output-file: sbom.spdx.json

      - uses: actions/upload-artifact@v4
        with:
          name: sbom
          path: sbom.spdx.json

      - name: install cosign
        if: github.ref == 'refs/heads/main' && github.event_name == 'push'
        uses: sigstore/cosign-installer@v3

      - name: push and sign image
        if: github.ref == 'refs/heads/main' && github.event_name == 'push'
        env:
          IMAGE: ghcr.io/${{ github.repository }}
        run: |
          echo "${{ secrets.GITHUB_TOKEN }}" | docker login ghcr.io -u "${{ github.actor }}" --password-stdin
          docker tag hello-fedramp:${{ github.sha }} "$IMAGE:${{ github.sha }}"
          docker push "$IMAGE:${{ github.sha }}"
          cosign sign --yes "$IMAGE:${{ github.sha }}"
```

- [ ] **Step 2: Write `SECURITY.md`**

```markdown
# Security Policy

## Reporting a Vulnerability

Report suspected vulnerabilities privately via GitHub's "Report a
vulnerability" flow under this repository's Security tab, or by emailing
the maintainer listed in the repository owner profile. Do not open a
public issue for a suspected vulnerability.

Include: affected component/file, reproduction steps, and impact. Expect
an acknowledgment within 5 business days.

## Supported Versions

Only the most recent commit on `main` is supported. There are no
long-lived release branches.

## Scanning in place

Every push and pull request runs `gosec` (static analysis), `govulncheck`
(known-vulnerability scanning against the Go standard library and any
dependencies), and `trivy` (container image scanning, build fails on
HIGH/CRITICAL findings) — see `.github/workflows/ci.yml`.
```

- [ ] **Step 3: Commit**

```bash
git add .github/workflows/ci.yml SECURITY.md
git commit -m "Add CI pipeline (SAST/vuln/image scan, SBOM, signing) and SECURITY.md

Every push runs gosec, govulncheck, and trivy (fails on HIGH/CRITICAL);
main-branch builds generate an SPDX SBOM and cosign-sign the image.

Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>"
```

---

### Task 5: SSP — draft family-group sections (4 parallel sub-tasks)

**Files:**
- Create: `docs/ssp-sections/group-a.md` (families AC, AT, AU, CA)
- Create: `docs/ssp-sections/group-b.md` (families CM, CP, IA, IR)
- Create: `docs/ssp-sections/group-c.md` (families MA, MP, PE, PL, PM, PS)
- Create: `docs/ssp-sections/group-d.md` (families RA, SA, SC, SI, SR)

**Interfaces:**
- Consumes: the real files produced by Tasks 1-4 (`app/main.go`, `app/main_test.go`, `app/go.mod`, `Dockerfile`, everything under `k8s/`, `.github/workflows/ci.yml`, `SECURITY.md`). **Before writing, Read all of those files to find real line numbers** — do not guess line numbers.
- Produces: one Markdown file per group, each a sequence of `####`-level subsections (one per control), ready to be concatenated verbatim into `docs/SSP.md` by Task 6. Do not include a top-level title or the summary table in these files — Task 6 owns document framing.

**Shared taxonomy (use identically across all four groups):**

- **Implemented** — this repository directly implements the control; cite `file:line`.
- **Inherited** — provided by the assumed underlying FedRAMP High-authorized IaaS (generic, e.g. AWS GovCloud / Azure Government) per the shared responsibility model, or by an organizational program that doesn't exist as code in this repo. No file citation; state what's inherited and from which layer.
- **Not Applicable** — the control's subject matter doesn't exist in this system (e.g. no user accounts, no removable media). Always state *why* concretely, not just "N/A".
- **Hybrid** — responsibility is split between this repo and the inherited platform/organization; describe both halves.

**Per-family default status** (apply these defaults; deviate per-control where the control text clearly calls for something else, and say why when you do):

- **AC** (Access Control): mostly Not Applicable — no user accounts, no authentication subsystem, the service is intentionally a public unauthenticated read-only endpoint (cite `AC-22` as Implemented for that intentional-publication decision). Exceptions: `AC-4` Implemented (NetworkPolicy), `AC-6` Implemented (RBAC/ServiceAccount/securityContext least privilege).
- **AT** (Awareness/Training): Inherited (organizational training program; not system-specific).
- **AU** (Audit/Accountability): Implemented for generation (`withAccessLog` in `app/main.go`); Hybrid for retention/correlation/SIEM (log shipping off the pod is an inherited cluster capability this repo doesn't configure).
- **CA** (Assessment/Authorization/Monitoring): Hybrid — this SSP document and the CI pipeline's per-push scans (`gosec`/`govulncheck`/`trivy`) are the Implemented half; formal assessment scheduling/POA&M tracking/org authorization is Inherited (organizational program).
- **CM** (Configuration Management): mostly Implemented — pinned base images, IaC manifests, CI checks, distroless least-functionality.
- **CP** (Contingency Planning): Hybrid — availability mechanics (replicas, PDB, HPA, graceful shutdown) Implemented; infrastructure-level backup/DR Inherited.
- **IA** (Identification/Authentication): Not Applicable — no human users or service-to-service authentication exists in this system; any cluster-level identity (kubelet, ServiceAccount tokens) is Inherited from the cluster/CSP.
- **IR** (Incident Response): Hybrid — `SECURITY.md` and structured logs are Implemented (reporting channel, detection data); the organizational IR program/on-call/forensics capability is Inherited.
- **MA** (Maintenance): Inherited — hardware/host maintenance is CSP responsibility; note the CI pipeline's `govulncheck`/`trivy` as the Hybrid half for keeping the *application* patched.
- **MP** (Media Protection): Inherited — the system has no removable/physical media; all storage is ephemeral container filesystem or CSP-managed block storage.
- **PE** (Physical/Environmental): Inherited — entirely CSP data-center responsibility.
- **PL** (Planning): Hybrid — this SSP and the design spec (`docs/superpowers/specs/2026-08-08-fedramp-high-hello-world-design.md`) satisfy the planning-artifact controls (Implemented); rules-of-behavior-type controls are Not Applicable (no end users).
- **PM** (Program Management): Inherited — these are organization-wide controls addressed by an organizational program plan, not a per-system artifact.
- **PS** (Personnel Security): Inherited — organizational HR/personnel security program.
- **RA** (Risk Assessment): Implemented — `govulncheck`/`trivy`/`gosec` in CI are the vulnerability-scanning evidence; categorization is this SSP's FIPS-199 section.
- **SA** (System/Services Acquisition): Hybrid — SDLC practices (SBOM, scanning, minimal deps) Implemented here; acquisition/vendor-management processes Inherited.
- **SC** (System/Communications Protection): mostly Implemented — TLS 1.2+, FIPS 140-3 build, NetworkPolicy, timeouts; DNS/network-fabric-level controls Inherited from cluster/CSP.
- **SI** (System/Information Integrity): mostly Implemented — `govulncheck`/`trivy` cadence (flaw remediation), panic recovery + no-detail error responses, cosign image signing (integrity); malware protection at the host/node level is Inherited.
- **SR** (Supply Chain Risk Management): Implemented — SBOM generation, cosign signing, dependency-free build, pinned base images are all direct evidence.

**Canonical control ID list per family (FedRAMP High baseline base controls, NIST SP 800-53 Rev 5 — cover every ID listed; this list is authoritative for this plan, do not add or invent IDs):**

- AC: AC-1, AC-2, AC-3, AC-4, AC-5, AC-6, AC-7, AC-8, AC-10, AC-11, AC-12, AC-14, AC-17, AC-18, AC-19, AC-20, AC-21, AC-22, AC-23, AC-24, AC-25
- AT: AT-1, AT-2, AT-3, AT-4, AT-6
- AU: AU-1, AU-2, AU-3, AU-4, AU-5, AU-6, AU-7, AU-8, AU-9, AU-10, AU-11, AU-12, AU-13, AU-14, AU-16
- CA: CA-1, CA-2, CA-3, CA-5, CA-6, CA-7, CA-8, CA-9
- CM: CM-1, CM-2, CM-3, CM-4, CM-5, CM-6, CM-7, CM-8, CM-9, CM-10, CM-11, CM-12, CM-13, CM-14
- CP: CP-1, CP-2, CP-3, CP-4, CP-6, CP-7, CP-8, CP-9, CP-10, CP-13
- IA: IA-1, IA-2, IA-3, IA-4, IA-5, IA-6, IA-7, IA-8, IA-9, IA-11, IA-12
- IR: IR-1, IR-2, IR-3, IR-4, IR-5, IR-6, IR-7, IR-8, IR-9
- MA: MA-1, MA-2, MA-3, MA-4, MA-5, MA-6
- MP: MP-1, MP-2, MP-3, MP-4, MP-5, MP-6, MP-7
- PE: PE-1, PE-2, PE-3, PE-4, PE-5, PE-6, PE-8, PE-9, PE-10, PE-11, PE-12, PE-13, PE-14, PE-15, PE-16, PE-17, PE-18, PE-20
- PL: PL-1, PL-2, PL-4, PL-8, PL-10, PL-11
- PM: PM-1, PM-2, PM-3, PM-4, PM-5, PM-6, PM-7, PM-8, PM-9, PM-10, PM-11, PM-12, PM-13, PM-14, PM-15, PM-16
- PS: PS-1, PS-2, PS-3, PS-4, PS-5, PS-6, PS-7, PS-8, PS-9
- RA: RA-1, RA-2, RA-3, RA-5, RA-7, RA-9
- SA: SA-1, SA-2, SA-3, SA-4, SA-5, SA-8, SA-9, SA-10, SA-11, SA-15, SA-16, SA-17, SA-21, SA-22
- SC: SC-1, SC-2, SC-4, SC-5, SC-7, SC-8, SC-10, SC-12, SC-13, SC-15, SC-17, SC-18, SC-20, SC-21, SC-22, SC-23, SC-28, SC-39
- SI: SI-1, SI-2, SI-3, SI-4, SI-5, SI-6, SI-7, SI-8, SI-10, SI-11, SI-12, SI-16
- SR: SR-1, SR-2, SR-3, SR-4, SR-5, SR-6, SR-8, SR-9, SR-10, SR-11, SR-12

**Per-control subsection template** (follow exactly; ~60-120 words of narrative per control is plenty):

```markdown
#### AC-6 — Least Privilege

**Status:** Implemented
**Responsible role:** Customer (this repository)

Pods run as a dedicated non-root UID/GID (65532), the container drops all
Linux capabilities, `allowPrivilegeEscalation` is disabled, and the
ServiceAccount does not auto-mount its token since the app makes no
Kubernetes API calls.

**Evidence:** `k8s/deployment.yaml:29-38` (securityContext), `k8s/serviceaccount.yaml:6` (automountServiceAccountToken: false)
```

Two more worked examples for calibration:

```markdown
#### PE-3 — Physical Access Control

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Physical access to the data centers hosting the Kubernetes cluster's
underlying compute is controlled by the IaaS provider under its own
FedRAMP High authorization. This repository has no physical infrastructure
and cannot implement this control directly.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO (not verified by this repo; see docs/SSP.md Shared Responsibility Model section).
```

```markdown
#### IA-2 — Identification and Authentication (Organizational Users)

**Status:** Not Applicable

The system has no organizational users, no login mechanism, and no
authenticated sessions of any kind — it serves one static public response.
There is no authenticator to manage, issue, or revoke.

**Evidence:** N/A — `app/main.go` defines only unauthenticated GET routes; no auth middleware exists anywhere in the codebase.
```

- [ ] **Step 1 (each of the 4 sub-tasks, run in parallel):** Read the Task 1-4 output files listed above, then write the assigned group file (`docs/ssp-sections/group-a.md` / `-b.md` / `-c.md` / `-d.md`) with one `####` subsection per control ID in that group's families, in family order, using the template and per-family defaults above.

- [ ] **Step 2 (each sub-task):** Self-check the file: every control ID from the assigned families' lists above appears exactly once as a `####` heading; every "Implemented" or "Hybrid" status has a real `file:line` citation (re-open the cited file and confirm the line number is correct); no "TBD"/placeholder text anywhere.

- [ ] **Step 3 (each sub-task): Commit**

```bash
git add docs/ssp-sections/group-a.md   # (or -b / -c / -d, whichever this sub-task owns)
git commit -m "Draft SSP sections for control families <list> (Task 5)

Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>"
```

---

### Task 6: Assemble docs/SSP.md

**Files:**
- Create: `docs/SSP.md`
- Delete: `docs/ssp-sections/` (folded into the final doc, no longer needed standalone)

**Interfaces:**
- Consumes: `docs/ssp-sections/group-a.md` through `group-d.md` from Task 5 (must run after all four land).

- [ ] **Step 1: Write the front matter, methodology, and shared responsibility sections of `docs/SSP.md`**

Include, in order:
1. Title and one-paragraph system description (name: `hello-fedramp`; a minimal HTTPS "Hello, World!" microservice; impact level HIGH).
2. A boxed **Scope and honesty caveat** section, copied in substance from the "Non-goals / honesty caveats" section of `docs/superpowers/specs/2026-08-08-fedramp-high-hello-world-design.md` — this is not a real ATO, org-level controls are attributed to an assumed generic FedRAMP High IaaS, and control enhancements are folded into base-control narratives rather than itemized.
3. FIPS 199 categorization: state the system genuinely handles no PII/CUI (Confidentiality Low, Integrity Low, Availability Low in reality) but is being run through the FedRAMP **High** baseline per explicit exercise scope.
4. Authorization boundary: in scope = the Go application, its container image, the `k8s/` manifests, and the CI pipeline in this repository; out of scope = the underlying Kubernetes control plane, node OS, and IaaS.
5. Shared Responsibility Model table: three columns (Layer, Responsible Party, Examples) covering Physical/Environmental (CSP), Compute/Network fabric (CSP), Kubernetes control plane (CSP or cluster operator, not this repo), Container/App layer (Customer — this repo), Organizational programs like HR/training/IR process (Customer org, inherited by this system but not implemented in code).
6. Methodology section defining the four-way status taxonomy (copy the definitions from Task 5's instructions) and the evidence citation format (`file:line`).

- [ ] **Step 2: Build and insert the control implementation summary table**

Count, per family, how many controls in `docs/ssp-sections/group-*.md` are Implemented / Inherited / Not Applicable / Hybrid (grep each file for `**Status:**` grouped under each `####` family boundary), and render a Markdown table: columns Family, Implemented, Inherited, Not Applicable, Hybrid, Total.

- [ ] **Step 3: Concatenate the four group files as the detailed control sections**

Insert the contents of `group-a.md`, `group-b.md`, `group-c.md`, `group-d.md` in that order under a `## Detailed Control Implementation` heading, each family group under its own `###` heading (e.g. `### Access Control, Awareness & Training, Audit & Accountability, Assessment & Authorization`).

- [ ] **Step 4: Write the closing appendix**

Include:
- **POA&M**: an empty table (columns: Weakness, Control, Severity, Remediation Plan, Target Date, Status) with one sentence explaining that a real deployment tracks open findings from the CI scans here rather than in prose.
- **Continuous Monitoring Plan**: bullet list — CI vulnerability scans run on every push (`govulncheck`, `trivy`, `gosec`); recommend monthly manual dependency review even absent code changes (stdlib CVEs); recommend annual reassessment of this SSP.

- [ ] **Step 5: Self-review against the plan's control ID list**

For each family in the canonical list (Task 5), confirm every listed control ID appears exactly once in `docs/SSP.md` with a Status line. Fix any gaps or duplicates by editing directly.

- [ ] **Step 6: Clean up and commit**

```bash
git rm -r docs/ssp-sections
git add docs/SSP.md
git commit -m "Assemble docs/SSP.md: full FedRAMP High control mapping

Base-control-level SSP covering all 20 NIST SP 800-53 Rev 5 families in
the FedRAMP High baseline, with evidence citations into this repo's
actual app/container/k8s/CI artifacts.

Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>"
```

---

### Task 7: README

**Files:**
- Modify: `README.md` (full rewrite)

**Interfaces:**
- Consumes: everything — must describe the real, final commands and file layout from Tasks 1-6.

- [ ] **Step 1: Rewrite `README.md`**

Cover: one-paragraph description; repo layout; local dev commands (`cd app && go test ./... -race -cover`, `go vet ./...`); container build (`docker build -t hello-fedramp:latest .`); manifest rendering/validation (`kubectl kustomize k8s/`); a note that deployment requires a pre-provisioned `hello-fedramp-tls` Secret in the `hello-fedramp` namespace; a link to `docs/SSP.md` as the compliance documentation entry point.

- [ ] **Step 2: Commit**

```bash
git add README.md
git commit -m "Update README for the hardened Go/k8s rebuild

Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>"
```
