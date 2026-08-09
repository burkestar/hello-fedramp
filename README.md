# hello-fedramp

A minimal, dependency-free "Hello, World!" HTTPS microservice in Go,
hardened and deployed on Kubernetes as a reference implementation of the
FedRAMP High control baseline (NIST SP 800-53 Rev 5). See
[docs/SSP.md](docs/SSP.md) for the full System Security Plan mapping every
applicable control to the evidence in this repository.

## Layout

```
app/                       Go application (stdlib net/http only, zero deps)
Dockerfile                 Multi-stage build -> distroless nonroot image
k8s/                        Kustomize base: namespace, workload, network policy,
                            PDB, HPA, resource quota
.github/workflows/ci.yml    vet/test, gosec, govulncheck, trivy, SBOM, cosign sign
docs/SSP.md                  System Security Plan
docs/superpowers/            Design spec and implementation plan this was built from
SECURITY.md                  Vulnerability disclosure policy
```

## Local development

```
cd app
go vet ./...
go test ./... -race -cover
```

## Container build

```
docker build -t hello-fedramp:latest .
```

The final image is `gcr.io/distroless/static-debian12:nonroot` — no shell,
no package manager, runs as a fixed non-root UID/GID (65532). The build
uses Go's native FIPS 140-3 crypto module (`GOFIPS140=latest`).

## Kubernetes manifests

```
kubectl kustomize k8s/
```

renders the full manifest set for review. Applying it to a cluster
(`kubectl apply -k k8s/`) requires a pre-provisioned TLS Secret named
`hello-fedramp-tls` in the `hello-fedramp` namespace (cert + key at
`tls.crt` / `tls.key`) — this repository does not create or manage that
secret. The Service listens on port 8443; there is no plaintext HTTP
listener.

## CI

Every push, pull request, and a weekly Monday-morning schedule run `go vet`,
`go test -race -cover`, `gosec` (SAST), `govulncheck` (vulnerability
scanning), a container build, and a `trivy` image scan that fails the build
on HIGH/CRITICAL findings, plus SBOM generation (SPDX). Pushes to `main`
additionally sign the built image with `cosign` (keyless, OIDC-based,
signing by digest). See
[.github/workflows/ci.yml](.github/workflows/ci.yml).

## Compliance documentation

[docs/SSP.md](docs/SSP.md) is the System Security Plan: FIPS 199
categorization, the shared-responsibility model assumed for the underlying
platform, and a base-control-level walkthrough of 216 controls (the
FedRAMP High baseline plus the organization-wide PM family) that apply to
a workload at this repository's authorization boundary, each cited against
the actual code and manifests above. Read its "Scope and Honesty Caveat"
section first — this is a
reference/demonstration artifact, not a real ATO package.
