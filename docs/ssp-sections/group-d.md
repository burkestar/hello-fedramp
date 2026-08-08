#### RA-1 — Policy and Procedures

**Status:** Inherited
**Responsible role:** Organization

Risk assessment policy and procedures — who owns the risk register, review
cadence, and roles/responsibilities — are organizational governance
artifacts, not something a single microservice repository can embody in
code. This demonstration project has no procuring organization behind it;
in a real deployment this control is inherited from the customer
organization's documented risk assessment policy. The technical outputs
that policy would mandate (vulnerability scanning, risk assessment) are
evidenced in the controls below.

**Evidence:** N/A — inherited/not applicable

---

#### RA-2 — Security Categorization

**Status:** Implemented
**Responsible role:** Customer (this repository)

The system's FIPS-199 impact categorization is documented explicitly in
the design record backing this SSP: the service genuinely handles no
PII/CUI and would categorize Low/Low/Low in a real assessment, but is
deliberately run through the FedRAMP High baseline as the exercise's
stated scope. That categorization decision, and the honesty caveat around
it, is written down rather than assumed or left implicit.

**Evidence:** `docs/superpowers/specs/2026-08-08-fedramp-high-hello-world-design.md:32-34`

---

#### RA-3 — Risk Assessment

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / Organization

This repo mechanizes the technical half of risk assessment: every push/PR
runs static analysis, dependency-vulnerability scanning, and container
image scanning, producing a continuously refreshed technical risk picture.
What's missing is the formal side — a documented likelihood/impact
methodology, a risk register, and a periodic risk assessment report signed
off by an authorizing official — which belongs to the organizational
risk-management program and is Inherited, not implemented in code.

**Evidence:** `.github/workflows/ci.yml:31-49` (gosec, govulncheck, trivy scan steps)

---

#### RA-5 — Vulnerability Monitoring and Scanning

**Status:** Implemented
**Responsible role:** Customer (this repository)

Every push and pull request runs three complementary scanners: `gosec`
(static analysis for Go security anti-patterns), `govulncheck` (known-
vulnerability scanning against the Go standard library, call-graph
aware), and `trivy` (container image scanning that fails the build
outright on HIGH/CRITICAL findings). Together they cover source-level,
dependency-level, and image-level vulnerability classes on every change.

**Evidence:** `.github/workflows/ci.yml:31-49` (gosec, govulncheck, trivy), `SECURITY.md:18-23`

---

#### RA-7 — Risk Response

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / Organization

Technical risk response is automated and binary: the CI `trivy` step is
configured with `exit-code: '1'` on HIGH/CRITICAL findings, so a
vulnerable image cannot be built, pushed, or signed — the pipeline itself
refuses to accept the risk. What's Inherited is the organizational side
of risk response: a POA&M process for tracking accepted/mitigated/
transferred risks that can't simply be blocked at build time, and the
authorizing official's risk-acceptance decisions.

**Evidence:** `.github/workflows/ci.yml:44-49` (trivy exit-code gate)

---

#### RA-9 — Criticality Analysis

**Status:** Not Applicable
**Responsible role:** Not Applicable

Criticality analysis identifies which components or functions within a
system are mission-critical so they can receive prioritized protection.
This service has exactly one function (return "Hello, World!") served by
a single homogeneous container with no internal component
differentiation, no upstream/downstream mission dependencies, and no
organizational criticality-tiering program to plug into — there is
nothing to tier against anything else. A real multi-service system would
need this; a single-function demo does not.

**Evidence:** N/A — inherited/not applicable

---

#### SA-1 — Policy and Procedures

**Status:** Inherited
**Responsible role:** Organization

Acquisition and system-and-services-acquisition policy — who approves
vendor selection, what security requirements go into statements of work,
how SDLC governance is documented — is organizational governance produced
before any code is written, not something a single application
repository can embody. This demonstration project has no procuring
organization or acquisition office behind it; in a real deployment, SA-1
would be inherited from the customer's documented acquisition policy,
with the technical controls it mandates evidenced under SA-3, SA-11, and
SA-15 below.

**Evidence:** N/A — inherited/not applicable

---

#### SA-2 — Allocation of Resources

**Status:** Inherited
**Responsible role:** Organization

Allocating budget, staffing, and time specifically to secure the
acquisition and development lifecycle — rather than treating security as
an unfunded afterthought — is a program-management and portfolio decision
made at the organizational level before a project's first commit. This
repository is the technical output of that allocation, not evidence of
the allocation decision itself; SA-2 is Inherited from the organization's
project-planning and budgeting process, which sits entirely outside
version control.

**Evidence:** N/A — inherited/not applicable

---

#### SA-3 — System Development Life Cycle

**Status:** Implemented
**Responsible role:** Customer (this repository)

The CI pipeline is the SDLC's enforced security gate: every change is
vetted (`go vet`), tested (`go test -race -cover`), statically analyzed
(`gosec`), vulnerability-scanned (`govulncheck`, `trivy`), and only then
built and, on `main`, signed. No change reaches a distributable artifact
without passing through this sequence, which is the concrete SDLC
evidence rather than a paper process.

**Evidence:** `.github/workflows/ci.yml:12-98` (build-test-scan and push-and-sign jobs)

---

#### SA-4 — Acquisition Process

**Status:** Inherited
**Responsible role:** Organization

Acquisition contracts — the language requiring vendors to deliver SBOMs,
undergo security assessments, meet FedRAMP control requirements, and
grant audit rights — are negotiated during procurement, a process this
repository has no role in and cannot evidence. This reference system was
built in-house with no third-party acquisition transaction involved, so
SA-4 is Inherited from the organization's procurement program; where this
repo does control third-party inputs (base images, toolchain), that's
addressed as a supply-chain control under the SR family instead.

**Evidence:** N/A — inherited/not applicable

---

#### SA-5 — System Documentation

**Status:** Implemented
**Responsible role:** Customer (this repository)

The system's architecture, routes, middleware behavior, TLS/FIPS
configuration, and Kubernetes topology are documented in the design
record, and the vulnerability-disclosure and scanning posture is
documented in `SECURITY.md`. Together these describe the system's
security-relevant functions and interfaces for both developers and
downstream reviewers.

**Evidence:** `docs/superpowers/specs/2026-08-08-fedramp-high-hello-world-design.md:36-137`, `SECURITY.md:1-23`

---

#### SA-8 — Security and Privacy Engineering Principles

**Status:** Implemented
**Responsible role:** Customer (this repository)

Defense-in-depth and least-privilege are structural, not incidental: the
middleware chain composes recovery, security headers, and access logging
around every handler; the container runs non-root with all Linux
capabilities dropped and a read-only root filesystem; the namespace
defaults to deny-all network traffic with narrow allow rules; and the CI
pipeline is itself split into two jobs by privilege — the build/test/scan
job token is scoped to `contents: read` only, while `packages: write` and
`id-token: write` are granted solely to the separate, conditionally-run
sign job that actually needs them — rather than a single job holding a
blanket grant for its entire run.

**Evidence:** `app/main.go:39` (middleware composition), `k8s/deployment.yaml:42-46` (container securityContext), `k8s/networkpolicy.yaml:1-8` (default-deny), `.github/workflows/ci.yml:14-16` (build-test-scan job: contents:read only), `.github/workflows/ci.yml:77-80` (push-and-sign job: additional grants scoped to signing)

---

#### SA-9 — External System Services

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / Organization

The build depends on a small set of external services — GitHub Actions as
the CI platform, `ghcr.io` as the container registry, and sigstore/cosign
for keyless OIDC-based signing — and their usage is fully declared in the
workflow, so what's consumed is transparent and auditable. What's
Inherited is the vendor-risk evaluation of those external services
themselves (their own compliance status, uptime SLAs, incident history),
which is an organizational SA-9 assessment, not a repo artifact.

**Evidence:** `.github/workflows/ci.yml:89-98` (cosign/ghcr usage), `Dockerfile:9` (gcr.io distroless base)

---

#### SA-10 — Developer Configuration Management

**Status:** Implemented
**Responsible role:** Customer (this repository)

The entire system is under git version control with every change flowing
through the same CI gate. Build inputs are pinned rather than floating:
the Go toolchain version is fixed in both `go.mod` and the CI `setup-go`
step, and the Docker builder/runtime base images are pinned to specific
tagged releases rather than `latest`, so builds are reproducible and
toolchain/base-image changes are explicit, reviewable diffs.

**Evidence:** `app/go.mod:3` (go 1.24), `.github/workflows/ci.yml:19-21` (setup-go pinned to 1.24), `Dockerfile:2,9` (golang:1.24, distroless-debian12:nonroot)

---

#### SA-11 — Developer Testing and Evaluation

**Status:** Implemented
**Responsible role:** Customer (this repository)

Unit tests exercise every route, both health endpoints, the 404/405
fallthrough, presence of every security header, and — specifically — that
a handler panic returns a bare 500 with no leaked detail. These run under
the race detector with coverage in CI, alongside `gosec` and
`govulncheck`, so functional and security-relevant behavior are both
evaluated pre-merge.

**Evidence:** `app/main_test.go:62-78` (security headers test), `app/main_test.go:80-94` (panic-recovery no-leak test), `.github/workflows/ci.yml:27-29` (go test -race -cover)

---

#### SA-15 — Development Process, Standards, and Tools

**Status:** Implemented
**Responsible role:** Customer (this repository)

The development standard here is minimalism as a security control:
`go.mod` declares zero third-party dependencies, so there is no
transitive dependency tree to introduce supply-chain risk — only the Go
standard library and toolchain are in scope for vulnerability scanning.
That standard is enforced by tooling (`govulncheck`, `gosec`), not left
to convention.

**Evidence:** `app/go.mod:1-5` (no require block), `.github/workflows/ci.yml:31-39` (gosec, govulncheck)

---

#### SA-16 — Developer-Provided Training

**Status:** Inherited
**Responsible role:** Organization

Ensuring developers receive security and privacy training appropriate to
their role is a human-resources and organizational-training-program
function — tracking completion, curriculum content, refresher cadence —
none of which a code repository can demonstrate. SA-16 is Inherited from
the organization's developer training program; there is no artifact in
this repo (a demonstration project with no enrolled training records)
that could serve as evidence.

**Evidence:** N/A — inherited/not applicable

---

#### SA-17 — Developer Security and Privacy Architecture and Design

**Status:** Implemented
**Responsible role:** Customer (this repository)

The security architecture is documented before-the-fact in the design
record (TLS/FIPS posture, middleware layering, network segmentation, pod
hardening) and then realized directly in code and manifests — the same
layered design (transport encryption, security headers, panic
containment, boundary enforcement, non-root execution) appears in both
the design doc and the running artifacts, so design and implementation
are traceably the same thing.

**Evidence:** `docs/superpowers/specs/2026-08-08-fedramp-high-hello-world-design.md:36-74`, `app/main.go:39-51`

---

#### SA-21 — Developer Screening

**Status:** Inherited
**Responsible role:** Organization

Screening developers and contractor personnel who build or maintain the
system (background checks, suitability determinations) is a personnel-
security function administered by an organization's HR and security
office, entirely outside a source code repository's purview. SA-21 is
Inherited from the organization's personnel security program; this
demonstration project has no employment records to cite.

**Evidence:** N/A — inherited/not applicable

---

#### SA-22 — Unsupported System Components

**Status:** Implemented
**Responsible role:** Customer (this repository)

`govulncheck` scans against the currently supported Go standard library
on every CI run, and `go.mod` pins to Go 1.24, an actively supported
toolchain release — so an end-of-life stdlib or toolchain would surface
immediately as scan findings or a stale pin. The zero-third-party-
dependency posture also means there is no vendored or abandoned
dependency that could silently age out of support.

**Evidence:** `app/go.mod:3` (go 1.24), `.github/workflows/ci.yml:36-39` (govulncheck)

---

#### SC-1 — Policy and Procedures

**Status:** Inherited
**Responsible role:** Organization

System and communications protection policy — who owns SC-family
requirements, how exceptions are approved, review cadence — is an
organizational governance document produced independently of any single
system's codebase. This repository implements the technical controls
that policy would mandate (see SC-7, SC-8, SC-13 below) but does not
itself constitute the policy; SC-1 is Inherited from the organization's
documented security policy set.

**Evidence:** N/A — inherited/not applicable

---

#### SC-2 — Application Partitioning

**Status:** Not Applicable
**Responsible role:** Not Applicable

This control separates user-facing functionality from system-management/
administrative functionality within an application. This service exposes
exactly three unauthenticated, non-administrative routes (`/`,
`/healthz`, `/readyz`) and has no administrative interface, configuration
endpoint, or management plane co-located with them — there is no user/
administrative distinction to partition. Cluster and platform
administration happens entirely through the Kubernetes control plane, a
wholly separate system inherited from the CSP.

**Evidence:** N/A — inherited/not applicable

---

#### SC-4 — Information in Shared System Resources

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / CSP

At the application level, each request is handled statelessly with no
session cache, no shared buffer, and no data retained between requests
that could leak to a subsequent, different caller — a fresh status
recorder is allocated per request. At the platform level, preventing
cross-tenant/cross-pod memory or storage bleed-through is a container-
runtime and kernel isolation guarantee, Inherited from the CSP/node
layer.

**Evidence:** `app/main.go:140-144` (per-request statusRecorder, no shared state)

---

#### SC-5 — Denial of Service Protection

**Status:** Implemented
**Responsible role:** Customer (this repository)

Slowloris-style resource exhaustion is mitigated at the server with
explicit header/read/write/idle timeouts, so no connection can hold a
worker indefinitely. At the platform level, the HorizontalPodAutoscaler
scales 2-5 replicas on 70% CPU utilization to absorb load spikes, the
PodDisruptionBudget keeps capacity available during voluntary
disruptions, and the namespace ResourceQuota/LimitRange cap total
resource consumption so one workload cannot starve the namespace.

**Evidence:** `app/main.go:25-28` (timeout consts), `app/main.go:44-47` (applied to http.Server), `k8s/hpa.yaml:11-19`, `k8s/resourcequota.yaml:1-12`

---

#### SC-7 — Boundary Protection

**Status:** Implemented
**Responsible role:** Customer (this repository)

Three NetworkPolicies enforce a default-deny boundary around the
workload: all ingress and egress is denied by default, an explicit allow
rule permits inbound TCP 8443 only, and a second explicit allow rule
permits outbound DNS (53/udp+tcp) to the `kube-system` namespace only —
nothing else may leave the pod. This is a positive-allowlist boundary,
not a blocklist.

**Evidence:** `k8s/networkpolicy.yaml:1-8` (default-deny-all), `k8s/networkpolicy.yaml:10-23` (allow-https-ingress), `k8s/networkpolicy.yaml:25-45` (allow-dns-egress)

---

#### SC-8 — Transmission Confidentiality and Integrity

**Status:** Implemented
**Responsible role:** Customer (this repository)

The server listens exclusively over TLS (`ListenAndServeTLS`) with a
minimum negotiated version of TLS 1.2 — there is no plaintext HTTP
listener anywhere in the production configuration, so every byte in
transit is encrypted and integrity-protected by construction, not by an
add-on proxy.

**Evidence:** `app/main.go:48-50` (tls.Config MinVersion), `app/main.go:58` (ListenAndServeTLS)

---

#### SC-10 — Network Disconnect

**Status:** Implemented
**Responsible role:** Customer (this repository)

`IdleTimeout` closes keep-alive connections that go quiet for more than
60 seconds, and `ReadTimeout`/`WriteTimeout` bound how long any single
connection may occupy a server slot, ensuring idle or stalled sessions
are terminated rather than held open indefinitely.

**Evidence:** `app/main.go:26-28` (readTimeout, writeTimeout, idleTimeout consts), `app/main.go:45-47` (applied to http.Server)

---

#### SC-12 — Cryptographic Key Establishment and Management

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / Organization

The TLS private key is never baked into the image or checked into the
repo — it's delivered exclusively via a Kubernetes Secret volume, mounted
read-only with restrictive file mode 0440. What this repo does not
implement is the key's actual lifecycle: issuance, rotation, and
revocation are handled by an external PKI/cert-manager process or the
CSP's certificate service, Inherited.

**Evidence:** `k8s/deployment.yaml:75-78` (read-only tls mount), `k8s/deployment.yaml:81-85` (secret volume, mode 0440)

---

#### SC-13 — Cryptographic Protection

**Status:** Implemented
**Responsible role:** Customer (this repository)

The container image is built with `GOFIPS140=latest`, enabling Go's
native FIPS 140-3 cryptographic module (available since Go 1.24) for all
TLS operations. `go.mod` additionally sets `godebug fips140=on` so the
built binary defaults to FIPS mode regardless of runtime environment
variables.

**Evidence:** `Dockerfile:6` (GOFIPS140=latest), `app/go.mod:5` (godebug fips140=on), `app/main.go:48-50` (tls.Config MinVersion TLS 1.2)

---

#### SC-15 — Collaborative Computing Devices

**Status:** Not Applicable
**Responsible role:** Not Applicable

Collaborative computing devices — networked cameras, microphones, remote
desktop/screen-sharing capabilities — have no application here: this is a
stateless HTTP service with three GET routes and a hardcoded text
response. There is no camera, microphone, or remote-presence feature
anywhere in this codebase for a policy governing their use to apply to,
so the control's subject matter simply doesn't exist in this system.

**Evidence:** N/A — inherited/not applicable

---

#### SC-17 — Public Key Infrastructure Certificates

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / Organization

The deployment consumes a TLS certificate delivered as a mounted
Kubernetes Secret, read-only, at a fixed path — the runtime consumption
side is implemented. Issuance from an approved CA and the surrounding PKI
trust chain is an organizational/CSP-provided service, not code in this
repository, and is Inherited.

**Evidence:** `k8s/deployment.yaml:75-78,81-85` (tls Secret mount)

---

#### SC-18 — Mobile Code

**Status:** Not Applicable
**Responsible role:** Not Applicable

The only content this service ever returns to a client is a hardcoded
plaintext string (`"Hello, World!\n"`) with a `text/plain` content type —
no JavaScript, applets, ActiveX, or any other executable/mobile code is
ever generated, templated, or transmitted, so there is nothing for this
control to govern.

**Evidence:** `app/main.go:81-85` (helloHandler, static plaintext body)

---

#### SC-20 — Secure Name/Address Resolution Service (Authoritative Source)

**Status:** Not Applicable
**Responsible role:** Not Applicable

Providing authoritative DNS service means running the system of record
that answers queries for a domain's records — an entirely different
function from what this service does. This system is an HTTP application
that itself resolves names as a client (via the cluster resolver, see
SC-21) but never acts as an authoritative name server for any zone; there
is no DNS server role in this codebase for SC-20 to govern.

**Evidence:** N/A — inherited/not applicable

---

#### SC-21 — Secure Name/Address Resolution Service (Recursive/Caching Resolver)

**Status:** Inherited
**Responsible role:** CSP / cluster platform

This pod's outbound DNS lookups (if any) resolve against the cluster's
CoreDNS/kube-dns resolver in `kube-system`, reachable only via the
explicit `allow-dns-egress` NetworkPolicy — but the resolver's own
validation and caching behavior is cluster infrastructure, Inherited from
the CSP/cluster layer, not code this repository builds.

**Evidence:** N/A — inherited/not applicable

---

#### SC-22 — Architecture and Provisioning for Name/Address Resolution Service

**Status:** Inherited
**Responsible role:** CSP / cluster platform

The redundancy, fault-tolerance, and role separation of the DNS
resolution architecture (CoreDNS deployment topology, its own HA posture)
belongs entirely to the cluster/CSP layer and is Inherited — this
repository only declares, via NetworkPolicy, that its pod is permitted to
reach it.

**Evidence:** N/A — inherited/not applicable

---

#### SC-23 — Session Authenticity

**Status:** Not Applicable
**Responsible role:** Not Applicable

The service is unauthenticated and stateless: it issues no cookies,
session tokens, or any other session-identifying artifact, so there is no
application-level session whose authenticity could be forged or
hijacked. Per-connection transport authenticity is provided by TLS and
addressed under SC-8/SC-13, not as a distinct session mechanism here.

**Evidence:** N/A — inherited/not applicable

---

#### SC-28 — Protection of Information at Rest

**Status:** Not Applicable
**Responsible role:** Not Applicable

The application holds no data at rest: it has no database, no persistent
volume, and never writes application data to disk. The container's root
filesystem is mounted read-only, and the single writable mount (`/tmp`, a
size-capped `emptyDir`) exists only to satisfy the read-only-rootfs
requirement and is never written to by application code — there is no
PII/CUI or any other data-at-rest to protect.

**Evidence:** `k8s/deployment.yaml:79-80,86-88` (tmp emptyDir, unused by app code), `k8s/deployment.yaml:44` (readOnlyRootFilesystem: true)

---

#### SC-39 — Process Isolation

**Status:** Implemented
**Responsible role:** Customer (this repository)

Each container runs as a dedicated non-root UID/GID (65532), with all
Linux capabilities dropped, privilege escalation disabled, and the
`RuntimeDefault` seccomp profile applied — collectively removing the
kernel primitives a process would need to escape its own execution
context or interfere with sibling processes on the node.

**Evidence:** `k8s/deployment.yaml:21-27` (pod securityContext), `k8s/deployment.yaml:42-46` (container securityContext)

---

#### SI-1 — Policy and Procedures

**Status:** Inherited
**Responsible role:** Organization

System and information integrity policy — who owns SI-family
requirements, flaw-remediation timelines, and malicious-code-response
procedures at the organizational level — is governance produced
independently of this codebase. This repository implements the technical
controls that such a policy would require (see SI-2, SI-6, SI-7, SI-11
below); the policy document itself is Inherited from the organization's
documented security policy set.

**Evidence:** N/A — inherited/not applicable

---

#### SI-2 — Flaw Remediation

**Status:** Implemented
**Responsible role:** Customer (this repository)

`govulncheck` and `trivy` run on every push and pull request, so newly
disclosed vulnerabilities in the Go standard library or the container's
OS layer are surfaced on the very next CI run against unchanged code, not
only when a developer happens to touch that file. `trivy` additionally
fails the build on HIGH/CRITICAL findings, forcing remediation before
merge rather than deferring it to a backlog.

**Evidence:** `.github/workflows/ci.yml:36-49` (govulncheck, trivy)

---

#### SI-3 — Malicious Code Protection

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / CSP

Host/node-level anti-malware scanning is Inherited from the CSP's compute
layer. This repository directly shrinks what that protection would ever
need to catch: the final image is `distroless` with no shell, no package
manager, and no interpreter, so even successfully injected script content
has no runtime to execute in — malicious code has nowhere to run inside
the container itself.

**Evidence:** `Dockerfile:9-13` (distroless nonroot final stage, no shell/package manager)

---

#### SI-4 — Information System Monitoring

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / CSP

Every request emits one structured JSON log line — timestamp, request ID,
method, path, status, duration, remote address, user agent — to stdout,
giving a machine-parseable audit trail for every single HTTP interaction.
What's Inherited is the downstream half: shipping that stdout stream into
a SIEM/log-aggregation pipeline and alerting on it is a cluster-level/
organizational capability this repo does not itself operate.

**Evidence:** `app/main.go:140-160` (withAccessLog), `app/main.go:119-128` (accessLogEntry fields)

---

#### SI-5 — Security Alerts, Advisories, and Directives

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / Organization

`govulncheck` and `trivy` consume continuously-updated vulnerability
advisory databases automatically on every CI run, so new advisories are
technically ingested without manual effort. The organizational half —
subscribing to vendor/agency directives, triaging advisories outside what
automated scanners cover, and directing time-bound remediation — is
Inherited, not code in this repo.

**Evidence:** `.github/workflows/ci.yml:36-49` (govulncheck, trivy)

---

#### SI-6 — Security and Privacy Function Verification

**Status:** Implemented
**Responsible role:** Customer (this repository)

Automated tests assert that every security-relevant function actually
works: one test confirms all five security headers are present on a
response, another confirms a handler panic is recovered into a bare 500
with the panic detail never reaching the response body. Both run under
`go test` in CI on every push/PR, so a regression in either function
fails the build.

**Evidence:** `app/main_test.go:62-78` (TestSecurityHeadersPresent), `app/main_test.go:80-94` (TestPanicRecoveryReturns500WithoutLeakingDetail), `.github/workflows/ci.yml:27-29`

---

#### SI-7 — Software, Firmware, and Information Integrity

**Status:** Implemented
**Responsible role:** Customer (this repository)

Every image built from a push to `main` is signed with `cosign` using
keyless, OIDC-based sigstore signing — no long-lived private signing key
exists to be stolen. Consumers can verify the signature against the
transparency log before deploying, detecting any tampering between build
and deployment.

**Evidence:** `.github/workflows/ci.yml:89-98` (cosign install and sign steps)

---

#### SI-8 — Spam Protection

**Status:** Not Applicable
**Responsible role:** Not Applicable

Spam protection mechanisms filter unsolicited bulk content arriving over
email or similar messaging channels. This service has no email server,
message queue, chat integration, or any other channel through which spam
could arrive — its entire external interface is three read-only HTTPS GET
endpoints returning fixed content — so there is no inbound content
channel for a spam filter to protect.

**Evidence:** N/A — inherited/not applicable

---

#### SI-10 — Information Input Validation

**Status:** Not Applicable
**Responsible role:** Not Applicable

No handler in this service parses any client-supplied input: there are no
query parameters read, no request bodies read, no path parameters beyond
the fixed route strings, and no templating of any user-controlled value.
`helloHandler`, `healthzHandler`, and `readyzHandler` write only fixed,
hardcoded output regardless of what the client sends — there is no input
to validate because none is ever consumed.

**Evidence:** `app/main.go:81-93` (helloHandler, healthzHandler, readyzHandler — no request parsing)

---

#### SI-11 — Error Handling

**Status:** Implemented
**Responsible role:** Customer (this repository)

`withRecovery` catches any panic from a handler, logs the event
server-side with the request path, and returns a bare `500 Internal
Server Error` with no response body — no stack trace, panic message, or
internal detail is ever exposed to the client. A dedicated test panics
with a string containing "internal secret detail" and asserts the
response body never contains it.

**Evidence:** `app/main.go:107-117` (withRecovery), `app/main_test.go:80-94` (verifies no leaked detail)

---

#### SI-12 — Information Management and Retention

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / Organization

The application's own log schema is designed to never contain PII/CUI —
every field (timestamp, request ID, method, path, status, duration,
remote address, user agent) is operational metadata, so there is nothing
sensitive to over-retain by design. The retention schedule and
disposition process for wherever those logs land downstream is an
organizational records-management function, Inherited.

**Evidence:** `app/main.go:119-128` (accessLogEntry — no sensitive fields)

---

#### SI-16 — Memory Protection

**Status:** Implemented
**Responsible role:** Customer (this repository)

The binary is pure Go compiled with `CGO_ENABLED=0`, so it has no C code
and none of C's manual-memory-management vulnerability classes (buffer
overflows, use-after-free) are reachable — Go's runtime is bounds-checked
and garbage-collected. This is reinforced operationally by fixed
container memory requests/limits that bound the process's address space
and by the dropped-capabilities/no-privilege-escalation container
securityContext.

**Evidence:** `Dockerfile:6` (CGO_ENABLED=0), `k8s/deployment.yaml:47-53` (resource requests/limits), `k8s/deployment.yaml:42-46` (securityContext)

---

#### SR-1 — Policy and Procedures

**Status:** Inherited
**Responsible role:** Organization

Supply chain risk management policy and procedures — who owns SR-family
requirements, how supplier risk is escalated, review cadence for the
SCRM plan — are organizational governance documents produced
independently of this codebase. The technical SCRM controls such a
policy would mandate (SBOM generation, dependency minimization, image
signing) are implemented directly in this repo and evidenced under SR-3,
SR-4, and SR-11 below; the policy document itself is Inherited from the
organization.

**Evidence:** N/A — inherited/not applicable

---

#### SR-2 — Supply Chain Risk Management Plan

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / Organization

The concrete technical controls a SCRM plan would mandate are already
implemented here: zero third-party dependencies to minimize the
dependency attack surface, an SBOM generated on every build, and
continuous scanning of every component that does exist. The formal SCRM
plan document itself — governance, roles, escalation paths — is an
organizational artifact, Inherited.

**Evidence:** `app/go.mod:1-5` (no third-party dependencies), `.github/workflows/ci.yml:51-61` (SBOM generation)

---

#### SR-3 — Supply Chain Controls and Processes

**Status:** Implemented
**Responsible role:** Customer (this repository)

`go.mod` declares no third-party dependencies at all — the entire
application is Go standard library plus the Go/distroless toolchain,
which collapses the supply chain to just two pinned, well-known upstream
sources (the Go toolchain and the distroless base image) rather than a
sprawling transitive dependency tree.

**Evidence:** `app/go.mod:1-5` (empty require list), `Dockerfile:2,9` (pinned golang:1.24 and distroless-debian12:nonroot base images)

---

#### SR-4 — Provenance

**Status:** Implemented
**Responsible role:** Customer (this repository)

Every image build in CI generates an SPDX-format Software Bill of
Materials enumerating every component in the final image, uploaded as a
build artifact alongside the image itself, giving downstream consumers a
verifiable record of exactly what's inside.

**Evidence:** `.github/workflows/ci.yml:51-61` (SBOM generation and upload steps)

---

#### SR-5 — Acquisition Strategies, Tools, and Methods

**Status:** Inherited
**Responsible role:** Organization

Selecting acquisition strategies and contract vehicles that account for
supply chain risk — e.g. requiring authorized suppliers, restricting
sourcing to vetted registries — is a procurement-strategy decision made
by an organization's acquisition office before any code is written. This
reference system involved no external vendor acquisition transaction to
evidence; SR-5 is Inherited from the organization's acquisition program.

**Evidence:** N/A — inherited/not applicable

---

#### SR-6 — Supplier Assessments and Reviews

**Status:** Inherited
**Responsible role:** Organization

Formally assessing and periodically re-reviewing the security posture,
stability, and risk profile of key suppliers (here: the Go project, the
distroless/debian maintainers, GitHub/ghcr, sigstore) is an organizational
vendor-management function conducted outside any single codebase. This
repo consumes those suppliers' outputs but doesn't perform or evidence
the assessment itself; SR-6 is Inherited from the organization's
supplier-review program.

**Evidence:** N/A — inherited/not applicable

---

#### SR-8 — Notification Agreements

**Status:** Inherited
**Responsible role:** Organization

Notification agreements — contract clauses obligating a supplier to
alert the organization promptly if their own supply chain is compromised
— are negotiated at the procurement/contract level between the
organization and each vendor. No such contract exists for this
demonstration project's public open-source dependencies (the Go
toolchain, distroless images), so SR-8 is Inherited from the
organization's supplier-agreement process rather than evidenced in this
repo.

**Evidence:** N/A — inherited/not applicable

---

#### SR-9 — Tamper Resistance and Detection

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / Organization

`cosign` signing plus the generated SBOM give a verifiable, tamper-
evident chain from source to built image: any modification after signing
invalidates the signature. What this repository does not implement is
enforcement — there is no admission-controller policy in the k8s
manifests that rejects an unsigned or signature-mismatched image at
deploy time; that policy enforcement is a cluster/organizational
responsibility that would need to be added for the signature to actually
gate deployment, not just be available for audit.

**Evidence:** `.github/workflows/ci.yml:91-98` (cosign sign step), `.github/workflows/ci.yml:51-61` (SBOM as tamper-evidence baseline)

---

#### SR-10 — Inspection of Systems or Components

**Status:** Implemented
**Responsible role:** Customer (this repository)

Every built artifact is inspected before it can be distributed: `gosec`
inspects the source, `govulncheck` inspects the dependency/stdlib
surface, and `trivy` inspects the assembled container image — three
independent inspection passes on every single push and pull request, not
a periodic or sampled check.

**Evidence:** `.github/workflows/ci.yml:31-49` (gosec, govulncheck, trivy)

---

#### SR-11 — Component Authenticity

**Status:** Implemented
**Responsible role:** Customer (this repository)

The SBOM provides a verifiable enumeration of every component's identity
and version in the final image, and the `cosign` signature lets a
consumer cryptographically verify that the image they received is the
exact one this pipeline built — together they let a deployer confirm
both what's inside the image and that it's authentic, unmodified output
of this repo's build.

**Evidence:** `.github/workflows/ci.yml:51-61` (SBOM), `.github/workflows/ci.yml:91-98` (cosign sign)

---

#### SR-12 — Component Disposal

**Status:** Inherited
**Responsible role:** CSP

Secure disposal and sanitization of storage media at end-of-life —
degaussing or destroying disks that once held the system's data — is a
hardware and data-center function performed by whoever operates the
physical infrastructure underneath the Kubernetes cluster. This reference
system stores no data at rest of its own (see SC-28) and owns no physical
media; SR-12 is Inherited entirely from the CSP's data-center operations.

**Evidence:** N/A — inherited/not applicable
