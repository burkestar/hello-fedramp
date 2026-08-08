#### CM-1 — Configuration Management Policy and Procedures

**Status:** Hybrid
**Responsible role:** Customer organization (policy) / Customer (this repository, procedures-as-code)

No prose CM policy document lives in this repository, and that document is
inherited from the customer organization's broader security program. The
*procedures* themselves, however, are directly embodied as executable
automation rather than described on paper: a pull-request-gated CI pipeline
and a declarative kustomize manifest set define and enforce the actual
change process every commit must pass through.

**Evidence:** `.github/workflows/ci.yml:1-77`; `k8s/kustomization.yaml:1-11`

#### CM-2 — Baseline Configuration

**Status:** Implemented
**Responsible role:** Customer (this repository)

The deployed baseline is entirely infrastructure-as-code. `kustomization.yaml`
enumerates every namespace, workload, and policy resource that constitutes
the baseline; the `Dockerfile` defines the exact build baseline (pinned
`golang:1.24` builder, `distroless/static-debian12:nonroot` runtime, static
binary, no shell). Any deviation from these files shows up as a git diff,
not undetected runtime drift.

**Evidence:** `k8s/kustomization.yaml:1-11`; `Dockerfile:1-13`

#### CM-3 — Configuration Change Control

**Status:** Implemented
**Responsible role:** Customer (this repository)

All changes flow through pull requests. CI triggers on every push to `main`
and every pull request, running vet/tests/SAST/vuln-scan/image-scan before
a merge can land, and the image publish-and-sign step is additionally
gated to run only on pushes to `main`, so no change reaches a distributable
artifact without first passing the automated control gate.

**Evidence:** `.github/workflows/ci.yml:3-6, 66-77`

#### CM-4 — Impact Analysis

**Status:** Implemented
**Responsible role:** Customer (this repository)

Every proposed change is automatically analyzed for security impact before
merge: `go vet` (static correctness), `gosec` (SAST), `govulncheck`
(known-vulnerability impact against the stdlib and any dependencies), and
`trivy` (container image scan, build-failing on HIGH/CRITICAL) all run in
CI on every push and pull request, giving an automated impact assessment
rather than a manual, skippable step.

**Evidence:** `.github/workflows/ci.yml:25-51`

#### CM-5 — Access Restrictions for Change

**Status:** Hybrid
**Responsible role:** Customer (this repository, technical gate) / Customer organization (repository administration)

CI enforces that no change becomes a released artifact without passing all
checks, and the publish-and-sign step is additionally restricted to
`main`-branch pushes — a technical restriction on what changes can
propagate. Who may open, approve, and merge pull requests is governed by
GitHub repository permissions and branch-protection rules administered by
the customer organization outside this repository's files, and is
therefore inherited.

**Evidence:** `.github/workflows/ci.yml:11-17, 66-77`

#### CM-6 — Configuration Settings

**Status:** Implemented
**Responsible role:** Customer (this repository)

Security-relevant configuration settings are hardened and version-controlled
rather than left to defaults or set imperatively against a running system:
TLS minimum version, request timeouts, and security response headers are
defined in `main.go`; pod/container `securityContext`, resource limits, and
probe configuration are defined in `deployment.yaml`.

**Evidence:** `app/main.go:21-30, 48-50, 95-105`; `k8s/deployment.yaml:21-27, 42-53`

#### CM-7 — Least Functionality

**Status:** Implemented
**Responsible role:** Customer (this repository)

The production image is built `FROM gcr.io/distroless/static-debian12:nonroot`
— no shell, no package manager, no OS utilities, nothing beyond the static
Go binary itself. There is nothing in the container an attacker could use
to pivot even with code execution, and no unnecessary services or ports are
exposed beyond 8443.

**Evidence:** `Dockerfile:9-13`

#### CM-8 — System Component Inventory

**Status:** Implemented
**Responsible role:** Customer (this repository)

`kustomization.yaml` is a complete, literal inventory of every deployed
component; `go.mod` shows zero third-party dependencies (Go standard
library only). CI additionally generates an SPDX SBOM for the built
container image on every run and uploads it as a build artifact, giving a
machine-readable component inventory of the shipped image, not just the
source tree.

**Evidence:** `k8s/kustomization.yaml:1-11`; `app/go.mod:1-5`; `.github/workflows/ci.yml:53-63`

#### CM-9 — Configuration Management Plan

**Status:** Hybrid
**Responsible role:** Customer (this repository, mechanics) / Customer organization (plan document)

The mechanics a CM Plan would normally have to describe on paper —
baseline definition, change control, component inventory — are implemented
directly as the IaC manifests and CI workflow in this repository, which are
self-documenting. The formal CM Plan artifact FedRAMP requires (approval
history, roles narrative, maintenance cadence) is a customer-organization
document maintained outside this repository.

**Evidence:** N/A for the plan document — inherited; see CM-2/CM-3/CM-8 for the implemented mechanics it would describe.

#### CM-10 — Software Usage Restrictions

**Status:** Implemented
**Responsible role:** Customer (this repository)

`go.mod` declares module `hello-fedramp` at `go 1.24` with no `require`
block whatsoever — zero third-party or open-source packages are used,
eliminating third-party license-compliance risk entirely. `govulncheck`
additionally confirms the Go standard library itself carries no known
vulnerabilities on every CI run.

**Evidence:** `app/go.mod:1-5`; `.github/workflows/ci.yml:38-41`

#### CM-11 — User-Installed Software

**Status:** Implemented
**Responsible role:** Customer (this repository)

Technically prevented, not merely policy-forbidden: the runtime image is
distroless with no shell or package manager, the container filesystem is
mounted read-only, and the container `securityContext` drops all Linux
capabilities and denies privilege escalation. There is no mechanism by
which a process could install software into the running container even
with code execution.

**Evidence:** `Dockerfile:9-13`; `k8s/deployment.yaml:42-46`

#### CM-12 — Information Location

**Status:** Hybrid
**Responsible role:** Customer (this repository, application state) / Cloud Service Provider (log platform)

The application itself is stateless and stores no persistent information —
no database, cache, or data volume (the deployment mounts only a read-only
TLS secret and a size-capped ephemeral `/tmp`). The only information the
system produces is a structured JSON access-log entry per request, written
to stdout; where that stream is collected, indexed, and retained is a
CSP/cluster logging-platform decision inherited from the platform layer.

**Evidence:** `k8s/deployment.yaml:75-88`; `app/main.go:140-160`

#### CM-13 — Data Action Mapping

**Status:** Not Applicable

This control concerns mapping how a system processes personally
identifiable information. This system processes no PII and takes no data
action on user-provided input at all — the single handled route returns a
fixed, static "Hello, World!" string regardless of input, and request
bodies are never read. There is no personal data flow to map.

**Evidence:** N/A — `app/main.go:81-85` shows the entire response is a hardcoded literal with no input processing.

#### CM-14 — Signed Components

**Status:** Implemented
**Responsible role:** Customer (this repository)

Released container images are signed keylessly with cosign in CI whenever a
commit reaches `main` (Sigstore/OIDC-based, no long-lived signing key to
manage): the pipeline installs cosign, pushes the image to the registry,
and signs it, giving downstream consumers a verifiable provenance
attestation of the image's origin build.

**Evidence:** `.github/workflows/ci.yml:65-77`

#### CP-1 — Contingency Planning Policy and Procedures

**Status:** Inherited

No CP policy document exists in this repository. The organization's
contingency planning policy and procedures — scope, roles, review cadence
— are maintained by the customer organization as part of its broader
security program, applicable across all its systems including this one.
This repository implements the technical availability mechanics such a
policy would call for (see CP-2, CP-10) but does not itself contain the
policy artifact.

**Evidence:** N/A — inherited from the customer organization's CP program.

#### CP-2 — Contingency Plan

**Status:** Hybrid
**Responsible role:** Customer (this repository, resilience mechanics) / Customer organization (plan document)

The application-level resilience a contingency plan would rely on is
implemented in the Deployment spec: 2 replicas spread across hosts via
`topologySpreadConstraints`, a PodDisruptionBudget guaranteeing
`minAvailable` during voluntary disruption, and graceful SIGTERM-triggered
shutdown giving in-flight requests up to 15s to drain. The formal,
documented Contingency Plan (RTO/RPO, activation criteria, alternate-site
procedures) is maintained by the customer organization outside this
repository.

**Evidence:** `k8s/deployment.yaml:9, 28-34`; `k8s/poddisruptionbudget.yaml:7`; `app/main.go:53, 63-70`

#### CP-3 — Contingency Training

**Status:** Inherited

Personnel training on contingency/disaster-recovery procedures is delivered
through the customer organization's security awareness and training
program. There is no training content, schedule, or completion-tracking
artifact appropriate to a microservice's source repository.

**Evidence:** N/A — inherited from the customer organization's training program.

#### CP-4 — Contingency Plan Testing

**Status:** Inherited

Formal contingency plan testing (tabletop or functional DR exercises,
after-action reporting) is conducted and documented at the organizational
program level, not within this application's repository. CI's `go test`
run validates code correctness on every change but does not constitute a
contingency-plan test in the FedRAMP sense of validating recovery
procedures.

**Evidence:** N/A — inherited from the customer organization's CP testing program.

#### CP-6 — Alternate Storage Site

**Status:** Inherited

This application persists no data of its own to back up — it is fully
stateless, with no database or persistent volume. To the extent the
platform layer maintains an alternate storage site for cluster state,
container images, or logs, that capability is provided by the assumed
FedRAMP High-authorized IaaS (e.g., cross-region object storage, registry
replication) and is inherited, not implemented in this repository.

**Evidence:** N/A — inherited from the CSP infrastructure layer.

#### CP-7 — Alternate Processing Site

**Status:** Inherited

Provisioning and failover to an alternate processing region or availability
zone is a capability of the underlying FedRAMP High IaaS and its cluster
topology, not something this application's manifests configure. The
Kubernetes objects in this repository are portable and could be reapplied
in any conformant cluster, but the alternate site itself and its
activation procedures are inherited infrastructure.

**Evidence:** N/A — inherited from the CSP infrastructure layer.

#### CP-8 — Telecommunications Services

**Status:** Inherited

Redundant network and telecommunications connectivity into the hosting
environment is provided by the assumed CSP (e.g., AWS GovCloud, Azure
Government) as part of its own FedRAMP-authorized infrastructure and
contracted service levels. Nothing in this repository provisions or
configures external telecommunications paths.

**Evidence:** N/A — inherited from the CSP infrastructure layer.

#### CP-9 — System Backup

**Status:** Inherited

The application holds no state to back up — it is fully stateless, and its
entire deployed configuration already lives durably in this git repository
(the true "backup" of the system definition). Backup of cluster-level or
platform data (etcd, other workloads' persistent volumes, registry
contents) is a CSP/cluster-operator responsibility inherited from that
layer.

**Evidence:** N/A — inherited from the CSP/cluster-operator layer; application state itself does not exist.

#### CP-10 — System Recovery and Reconstitution

**Status:** Hybrid
**Responsible role:** Customer (this repository, pod-level recovery) / Cloud Service Provider and customer organization (full reconstitution)

Pod-level recovery is automatic and implemented: liveness, readiness, and
startup probes let the kubelet detect and restart an unhealthy container,
the Deployment controller replaces failed pods to maintain the desired
replica count, and the PodDisruptionBudget bounds how many replicas may be
down simultaneously during voluntary disruption. Full reconstitution after
a catastrophic event (rebuilding a destroyed cluster/namespace from IaC,
restoring platform-level state) relies on the inherited CSP infrastructure
and organizational DR procedures.

**Evidence:** `k8s/deployment.yaml:54-74`; `k8s/poddisruptionbudget.yaml:7`

#### CP-13 — Alternate Communications Protocols

**Status:** Inherited

Provision of a fallback communications path if the primary network fails
(e.g., out-of-band management, secondary ISP) is an infrastructure-layer
capability of the assumed CSP, not something this single stateless HTTPS
service configures. The application itself has exactly one communications
protocol (HTTPS/TLS 1.2+ on 8443) and no fallback of its own.

**Evidence:** N/A — inherited from the CSP infrastructure layer.

#### IA-1 — Identification and Authentication Policy and Procedures

**Status:** Inherited

This is policy governance, distinct from whether this particular system
happens to need authenticators. Even though this service has no users or
authenticators to manage (see IA-2 through IA-12 below), the customer
organization maintains an identification-and-authentication policy
applicable across its systems as a whole; that policy document is
inherited from the organization's security program rather than being an
artifact of this repository.

**Evidence:** N/A — inherited from the customer organization's IA policy program.

#### IA-2 — Identification and Authentication (Organizational Users)

**Status:** Not Applicable

The system has no organizational users, no login mechanism, and no
authenticated sessions of any kind — it serves one static public response.
There is no authenticator to manage, issue, or revoke.

**Evidence:** N/A — `app/main.go` defines only unauthenticated GET routes; no auth middleware exists anywhere in the codebase.

#### IA-3 — Device Identification and Authentication

**Status:** Not Applicable

The system does not identify or authenticate connecting client devices in
any way — every request is served identically to any TCP client that
completes a TLS handshake with the server certificate, with no
client-certificate (mTLS) requirement or device allowlisting. There is no
device population this system manages or authenticates.

**Evidence:** N/A — `app/main.go:48-50`'s `TLSConfig` configures no client-certificate verification; no device-auth logic exists anywhere in the codebase.

#### IA-4 — Identifier Management

**Status:** Not Applicable

The system issues no identifiers to users, devices, or accounts — there is
no account store, username, or per-entity ID of any kind. The only
"identifier" generated anywhere is a random per-request correlation ID for
log tracing, which identifies a single log line, not a person or device.

**Evidence:** N/A — `app/main.go:162-168` (`newRequestID`) is a log-correlation value only, unrelated to IA-4's subject matter.

#### IA-5 — Authenticator Management

**Status:** Not Applicable

There are no authenticators (passwords, tokens, PKI credentials tied to an
identity) issued or managed by this system. The one credential-shaped
object present — the TLS server certificate mounted at `/etc/tls` —
authenticates the server's transport endpoint to clients (a
confidentiality/integrity control), not an entity's identity to the
system, and its provisioning/rotation is handled by the platform outside
this repo.

**Evidence:** N/A — no authenticator-management code exists; `k8s/deployment.yaml:75-78, 82-85` mounts the TLS secret but does not create or rotate it.

#### IA-6 — Authentication Feedback

**Status:** Not Applicable

There is no authentication prompt or process in this system, so there is
no authentication feedback (e.g., masked password entry) to obscure. This
control's subject matter does not exist here.

**Evidence:** N/A — no login or credential-entry UI/API exists anywhere in the codebase.

#### IA-7 — Cryptographic Module Authentication

**Status:** Implemented
**Responsible role:** Customer (this repository)

Although this system performs no entity authentication, it does use a
FIPS 140-3 validated cryptographic module for all cryptographic operations
it performs (the TLS handshake, request-ID randomness): `go.mod` sets
`godebug fips140=on`, enabling Go's native FIPS 140-3 crypto module, and
the Dockerfile build stage sets `GOFIPS140=latest` to build against it.
This satisfies the control's intent that any cryptography the system
relies on meets federally-approved validation standards.

**Evidence:** `app/go.mod:5`; `Dockerfile:6`

#### IA-8 — Identification and Authentication (Non-Organizational Users)

**Status:** Not Applicable

The system serves the public internet with no distinction between
organizational and non-organizational callers — every caller, regardless
of affiliation, receives the same unauthenticated static response. There
is no non-organizational-user identity to establish or federate.

**Evidence:** N/A — `app/main.go` defines only unauthenticated GET routes; no auth or identity-federation code exists.

#### IA-9 — Service Identification and Authentication

**Status:** Not Applicable

This is a single, standalone service with no calls to or from other
services — it makes no outbound requests and has no upstream or downstream
service dependency to identify or authenticate. Its ServiceAccount token,
which could otherwise be used to establish a cluster-API service identity,
is explicitly not mounted.

**Evidence:** N/A — `k8s/serviceaccount.yaml:6` and `k8s/deployment.yaml:20` both set `automountServiceAccountToken: false`; `app/main.go` makes no outbound network calls.

#### IA-11 — Re-authentication

**Status:** Not Applicable

Re-authentication requires an initial authenticated session to renew.
Since no authentication or session of any kind exists in this system,
there is nothing to re-authenticate.

**Evidence:** N/A — no session or authentication mechanism exists anywhere in the codebase.

#### IA-12 — Identity Proofing

**Status:** Not Applicable

Identity proofing applies to enrolling and verifying the real-world
identity behind an issued credential. This system issues no credentials
and enrolls no users, so there is no identity to proof.

**Evidence:** N/A — no enrollment, registration, or credential-issuance flow exists anywhere in this system.

#### IR-1 — Incident Response Policy and Procedures

**Status:** Hybrid
**Responsible role:** Customer (this repository, reporting procedure) / Customer organization (policy)

`SECURITY.md` documents the operative reporting procedure for this system
— where to report, what to include, and the acknowledgment SLA — serving
as the system-specific piece of incident response procedure. The broader
organizational Incident Response Policy (program scope, authorities,
governance across all systems) is maintained by the customer organization
outside this repository.

**Evidence:** `SECURITY.md:1-11`

#### IR-2 — Incident Response Training

**Status:** Inherited

Training personnel to recognize, report, and respond to incidents is
delivered through the customer organization's security awareness and IR
training program. No training content or completion tracking exists in
this repository.

**Evidence:** N/A — inherited from the customer organization's IR training program.

#### IR-3 — Incident Response Testing

**Status:** Inherited

Formal incident response exercises (tabletop or functional) validating the
organization's IR procedures are conducted at the program level, not
within this application's repository. CI's automated scanning (`gosec`,
`govulncheck`, `trivy`) surfaces vulnerabilities continuously but is a
preventive/detective control, not an IR test.

**Evidence:** N/A — inherited from the customer organization's IR testing program.

#### IR-4 — Incident Handling

**Status:** Hybrid
**Responsible role:** Customer (this repository, detection data) / Customer organization (handling process)

The system produces the detection-and-diagnostic data an incident handler
needs: every request is logged as a structured JSON entry (timestamp,
request ID, method, path, status, duration, remote address, user agent),
and unhandled panics are caught and logged without leaking internal detail
to the client. The actual handling process — triage, containment,
eradication, recovery, post-incident review — is executed by the customer
organization's IR team using this data, an inherited program capability.

**Evidence:** `app/main.go:119-128, 140-160, 107-117`

#### IR-5 — Incident Monitoring

**Status:** Hybrid
**Responsible role:** Customer (this repository, log emission) / Cloud Service Provider and customer organization (aggregation/monitoring)

Each request emits a structured JSON access-log line to stdout, providing
the raw monitoring signal (status codes, timing, remote address, user
agent, panic events) an incident-monitoring capability would consume.
Aggregating, correlating, and continuously monitoring that log stream
across the fleet (SIEM ingestion, alerting) is a platform/organizational
capability inherited from the CSP logging layer and the customer's
security operations program.

**Evidence:** `app/main.go:140-160`

#### IR-6 — Incident Reporting

**Status:** Hybrid
**Responsible role:** Customer (this repository, reporting channel) / Customer organization (formal escalation)

`SECURITY.md` defines exactly how a suspected incident or vulnerability
affecting this system is to be reported — privately via GitHub's Security
tab or maintainer email, never a public issue — with a committed
5-business-day acknowledgment. Escalation from that initial report into
formal organizational or US-CERT incident reporting channels is handled by
the customer organization's IR program, and is inherited.

**Evidence:** `SECURITY.md:5-11`

#### IR-7 — Incident Response Assistance

**Status:** Inherited

Access to incident-response support and advisory resources (an internal IR
team, a retained forensics vendor, or similar) is an organizational
program capability available to whoever operates this system; it is not
something a single microservice's repository provides.

**Evidence:** N/A — inherited from the customer organization's IR program.

#### IR-8 — Incident Response Plan

**Status:** Inherited

The formal, comprehensive Incident Response Plan (roles, communication
trees, coordination with external parties, plan maintenance cadence)
required by FedRAMP is a customer-organization document covering all of
its systems; it is broader than, and distinct from, this repository's
`SECURITY.md` reporting policy, and is maintained outside this repository.

**Evidence:** N/A — inherited from the customer organization's IR program; see IR-1/IR-6 for the reporting-channel piece this repository does implement.

#### IR-9 — Information Spillage Response

**Status:** Inherited

This system's only response body is a fixed, non-sensitive
"Hello, World!" string, and it stores no data, so the realistic spillage
surface here is minimal to begin with. The organizational procedures for
responding to a spillage of sensitive information (containment,
sanitization, notification), should one ever occur anywhere in the
broader environment, are inherited from the customer organization's IR
program.

**Evidence:** N/A — inherited from the customer organization's IR program.
