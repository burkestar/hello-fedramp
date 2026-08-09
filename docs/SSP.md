# System Security Plan: hello-fedramp

**System Name:** hello-fedramp
**System Type:** Minor Application (single containerized microservice)
**Security Impact Level:** HIGH (FedRAMP High baseline, NIST SP 800-53 Rev 5)
**Document Date:** 2026-08-08

hello-fedramp is a minimal, dependency-free "Hello, World!" HTTPS
microservice, written in Go and deployed to Kubernetes, built as a
reference/demonstration of how a small containerized workload maps onto the
FedRAMP High control baseline. It serves exactly three unauthenticated
routes (`/`, `/healthz`, `/readyz`) and holds no persistent state, no user
accounts, and no PII/CUI.

> ## Scope and Honesty Caveat — read this before anything else
>
> **This document is a reference/demonstration artifact, not a real ATO
> package.** A genuine FedRAMP High authorization requires an independent
> 3PAO assessment, an actual accountable organization with real,
> auditable policies, a live POA&M process, continuous monitoring
> infrastructure, and an OSCAL-formatted submission to the FedRAMP PMO.
> None of that exists here — there is no organization behind this
> repository, no signed Authorization to Operate, and no assessor who has
> reviewed these claims.
>
> **Org-level and physical/environmental controls are attributed as
> Inherited** from a generic, unnamed "FedRAMP High-authorized IaaS" (e.g.
> AWS GovCloud, Azure Government) per the standard shared-responsibility
> model. No specific vendor is named, contracted with, or verified — this
> is a structural placeholder for where that responsibility would sit in
> a real deployment.
>
> **This document addresses base controls** (e.g. `AC-2`, `SC-8`) from the
> FedRAMP High baseline. Control enhancements required at High (e.g.
> `AC-2(1)`) are folded into the base control's narrative rather than
> itemized as separate rows, specifically to avoid citing exact
> enhancement numbers from memory in a document positioned as
> evidence-backed. A real FedRAMP submission requires the complete
> control-and-enhancement matrix in OSCAL format, which this document does
> not attempt to reproduce.
>
> **FIPS 199 categorization is deliberately mismatched to the exercise.**
> This system genuinely processes no PII/CUI and would categorize
> Confidentiality Low / Integrity Low / Availability Low in a real
> assessment. It is run through the FedRAMP **High** baseline anyway
> because that was the explicit scope of this exercise, not because a
> real categorization exercise concluded High impact. See the FIPS 199
> section below.

## FIPS 199 Categorization

| Objective | Actual System Impact | Baseline Applied |
|---|---|---|
| Confidentiality | Low — no PII/CUI is processed, stored, or transmitted; the only content served is a static, intentionally public string | High (per exercise scope) |
| Integrity | Low — a defaced or corrupted response has no downstream data-integrity consequence for any other system | High (per exercise scope) |
| Availability | Low — the service has no mission dependency; an outage inconveniences nobody beyond a demo | High (per exercise scope) |

The system is deliberately assessed against the **High** baseline despite
its real-world Low/Low/Low profile, per this exercise's explicit scope
(see `docs/superpowers/specs/2026-08-08-fedramp-high-hello-world-design.md`).
This is the correct, honest categorization; running a Low-impact system
through the High baseline produces a large fraction of Not
Applicable/Inherited findings below, which is expected and appropriate
rather than a gap.

## Authorization Boundary

**In scope** (this repository's authorization boundary):
- The Go application source (`app/`)
- The container image definition (`Dockerfile`)
- The Kubernetes namespace and workload manifests (`k8s/`)
- The CI/CD pipeline that builds, tests, scans, and signs the artifact
  (`.github/workflows/ci.yml`)
- This document and its supporting design record

**Out of scope** (inherited from the underlying platform, not evidenced by
this repository):
- The Kubernetes control plane and node operating systems
- The underlying IaaS compute, storage, and network fabric
- Physical data center facilities
- Organizational programs (HR, training, personnel security, incident
  response staffing, formal risk management, procurement)

## Shared Responsibility Model

| Layer | Responsible Party | Examples |
|---|---|---|
| Physical / environmental | Cloud Service Provider | Data center access, power, fire suppression, HVAC |
| Compute / network fabric | Cloud Service Provider | Hypervisor, physical network, host OS patching |
| Kubernetes control plane | Cloud Service Provider or cluster operator | API server, etcd, scheduler, node provisioning — not this repository |
| Container / application layer | **Customer — this repository** | Application code, container image, workload manifests, CI/CD pipeline |
| Organizational programs | Customer organization | HR/personnel security, security awareness training, formal risk management, incident response staffing, procurement/acquisition policy |

This repository's evidence covers the container/application layer only.
Every control below is scored against that boundary: **Implemented** means
this repository directly implements it; **Inherited** means it is provided
by the assumed CSP or an organizational program outside this codebase;
**Not Applicable** means the control's subject matter does not exist in
this system; **Hybrid** means responsibility is split between this
repository and the inherited platform/organization.

## Methodology

**Status taxonomy:**

- **Implemented** — this repository directly implements the control.
  Cited with a `file:line` reference to the actual code or manifest.
- **Inherited** — provided by the assumed underlying FedRAMP High IaaS, or
  by an organizational program that isn't code in this repository. No file
  citation; the narrative states what's inherited and from which layer.
- **Not Applicable** — the control's subject matter doesn't exist in this
  system (e.g. no user accounts exist, so account-management controls
  don't apply). Each Not Applicable finding states concretely *why*, not
  just "N/A".
- **Hybrid** — responsibility is split between this repository and the
  inherited platform/organization; the narrative describes both halves.

**Control enhancements:** FedRAMP High-baseline enhancements for each base
control are folded into that control's narrative rather than itemized as
separately numbered rows (e.g. `AC-2(1)`). This avoids citing exact
enhancement numbers from memory in a document positioned as evidence, at
the cost of not being a literal 1:1 mapping to the full ~421-item FedRAMP
High control-and-enhancement baseline. A real FedRAMP submission requires
the complete OSCAL-formatted matrix.

**Evidence citations** point to `file:line` or `file:line-range` in this
repository as it exists at the time of writing. Line numbers can drift as
the codebase changes; treat citations as pointers to search for, not
permanently fixed coordinates.

## Control Implementation Summary

216 controls are addressed below, grouped by family. This set is the
FedRAMP High baseline's base controls (NIST SP 800-53 Rev 5) **plus** the
16 organization-wide PM (Program Management) controls, which FedRAMP
explicitly does not assign to any impact-level baseline — PM is an
agency-level responsibility, included here anyway for completeness rather
than because it's part of the High baseline proper. Family membership for
the remaining 19 families was determined from general knowledge of NIST SP
800-53 Rev 5 rather than a line-by-line diff against FedRAMP's published
baseline spreadsheet; a real submission must be checked against that
authoritative source, since individual control-to-baseline assignments
(particularly enhancement-only or privacy-baseline items) can differ from
what's reproduced here.

| Family | Implemented | Inherited | Not Applicable | Hybrid | Total |
|---|---|---|---|---|---|
| AC — Access Control | 4 | 2 | 15 | 0 | 21 |
| AT — Awareness and Training | 0 | 5 | 0 | 0 | 5 |
| AU — Audit and Accountability | 4 | 2 | 3 | 6 | 15 |
| CA — Assessment, Authorization, and Monitoring | 0 | 4 | 2 | 2 | 8 |
| CM — Configuration Management | 9 | 0 | 1 | 4 | 14 |
| CP — Contingency Planning | 0 | 8 | 0 | 2 | 10 |
| IA — Identification and Authentication | 1 | 1 | 9 | 0 | 11 |
| IR — Incident Response | 0 | 5 | 0 | 4 | 9 |
| MA — Maintenance | 0 | 4 | 0 | 2 | 6 |
| MP — Media Protection | 0 | 2 | 5 | 0 | 7 |
| PE — Physical and Environmental Protection | 0 | 18 | 0 | 0 | 18 |
| PL — Planning | 4 | 0 | 1 | 1 | 6 |
| PM — Program Management | 0 | 16 | 0 | 0 | 16 |
| PS — Personnel Security | 0 | 9 | 0 | 0 | 9 |
| RA — Risk Assessment | 2 | 1 | 1 | 2 | 6 |
| SA — System and Services Acquisition | 8 | 5 | 0 | 1 | 14 |
| SC — System and Communications Protection | 6 | 3 | 6 | 3 | 18 |
| SI — System and Information Integrity | 5 | 1 | 2 | 4 | 12 |
| SR — Supply Chain Risk Management | 4 | 5 | 0 | 2 | 11 |
| **Total** | **47** | **91** | **45** | **33** | **216** |

Reading this table: 91 Inherited findings (42%) and 45 Not Applicable
findings (21%) are the expected shape for a stateless, unauthenticated,
data-free microservice run through the High baseline — most of the High
baseline's weight is organizational and physical controls that a single
container image cannot and should not attempt to implement in code. The 47
Implemented and 33 Hybrid findings (37% combined) are concentrated in the
families a workload like this can actually control: CM, SC, SI, SA, SR, and
the technical half of AU/CA/IR.

## Detailed Control Implementation

### Access Control, Awareness & Training, Audit & Accountability, Assessment Authorization & Monitoring (AC, AT, AU, CA)

#### AC-1 — Policy and Procedures

**Status:** Inherited
**Responsible role:** Organization (customer's access control policy program)

Documented access-control policy and procedures — who defines account types,
approves exceptions, and reviews the policy on a cadence — are
organization-wide governance artifacts, not something a single stateless
microservice repository implements in code. This system's actual access
posture (public, unauthenticated, read-only, formally justified under AC-22
below) is downstream of that inherited policy's least-access determination
for a demo workload with no sensitive data. The policy document, its
dissemination, and its periodic review live in the customer organization's
security program, outside this repository's authorization boundary.

**Evidence:** N/A — inherited.

#### AC-2 — Account Management

**Status:** Not Applicable
**Responsible role:** Not Applicable

This system has no user account model of any kind — no registration,
login, account types, group membership, or account review/disable
workflow. The three routes it exposes (`GET /`, `GET /healthz`,
`GET /readyz`) return identical, static, unauthenticated content to every
caller. There is no identity store, session table, or credential of any
kind for the application to manage, and the container itself runs as a
fixed, non-interactive service account rather than a human-usable login.
Account management as a control subject matter simply does not exist in
this system.

**Evidence:** N/A — not applicable.

#### AC-3 — Access Enforcement

**Status:** Not Applicable
**Responsible role:** Not Applicable

Access enforcement presumes an authorization model that decides whether a
given subject may perform a given action on a given object. This system
has no such model: every caller who can reach the service over the
network receives the same response from the same three routes, by design
(see AC-22). There are no differentiated permissions, roles, or
object-level authorization checks anywhere in `app/main.go` for this
control to enforce. Network-layer restriction on *who can reach the
service at all* is separately addressed under AC-4/AC-6, not AC-3.

**Evidence:** N/A — not applicable.

#### AC-4 — Information Flow Enforcement

**Status:** Implemented
**Responsible role:** Customer (this repository)

Kubernetes `NetworkPolicy` resources enforce default-deny on all ingress
and egress in the namespace, then explicitly allow only two flows:
TCP/8443 ingress to the application pods, and UDP/TCP 53 egress to the
`kube-system` namespace for DNS resolution. No other information flow into
or out of the pod is permitted at the network layer, which is a direct
technical enforcement of approved flow-control policy between this
workload and everything else in the cluster.

**Evidence:** `k8s/networkpolicy.yaml:1-8` (default-deny-all), `k8s/networkpolicy.yaml:10-23` (allow-https-ingress), `k8s/networkpolicy.yaml:25-44` (allow-dns-egress)

#### AC-5 — Separation of Duties

**Status:** Not Applicable
**Responsible role:** Not Applicable

Separation of duties addresses conflicting responsibilities held by a
single individual (e.g., the same person coding, approving, and deploying
without independent check) within an organizational process. This
repository's assignment covers the technical system itself, not the
organization's development governance; no in-code mechanism could
implement duty separation because the system has no multi-role account
model to separate in the first place. Any duty separation in the software
delivery lifecycle (code review gates, deploy approvals) is a property of
the customer organization's repository/process configuration, not this
codebase.

**Evidence:** N/A — not applicable.

#### AC-6 — Least Privilege

**Status:** Implemented
**Responsible role:** Customer (this repository)

Pods run as a dedicated non-root UID/GID (65532) with a fixed group, the
container drops all Linux capabilities, `allowPrivilegeEscalation` is
disabled, the root filesystem is read-only, and the dedicated
ServiceAccount does not auto-mount its token since the application makes
no Kubernetes API calls. Combined with the namespace's `restricted` Pod
Security Admission label, the workload has the minimum OS- and
cluster-level privilege necessary to serve HTTP responses and nothing
more.

**Evidence:** `k8s/deployment.yaml:22-28` (pod securityContext), `k8s/deployment.yaml:43-47` (container securityContext), `k8s/serviceaccount.yaml:6` (automountServiceAccountToken: false), `k8s/namespace.yaml:5-8` (Pod Security Admission restricted)

#### AC-7 — Unsuccessful Logon Attempts

**Status:** Not Applicable
**Responsible role:** Not Applicable

This control governs locking out, delaying, or limiting further logon
attempts after a defined number of consecutive failed authentication
attempts on an account. The system has no logon mechanism whatsoever — no
password, API key, token, or credential is ever presented to it, checked,
or rejected by any code path in `app/main.go`. With no authentication
attempt possible, there is no failed attempt to count, no threshold to
configure, and no lockout state to manage.

**Evidence:** N/A — not applicable.

#### AC-8 — System Use Notification

**Status:** Not Applicable
**Responsible role:** Not Applicable

System use notification requires displaying a banner
(consent-to-monitoring, acceptable-use warning, or privacy notice) before
granting access to an interactive session, and requiring acknowledgment
before proceeding. This system has no interactive login session and no
session-establishment step of any kind — every request to `GET /`
independently returns the same static "Hello, World!" text with no
handshake, cookie, or state carried between requests. Because the
request/response cycle is atomic and stateless, there is no point in the
lifecycle at which a use-notification banner could be interposed or
acknowledged.

**Evidence:** N/A — not applicable.

#### AC-10 — Concurrent Session Control

**Status:** Not Applicable
**Responsible role:** Not Applicable

Concurrent session control limits how many simultaneous sessions a single
account may hold open at once, which presumes both an account concept and
a session concept. This system has neither: there is no login, no
account, and no server-side session table associating any request with a
persistent identity — `app/main.go` contains no session store, cookie, or
token issuance of any kind. Each HTTP request is independently handled as
anonymous and forgotten immediately after the response is written, so
there is nothing to count or cap per account.

**Evidence:** N/A — not applicable.

#### AC-11 — Device Lock

**Status:** Not Applicable
**Responsible role:** Not Applicable

Device lock — automatically locking a screen or interactive session after
a period of inactivity and requiring re-authentication to resume —
applies to end-user devices or interactive terminal/desktop sessions.
This system is a headless backend microservice running in a container
with no user-facing device, desktop environment, GUI, or interactive
terminal session of its own; the distroless base image used in the
Dockerfile does not even include a shell. The concept of locking a device
or session has no attachment point in a stateless HTTPS request handler.

**Evidence:** N/A — not applicable.

#### AC-12 — Session Termination

**Status:** Not Applicable
**Responsible role:** Not Applicable

Session termination covers automatically ending a user's authenticated
session after a defined condition — logout, a period of inactivity, or a
maximum session duration. No authenticated user session exists anywhere
in this system for such a condition to terminate; every request is
handled independently with no persistent identity carried across
requests. The server does enforce transport-level idle/read/write
timeouts on HTTP connections (`readTimeout`, `writeTimeout`,
`idleTimeout`), but that is a distinct resource-exhaustion protection, not
the termination of an identity-bound session this control concerns.

**Evidence:** N/A — not applicable.

#### AC-14 — Permitted Actions Without Identification or Authentication

**Status:** Implemented
**Responsible role:** Customer (this repository)

The system's entire route table is intentionally the "permitted without
authentication" set: `GET /` (static greeting), `GET /healthz`
(liveness), and `GET /readyz` (readiness). `newMux` registers exactly
these three routes and nothing else — no admin, data, or state-changing
endpoint exists behind, or without, authentication. This document
satisfies the control's requirement to identify which user actions may be
performed without identification/authentication, with the supporting
rationale (public demo content, no CUI/PII) captured under AC-22 below.

**Evidence:** `app/main.go:73-79` (newMux — complete route table, no auth middleware present)

#### AC-17 — Remote Access

**Status:** Inherited
**Responsible role:** Cloud Service Provider (IaaS control plane) / Organization (CI/CD tooling)

This repository implements no remote-administration channel of its own —
no SSH server, no admin API, no bastion. Operators reach the running
system only through the assumed CSP's Kubernetes control-plane API
(`kubectl`) and through the customer organization's CI/CD pipeline
(GitHub Actions), both of which are inherited platform capabilities with
their own remote-access controls (authenticated API server, short-lived
CI credentials) outside this codebase.

**Evidence:** N/A — inherited.

#### AC-18 — Wireless Access

**Status:** Not Applicable
**Responsible role:** Not Applicable

Wireless access control governs authorizing and monitoring connections
made over wireless networking technologies (Wi-Fi, Bluetooth, cellular
data links) into a system. This service is a containerized workload
running entirely on cloud IaaS compute reached over standard
wired/virtualized cloud networking — there is no wireless network
interface, radio, or wireless access point anywhere in this repository's
architecture, deployment manifests, or application code for a wireless
access policy to apply to.

**Evidence:** N/A — not applicable.

#### AC-19 — Access Control for Mobile Devices

**Status:** Not Applicable
**Responsible role:** Not Applicable

Access control for mobile devices governs organization-issued or
personally-owned mobile devices (phones, tablets) that connect to or
store organizational information. No mobile device is part of this
system's architecture, its deployment topology, or its access path — the
service is reached over standard HTTPS by any TLS-capable client, and
this repository defines no mobile application, MDM enrollment, or
device-specific access policy. There is no mobile-device-specific control
surface for this system to manage.

**Evidence:** N/A — not applicable.

#### AC-20 — Use of External Systems

**Status:** Not Applicable
**Responsible role:** Not Applicable

This control governs terms for processing organizational data on external
or personally-owned information systems. This service neither calls out
to nor accepts processing requests from any external system — it has
zero outbound dependencies besides DNS, has no third-party HTTP client
integrations in `app/main.go`, and processes no organizational or
personal data that could be exposed to an external system in the first
place.

**Evidence:** N/A — not applicable.

#### AC-21 — Information Sharing

**Status:** Not Applicable
**Responsible role:** Not Applicable

Information sharing controls govern user-directed decisions to share
specific information with other users or systems based on access
authorizations and sharing restrictions (e.g., need-to-know, dissemination
markings). This system exposes exactly one piece of content — a static
greeting string — uniformly to every caller with no differentiated
audiences, recipients, or classification markings. There is no
user-mediated sharing decision, recipient list, access authorization
check, or dissemination-control label anywhere in this system for this
control to govern.

**Evidence:** N/A — not applicable.

#### AC-22 — Publicly Accessible Content

**Status:** Implemented
**Responsible role:** Customer (this repository)

The system's entire content — a static "Hello, World!" response plus two
health-check endpoints — is a deliberate, reviewed decision to publish
non-sensitive, non-CUI, non-PII content without access control, consistent
with this control's requirement to designate and review publicly
releasable information before posting. No procedure exists to *add*
additional content later without that same review, since the route table
is fixed in source and only changes through this repository's own change
process.

**Evidence:** `app/main.go:73-79` (newMux — fixed, reviewed route table), `app/main.go:81-85` (helloHandler — static non-sensitive content)

#### AC-23 — Data Mining Protection

**Status:** Not Applicable
**Responsible role:** Not Applicable

Data mining protection defends a data repository against unauthorized
bulk knowledge-discovery techniques applied to sensitive aggregated data.
This system holds no data repository, database, cache, or persistent
store of any kind — `app/main.go` has no database driver, no file-based
storage, and no in-memory data structure holding more than a single fixed
greeting string. There is no aggregation of sensitive records anywhere in
this system for a data-mining attack to target or for this control's
protections to apply to.

**Evidence:** N/A — not applicable.

#### AC-24 — Access Control Decisions

**Status:** Not Applicable
**Responsible role:** Not Applicable

This control addresses separating the *decision* to grant access from its
*enforcement*, typically by routing access requests through a distinct
policy decision point that a policy enforcement point then honors. Since
AC-3 above established this system has no authorization model or
differentiated access decision at all — every caller receives the
identical response from the identical route — there is no decision
function to separate from enforcement, transmit between components, or
audit independently.

**Evidence:** N/A — not applicable.

#### AC-25 — Reference Monitor

**Status:** Not Applicable
**Responsible role:** Not Applicable

A reference monitor is a tamper-resistant, always-invoked mediator that
governs every access to a defined set of protected objects across
distinct security domains — a concept meaningful for multi-level-security
or cross-domain systems handling data at different classification levels.
This single-component, single-security-level microservice has exactly one
security domain, no protected objects beyond a static string, and no
subject/object access matrix of any kind that would require
reference-monitor-style mediation.

**Evidence:** N/A — not applicable.

#### AT-1 — Policy and Procedures

**Status:** Inherited
**Responsible role:** Organization (customer's security awareness/training program)

Security awareness and training policy is an organization-wide program
control, not something a single microservice repository implements. It is
inherited from the customer organization's existing training program,
which sits outside this codebase's authorization boundary.

**Evidence:** N/A — inherited.

#### AT-2 — Literacy Training and Awareness

**Status:** Inherited
**Responsible role:** Organization (customer's security awareness/training program)

Security literacy and awareness training for personnel who build, deploy,
or operate this system is delivered by the customer organization's
training program (onboarding modules, phishing simulations, annual
refreshers). No amount of code in a Hello-World microservice repository
can evidence that this training occurred; it is inherited from the
organization's existing training pipeline, entirely outside this
repository's boundary.

**Evidence:** N/A — inherited.

#### AT-3 — Role-based Training

**Status:** Inherited
**Responsible role:** Organization (customer's security awareness/training program)

Role-based training — specialized security training for developers,
cluster administrators, and incident responders who touch this system —
is delivered and tracked by the customer organization's training program,
not by this repository. The repository's own security practices (least
privilege, TLS-only, dependency scanning) presume that engineers
maintaining it have received such training, but the delivery and records
live outside this codebase.

**Evidence:** N/A — inherited.

#### AT-4 — Training Records

**Status:** Inherited
**Responsible role:** Organization (customer's security awareness/training program)

Retention of individual training completion records — who took what
training, and when, retained for a defined period — is maintained by the
organization's HR/LMS platform as part of its training program, not
tracked anywhere in this repository. This system has no personnel data
store of any kind, consistent with its stateless, data-free architecture;
it holds no employee records to associate with a training history in the
first place.

**Evidence:** N/A — inherited.

#### AT-6 — Training Feedback

**Status:** Inherited
**Responsible role:** Organization (customer's security awareness/training program)

Incorporating lessons learned from incident response and continuous
monitoring back into the organization's training curriculum is a
program-management activity performed by the customer's security and
training teams. This microservice repository has no mechanism to perform,
track, or evidence that feedback loop; it is entirely an organizational
program activity outside this codebase.

**Evidence:** N/A — inherited.

#### AU-1 — Policy and Procedures

**Status:** Inherited
**Responsible role:** Organization (customer's audit and accountability program)

Documented audit-and-accountability policy — what must be logged,
retained, and reviewed, organization-wide — is a governance artifact
maintained by the customer's security program. This repository's logging
implementation (below) satisfies the *technical* audit-generation
requirements such a policy would mandate for this specific workload, but
the policy document itself is not part of this codebase.

**Evidence:** N/A — inherited.

#### AU-2 — Event Logging

**Status:** Implemented
**Responsible role:** Customer (this repository)

`withAccessLog` middleware wraps every route registered in `newMux`, so
every HTTP request the system receives — success, client error, or server
error — generates exactly one structured log event. The set of logged
events (all inbound requests) is fixed and total for this system's small
attack surface; there is no route or code path that bypasses the logging
middleware.

**Evidence:** `app/main.go:39` (handler chain wraps every route in withAccessLog), `app/main.go:140-177` (withAccessLog implementation)

#### AU-3 — Content of Audit Records

**Status:** Implemented
**Responsible role:** Customer (this repository)

Each audit record is a JSON object carrying timestamp, a per-request
random request ID, HTTP method, path, response status, duration, remote
address, and user agent — covering what event occurred, when, its outcome
(status code), and the source of the request, satisfying the required
audit-record content elements for this system's scope.

**Evidence:** `app/main.go:119-128` (accessLogEntry struct), `app/main.go:156-165` (fields populated per request)

#### AU-4 — Audit Log Storage Capacity

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / Cloud Service Provider (log pipeline)

This repository writes audit records to stdout only — it allocates no
local disk storage for logs (the container's root filesystem is
read-only) and therefore cannot itself exhaust log storage. Provisioning
sufficient capacity for collected logs, and alerting before that capacity
is reached, is the responsibility of the inherited cluster-level log
pipeline (e.g., a Fluent Bit/CloudWatch or equivalent sink) that this
repository does not configure.

**Evidence:** `k8s/deployment.yaml:45` (readOnlyRootFilesystem: true — no local log storage exists to exhaust)

#### AU-5 — Response to Audit Logging Process Failures

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / Cloud Service Provider (log pipeline)

The application writes each access-log line best-effort to stdout and
does not fail closed if the write is not consumed downstream — that is
standard container logging practice, since the container runtime, not the
application, owns the stdout stream's durability. Detecting and alerting
on a broken log pipeline (e.g., the log shipper being down) is an
inherited cluster-monitoring capability this repository does not
implement or configure.

**Evidence:** `app/main.go:166-168` (best-effort log write with no failure-path handling — logging failures are not surfaced by the application itself)

#### AU-6 — Audit Record Review, Analysis, and Reporting

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / Organization (SIEM/log review)

This repository's contribution is emitting logs in a machine-parseable
structured JSON format specifically so downstream review and correlation
tooling can consume them without custom parsing. Actually reviewing,
analyzing, and correlating those records across the fleet — SIEM
ingestion, alerting rules, a periodic review cadence — is an inherited
organizational/cluster capability that ships stdout off the pod; this
repository does not configure or operate that pipeline.

**Evidence:** `app/main.go:166-167` (json.Marshal → single-line structured JSON, machine-parseable by design)

#### AU-7 — Audit Record Reduction and Report Generation

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / Organization (SIEM/log tooling)

The one-line-per-request JSON format with consistent field names is
structured specifically to support automated reduction and report
generation by downstream tooling (e.g., filtering by status/path/duration
without custom parsing). The actual reduction/report-generation tooling
itself is an inherited SIEM or log-analytics capability outside this
repository, which only emits the structured data.

**Evidence:** `app/main.go:119-128` (fixed, machine-parseable field schema)

#### AU-8 — Timestamps

**Status:** Implemented
**Responsible role:** Customer (this repository)

Every access-log record carries a UTC timestamp in RFC 3339
nanosecond-precision format, captured at request start and formatted
before the record is emitted. Using a single consistent UTC clock source
and standard format directly satisfies this control's requirement for
reliable, correlatable time sources in audit records.

**Evidence:** `app/main.go:157` (`Time: start.UTC().Format(time.RFC3339Nano)`)

#### AU-9 — Protection of Audit Information

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / Cloud Service Provider (log storage/access controls)

Within the pod, there is no writable filesystem an attacker could use to
tamper with locally buffered logs — the root filesystem is read-only and
the process holds no elevated capabilities, so even a compromised handler
cannot rewrite audit output before it leaves the container via stdout.
Protecting the audit trail *after* collection (encryption at rest,
access-controlled log storage, integrity monitoring) is an inherited
capability of the platform's log pipeline.

**Evidence:** `k8s/deployment.yaml:45` (readOnlyRootFilesystem: true), `k8s/deployment.yaml:46-47` (capabilities drop: ALL)

#### AU-10 — Non-repudiation

**Status:** Not Applicable
**Responsible role:** Not Applicable

Non-repudiation binds a specific individual's identity to an action they
took, so they cannot later credibly deny having taken it — a property
that presumes authenticated, individually-attributable actions in the
first place. This system has no authenticated user identity anywhere in
its request path; every request is anonymous by design (see AC-2, AC-3,
AC-7). With no individual accountability binding possible, there is no
action for this control to make non-repudiable, and the access log
(AU-2/AU-3) records request metadata, not identity.

**Evidence:** N/A — not applicable.

#### AU-11 — Audit Record Retention

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / Cloud Service Provider (log pipeline)

This repository does not itself retain any logs — stdout is ephemeral and
disappears with the pod. Meeting an organizational retention period
(e.g., one year online, longer archived) is entirely a function of the
inherited cluster log pipeline's configured retention policy, which is
not defined anywhere in this codebase and must be configured at the
platform layer.

**Evidence:** `app/main.go:167` (logs are written to stdout only via logger.Println; no retention configuration exists in this repository)

#### AU-12 — Audit Record Generation

**Status:** Implemented
**Responsible role:** Customer (this repository)

Audit-record generation is centralized in one middleware function applied
to the full route set, so generation is both complete (every request
produces exactly one record) and consistent (identical schema for every
route). There is no per-handler opt-in/opt-out — `helloHandler`,
`healthzHandler`, and `readyzHandler` are all wrapped identically at the
point where the server's handler chain is constructed.

**Evidence:** `app/main.go:39` (`withRecovery(logger, withSecurityHeaders(withAccessLog(logger, newMux())))`), `app/main.go:140-177` (withAccessLog)

#### AU-13 — Monitoring for Information Disclosure

**Status:** Inherited
**Responsible role:** Organization (customer's security operations program)

Monitoring open-source/public sources for unauthorized disclosure of
organizational information (leaked credentials, internal documents) is an
organization-wide security-operations activity unrelated to this specific
microservice's logging. Since this system's only published content is an
intentionally public "Hello, World!" message with no organizational
secrets, the practical risk surface is minimal, but the monitoring
program itself is inherited from the organization's SOC.

**Evidence:** N/A — inherited.

#### AU-14 — Session Audit

**Status:** Not Applicable
**Responsible role:** Not Applicable

Session audit requires the capability to capture, and later reconstruct
on demand, a specific user's session activity — every action a particular
authenticated user took during a bounded session. Because this system has
no authenticated sessions at all (see AC-10, AC-11, AC-12), there is no
session boundary to capture or reconstruct. The per-request access log
(AU-2/AU-3) already records everything this system knows about each
anonymous request — method, path, status, timing — which is the closest
analog this stateless system has, but it is not session audit in the
control's sense.

**Evidence:** N/A — not applicable.

#### AU-16 — Cross-organizational Audit Logging

**Status:** Not Applicable
**Responsible role:** Not Applicable

Cross-organizational audit logging addresses coordinating and correlating
audit information when a single transaction spans multiple organizations'
systems — for example, reconciling logs between a service provider and a
customer organization for a shared transaction. This system has a single
audit boundary (its own namespace and CI pipeline) and neither consumes
another organization's system as part of serving a request nor provides a
service consumed by another organization's system in a way that produces
a cross-boundary transaction requiring coordinated audit correlation.

**Evidence:** N/A — not applicable.

#### CA-1 — Policy and Procedures

**Status:** Inherited
**Responsible role:** Organization (customer's assessment, authorization, and monitoring program)

Documented assessment, authorization, and monitoring policy — who
schedules assessments, who grants authorization, how continuous
monitoring is governed — is an organization-wide program artifact. This
repository's CI-driven scanning (below) is one *technical control* such a
policy could mandate for a workload like this, but the policy document
itself lives in the customer organization's governance program, not in
this codebase.

**Evidence:** N/A — inherited.

#### CA-2 — Control Assessments

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / Organization (formal 3PAO assessment)

Every push and pull request runs an automated technical assessment of a
meaningful subset of controls — static analysis (gosec), dependency
vulnerability scanning (govulncheck), and container image scanning
(trivy) — providing continuous, evidenced control assessment for this
workload's security posture. Formal independent assessment (3PAO review,
control-by-control interviews and artifact review for the full baseline)
is inherited from the organization's assessment program and is not
something CI automation alone can satisfy.

**Evidence:** `.github/workflows/ci.yml:35-39` (gosec), `.github/workflows/ci.yml:41-44` (govulncheck), `.github/workflows/ci.yml:49-54` (trivy, exit-code 1 on HIGH/CRITICAL)

#### CA-3 — Information Exchange

**Status:** Not Applicable
**Responsible role:** Not Applicable

Information exchange agreements (interconnection security agreements,
memoranda of understanding, data-sharing agreements) govern authorized
connections between this system and other systems outside its boundary.
This system has no interconnections of any kind — no database, no
upstream API dependency, no message queue, no downstream system it calls
— and nothing calls it except an anonymous HTTPS client making a
stateless GET request. With zero system-to-system integration points,
there is no exchange partner, data flow, or agreement subject matter for
this control to document.

**Evidence:** N/A — not applicable.

#### CA-5 — Plan of Action and Milestones

**Status:** Inherited
**Responsible role:** Organization (customer's POA&M process)

Tracking identified weaknesses to remediation with milestones and target
dates (a POA&M) is a live, evolving artifact maintained by the customer
organization's security program across its whole authorization boundary,
not a static file this reference repository can meaningfully produce.
Findings this repository's own CI scans surface (gosec/govulncheck/trivy)
would feed into that organizational POA&M process, which exists outside
this codebase.

**Evidence:** N/A — inherited.

#### CA-6 — Authorization

**Status:** Inherited
**Responsible role:** Organization (Authorizing Official)

The formal decision to authorize this system to operate — issued by an
Authorizing Official after reviewing the SSP and assessment results — is
an organizational governance act, not a technical artifact this
repository can produce. This document set is written explicitly as a
demonstration/reference SSP, not a real ATO package; no such
authorization decision has actually been made for this system.

**Evidence:** N/A — inherited.

#### CA-7 — Continuous Monitoring

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / Organization (ConMon program)

This repository provides automated, continuous technical monitoring on
every code change — dependency vulnerability rescanning, SAST, and
container image scanning run on every push, not on a fixed calendar —
which is a meaningful slice of a continuous monitoring strategy. The
formal ConMon strategy document, monthly/annual reporting cadence to the
authorizing body, and POA&M integration are inherited organizational
program activities this repository does not perform.

**Evidence:** `.github/workflows/ci.yml:3-10` (triggers on every push, pull_request, and a weekly schedule), `.github/workflows/ci.yml:41-54` (govulncheck + trivy scans)

#### CA-8 — Penetration Testing

**Status:** Inherited
**Responsible role:** Organization (customer's assessment program)

Penetration testing requires an independent tester (internal red team or
3PAO) attempting to actively exploit the running system, which is
materially different from the automated static/dependency/image scanning
this repository's CI performs. gosec, govulncheck, and trivy find known
patterns and known vulnerabilities; they do not simulate an adversary
probing the live deployed service. Formal penetration testing is
inherited from the organization's assessment program.

**Evidence:** N/A — inherited.

#### CA-9 — Internal System Connections

**Status:** Not Applicable
**Responsible role:** Not Applicable

Internal system connections addresses authorizing and documenting
connections between distinct components or subsystems that together make
up a single system's authorization boundary — for example, an
application tier connecting to a separate database tier within the same
boundary. This system has exactly one component: a single stateless
container image running one Go binary, with no sidecar, no internal
database, no message broker, and no component-to-component connection
inside its own boundary to separately identify, authorize, or document.

**Evidence:** N/A — not applicable.

### Configuration Management, Contingency Planning, Identification & Authentication, Incident Response (CM, CP, IA, IR)

#### CM-1 — Configuration Management Policy and Procedures

**Status:** Hybrid
**Responsible role:** Customer organization (policy) / Customer (this repository, procedures-as-code)

No prose CM policy document lives in this repository, and that document is
inherited from the customer organization's broader security program. The
*procedures* themselves, however, are directly embodied as executable
automation rather than described on paper: a pull-request-gated CI pipeline
and a declarative kustomize manifest set define and enforce the actual
change process every commit must pass through.

**Evidence:** `.github/workflows/ci.yml:1-106`; `k8s/kustomization.yaml:1-11`

#### CM-2 — Baseline Configuration

**Status:** Implemented
**Responsible role:** Customer (this repository)

The deployed baseline is entirely infrastructure-as-code. `kustomization.yaml`
enumerates every namespace, workload, and policy resource that constitutes
the baseline; the `Dockerfile` defines the exact build baseline — both base
images are pinned to an immutable content digest (`@sha256:...`), not just
a mutable tag, so `golang:1.26` and `distroless/static-debian12:nonroot`
resolve to the exact same bytes on every build until the digest is
deliberately bumped. Any deviation from these files shows up as a git diff,
not undetected runtime drift.

**Evidence:** `k8s/kustomization.yaml:1-11`; `Dockerfile:1-16`

#### CM-3 — Configuration Change Control

**Status:** Implemented
**Responsible role:** Customer (this repository)

All changes flow through pull requests. CI triggers on every push to `main`
and every pull request, running vet/tests/SAST/vuln-scan/image-scan before
a merge can land, and the image publish-and-sign step is additionally
gated to run only on pushes to `main`, so no change reaches a distributable
artifact without first passing the automated control gate.

**Evidence:** `.github/workflows/ci.yml:3-10, 68-76`

#### CM-4 — Impact Analysis

**Status:** Implemented
**Responsible role:** Customer (this repository)

Every proposed change is automatically analyzed for security impact before
merge: `go vet` (static correctness), `gosec` (SAST), `govulncheck`
(known-vulnerability impact against the stdlib and any dependencies), and
`trivy` (container image scan, build-failing on HIGH/CRITICAL) all run in
CI on every push and pull request, giving an automated impact assessment
rather than a manual, skippable step.

**Evidence:** `.github/workflows/ci.yml:27-54`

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

**Evidence:** `.github/workflows/ci.yml:15-19, 78-106`

#### CM-6 — Configuration Settings

**Status:** Implemented
**Responsible role:** Customer (this repository)

Security-relevant configuration settings are hardened and version-controlled
rather than left to defaults or set imperatively against a running system:
TLS minimum version, request timeouts, and security response headers are
defined in `main.go`; pod/container `securityContext`, resource limits, and
probe configuration are defined in `deployment.yaml`.

**Evidence:** `app/main.go:21-30, 48-50, 95-105`; `k8s/deployment.yaml:22-28, 43-54`

#### CM-7 — Least Functionality

**Status:** Implemented
**Responsible role:** Customer (this repository)

The production image is built `FROM gcr.io/distroless/static-debian12:nonroot`
— no shell, no package manager, no OS utilities, nothing beyond the static
Go binary itself. There is nothing in the container an attacker could use
to pivot even with code execution, and no unnecessary services or ports are
exposed beyond 8443.

**Evidence:** `Dockerfile:11-15`

#### CM-8 — System Component Inventory

**Status:** Implemented
**Responsible role:** Customer (this repository)

`kustomization.yaml` is a complete, literal inventory of every deployed
component; `go.mod` shows zero third-party dependencies (Go standard
library only). CI additionally generates an SPDX SBOM for the built
container image on every run and uploads it as a build artifact, giving a
machine-readable component inventory of the shipped image, not just the
source tree.

**Evidence:** `k8s/kustomization.yaml:1-11`; `app/go.mod:1-5`; `.github/workflows/ci.yml:56-66`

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

`go.mod` declares module `hello-fedramp` at `go 1.26` with no `require`
block whatsoever — zero third-party or open-source packages are used,
eliminating third-party license-compliance risk entirely. `govulncheck`
additionally confirms the Go standard library itself carries no known
vulnerabilities on every CI run.

**Evidence:** `app/go.mod:1-5`; `.github/workflows/ci.yml:41-44`

#### CM-11 — User-Installed Software

**Status:** Implemented
**Responsible role:** Customer (this repository)

Technically prevented, not merely policy-forbidden: the runtime image is
distroless with no shell or package manager, the container filesystem is
mounted read-only, and the container `securityContext` drops all Linux
capabilities and denies privilege escalation. There is no mechanism by
which a process could install software into the running container even
with code execution.

**Evidence:** `Dockerfile:11-15`; `k8s/deployment.yaml:43-47`

#### CM-12 — Information Location

**Status:** Hybrid
**Responsible role:** Customer (this repository, application state) / Cloud Service Provider (log platform)

The application itself is stateless and stores no persistent information —
no database, cache, or data volume; the deployment mounts nothing but a
read-only TLS secret (there is no writable volume of any kind, since the
container needs none). The only information the system produces is a
structured JSON access-log entry per request, written to stdout; where
that stream is collected, indexed, and retained is a CSP/cluster
logging-platform decision inherited from the platform layer.

**Evidence:** `k8s/deployment.yaml:76-84` (tls secret volume, the only volume defined); `app/main.go:140-177`

#### CM-13 — Data Action Mapping

**Status:** Not Applicable
**Responsible role:** Not Applicable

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

**Evidence:** `.github/workflows/ci.yml:94-106`

#### CP-1 — Contingency Planning Policy and Procedures

**Status:** Inherited
**Responsible role:** Organization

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
implemented across the Deployment and HPA: a minimum of 2 replicas spread
across hosts via `topologySpreadConstraints`, with replica count owned by
the HorizontalPodAutoscaler (`minReplicas: 2`) rather than hardcoded in
the Deployment so the two never fight each other on re-apply, a
PodDisruptionBudget guaranteeing `minAvailable` during voluntary
disruption, and graceful SIGTERM-triggered shutdown giving in-flight
requests up to 15s to drain. The formal, documented Contingency Plan
(RTO/RPO, activation criteria, alternate-site procedures) is maintained by
the customer organization outside this repository.

**Evidence:** `k8s/hpa.yaml:11-12` (minReplicas: 2), `k8s/deployment.yaml:29-35` (topologySpreadConstraints); `k8s/poddisruptionbudget.yaml:7`; `app/main.go:53, 63-70`

#### CP-3 — Contingency Training

**Status:** Inherited
**Responsible role:** Organization

Personnel training on contingency/disaster-recovery procedures is delivered
through the customer organization's security awareness and training
program. There is no training content, schedule, or completion-tracking
artifact appropriate to a microservice's source repository.

**Evidence:** N/A — inherited from the customer organization's training program.

#### CP-4 — Contingency Plan Testing

**Status:** Inherited
**Responsible role:** Organization

Formal contingency plan testing (tabletop or functional DR exercises,
after-action reporting) is conducted and documented at the organizational
program level, not within this application's repository. CI's `go test`
run validates code correctness on every change but does not constitute a
contingency-plan test in the FedRAMP sense of validating recovery
procedures.

**Evidence:** N/A — inherited from the customer organization's CP testing program.

#### CP-6 — Alternate Storage Site

**Status:** Inherited
**Responsible role:** Cloud Service Provider (assumed FedRAMP High-authorized IaaS)

This application persists no data of its own to back up — it is fully
stateless, with no database or persistent volume. To the extent the
platform layer maintains an alternate storage site for cluster state,
container images, or logs, that capability is provided by the assumed
FedRAMP High-authorized IaaS (e.g., cross-region object storage, registry
replication) and is inherited, not implemented in this repository.

**Evidence:** N/A — inherited from the CSP infrastructure layer.

#### CP-7 — Alternate Processing Site

**Status:** Inherited
**Responsible role:** Cloud Service Provider (assumed FedRAMP High-authorized IaaS)

Provisioning and failover to an alternate processing region or availability
zone is a capability of the underlying FedRAMP High IaaS and its cluster
topology, not something this application's manifests configure. The
Kubernetes objects in this repository are portable and could be reapplied
in any conformant cluster, but the alternate site itself and its
activation procedures are inherited infrastructure.

**Evidence:** N/A — inherited from the CSP infrastructure layer.

#### CP-8 — Telecommunications Services

**Status:** Inherited
**Responsible role:** Cloud Service Provider (assumed FedRAMP High-authorized IaaS)

Redundant network and telecommunications connectivity into the hosting
environment is provided by the assumed CSP (e.g., AWS GovCloud, Azure
Government) as part of its own FedRAMP-authorized infrastructure and
contracted service levels. Nothing in this repository provisions or
configures external telecommunications paths.

**Evidence:** N/A — inherited from the CSP infrastructure layer.

#### CP-9 — System Backup

**Status:** Inherited
**Responsible role:** Cloud Service Provider (assumed FedRAMP High-authorized IaaS)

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

**Evidence:** `k8s/deployment.yaml:55-75`; `k8s/poddisruptionbudget.yaml:7`

#### CP-13 — Alternate Communications Protocols

**Status:** Inherited
**Responsible role:** Cloud Service Provider (assumed FedRAMP High-authorized IaaS)

Provision of a fallback communications path if the primary network fails
(e.g., out-of-band management, secondary ISP) is an infrastructure-layer
capability of the assumed CSP, not something this single stateless HTTPS
service configures. The application itself has exactly one communications
protocol (HTTPS/TLS 1.2+ on 8443) and no fallback of its own.

**Evidence:** N/A — inherited from the CSP infrastructure layer.

#### IA-1 — Identification and Authentication Policy and Procedures

**Status:** Inherited
**Responsible role:** Organization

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
**Responsible role:** Not Applicable

The system has no organizational users, no login mechanism, and no
authenticated sessions of any kind — it serves one static public response.
There is no authenticator to manage, issue, or revoke.

**Evidence:** N/A — `app/main.go` defines only unauthenticated GET routes; no auth middleware exists anywhere in the codebase.

#### IA-3 — Device Identification and Authentication

**Status:** Not Applicable
**Responsible role:** Not Applicable

The system does not identify or authenticate connecting client devices in
any way — every request is served identically to any TCP client that
completes a TLS handshake with the server certificate, with no
client-certificate (mTLS) requirement or device allowlisting. There is no
device population this system manages or authenticates.

**Evidence:** N/A — `app/main.go:48-50`'s `TLSConfig` configures no client-certificate verification; no device-auth logic exists anywhere in the codebase.

#### IA-4 — Identifier Management

**Status:** Not Applicable
**Responsible role:** Not Applicable

The system issues no identifiers to users, devices, or accounts — there is
no account store, username, or per-entity ID of any kind. The only
"identifier" generated anywhere is a random per-request correlation ID for
log tracing, which identifies a single log line, not a person or device.

**Evidence:** N/A — `app/main.go:179-185` (`newRequestID`) is a log-correlation value only, unrelated to IA-4's subject matter.

#### IA-5 — Authenticator Management

**Status:** Not Applicable
**Responsible role:** Not Applicable

There are no authenticators (passwords, tokens, PKI credentials tied to an
identity) issued or managed by this system. The one credential-shaped
object present — the TLS server certificate mounted at `/etc/tls` —
authenticates the server's transport endpoint to clients (a
confidentiality/integrity control), not an entity's identity to the
system, and its provisioning/rotation is handled by the platform outside
this repo.

**Evidence:** N/A — no authenticator-management code exists; `k8s/deployment.yaml:77-79, 80-84` mounts the TLS secret but does not create or rotate it.

#### IA-6 — Authentication Feedback

**Status:** Not Applicable
**Responsible role:** Not Applicable

There is no authentication prompt or process in this system, so there is
no authentication feedback (e.g., masked password entry) to obscure. This
control's subject matter does not exist here.

**Evidence:** N/A — no login or credential-entry UI/API exists anywhere in the codebase.

#### IA-7 — Cryptographic Module Authentication

**Status:** Implemented
**Responsible role:** Customer (this repository)

Although this system performs no entity authentication, it does use a
FIPS 140-3-mode Go Cryptographic Module for all cryptographic operations
it performs (the TLS handshake, request-ID randomness): `go.mod` sets
`godebug fips140=on`, and the Dockerfile build stage pins
`GOFIPS140=v1.0.0` — a specific module version, not the floating `latest`
alias that tracks an unvalidated in-development snapshot (see SC-13 for
the caveat on confirming that exact version against the current CMVP
listing). This satisfies the control's intent that any cryptography the
system relies on meets federally-approved validation standards.

**Evidence:** `app/go.mod:5`; `Dockerfile:8`

#### IA-8 — Identification and Authentication (Non-Organizational Users)

**Status:** Not Applicable
**Responsible role:** Not Applicable

The system serves the public internet with no distinction between
organizational and non-organizational callers — every caller, regardless
of affiliation, receives the same unauthenticated static response. There
is no non-organizational-user identity to establish or federate.

**Evidence:** N/A — `app/main.go` defines only unauthenticated GET routes; no auth or identity-federation code exists.

#### IA-9 — Service Identification and Authentication

**Status:** Not Applicable
**Responsible role:** Not Applicable

This is a single, standalone service with no calls to or from other
services — it makes no outbound requests and has no upstream or downstream
service dependency to identify or authenticate. Its ServiceAccount token,
which could otherwise be used to establish a cluster-API service identity,
is explicitly not mounted.

**Evidence:** N/A — `k8s/serviceaccount.yaml:6` and `k8s/deployment.yaml:21` both set `automountServiceAccountToken: false`; `app/main.go` makes no outbound network calls.

#### IA-11 — Re-authentication

**Status:** Not Applicable
**Responsible role:** Not Applicable

Re-authentication requires an initial authenticated session to renew.
Since no authentication or session of any kind exists in this system,
there is nothing to re-authenticate.

**Evidence:** N/A — no session or authentication mechanism exists anywhere in the codebase.

#### IA-12 — Identity Proofing

**Status:** Not Applicable
**Responsible role:** Not Applicable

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
**Responsible role:** Organization

Training personnel to recognize, report, and respond to incidents is
delivered through the customer organization's security awareness and IR
training program. No training content or completion tracking exists in
this repository.

**Evidence:** N/A — inherited from the customer organization's IR training program.

#### IR-3 — Incident Response Testing

**Status:** Inherited
**Responsible role:** Organization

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

**Evidence:** `app/main.go:119-128, 140-177, 107-117`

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

**Evidence:** `app/main.go:140-177`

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
**Responsible role:** Organization

Access to incident-response support and advisory resources (an internal IR
team, a retained forensics vendor, or similar) is an organizational
program capability available to whoever operates this system; it is not
something a single microservice's repository provides.

**Evidence:** N/A — inherited from the customer organization's IR program.

#### IR-8 — Incident Response Plan

**Status:** Inherited
**Responsible role:** Organization

The formal, comprehensive Incident Response Plan (roles, communication
trees, coordination with external parties, plan maintenance cadence)
required by FedRAMP is a customer-organization document covering all of
its systems; it is broader than, and distinct from, this repository's
`SECURITY.md` reporting policy, and is maintained outside this repository.

**Evidence:** N/A — inherited from the customer organization's IR program; see IR-1/IR-6 for the reporting-channel piece this repository does implement.

#### IR-9 — Information Spillage Response

**Status:** Inherited
**Responsible role:** Organization

This system's only response body is a fixed, non-sensitive
"Hello, World!" string, and it stores no data, so the realistic spillage
surface here is minimal to begin with. The organizational procedures for
responding to a spillage of sensitive information (containment,
sanitization, notification), should one ever occur anywhere in the
broader environment, are inherited from the customer organization's IR
program.

**Evidence:** N/A — inherited from the customer organization's IR program.

### Maintenance, Media Protection, Physical & Environmental Protection, Planning, Program Management, Personnel Security (MA, MP, PE, PL, PM, PS)

#### MA-1 — Policy and Procedures

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Formal maintenance policy and procedures for the underlying compute,
storage, and network hardware are the responsibility of the IaaS provider
hosting the Kubernetes cluster's nodes. This repository contains no
hardware or host-OS maintenance process of its own; its only "maintenance"
surface is the application layer, addressed under the Hybrid controls
below (MA-2, MA-6).

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### MA-2 — Controlled Maintenance

**Status:** Hybrid
**Responsible role:** CSP (node/hardware maintenance) + Customer (this repository, application patching)

Node, hypervisor, and physical hardware maintenance is scheduled and logged
by the CSP under its own change-control program. This repository's half of
"maintenance" is keeping the application dependency graph and container
base image current: `govulncheck` and `trivy` run on every push/PR and fail
the build on known-vulnerable code or HIGH/CRITICAL image findings, forcing
remediation before merge rather than on an ad hoc maintenance window.

**Evidence:** `.github/workflows/ci.yml:41-44` (govulncheck), `.github/workflows/ci.yml:49-54` (trivy); CSP maintenance records — N/A, inherited.

#### MA-3 — Maintenance Tools

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Physical and diagnostic maintenance tooling used against cluster host
hardware is controlled by the CSP; this repository has no on-premises
equipment or maintenance tooling of its own. The application-layer
equivalents (SAST, vulnerability scanners) are addressed as CI tooling
under MA-2 and RA-5, not as "maintenance tools" in the PE/hardware sense
this control targets.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### MA-4 — Nonlocal Maintenance

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Remote/nonlocal maintenance connections to physical host infrastructure
(e.g. out-of-band management, remote hands) are established and audited by
the CSP under its own P-ATO controls. This repository defines no remote
maintenance channel into cluster nodes and has no mechanism that could
implement this control even indirectly.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### MA-5 — Maintenance Personnel

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Authorization and vetting of personnel permitted to perform maintenance on
physical hosts is an organizational/CSP personnel-security function,
addressed under the CSP's own program (and cross-referenced at the
organizational level under the PS family below). No code in this
repository grants or tracks maintenance-personnel access.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### MA-6 — Timely Maintenance

**Status:** Hybrid
**Responsible role:** CSP (hardware spares/SLAs) + Customer (this repository, application patch cadence)

Timely replacement of failed hardware components is a CSP SLA commitment
outside this repository's boundary. At the application layer, "timely
maintenance" means keeping the Go toolchain, standard library, and base
container image current against newly disclosed vulnerabilities:
`govulncheck` and `trivy` run on every push, so a newly published CVE is
caught the next time CI executes rather than waiting for a scheduled
maintenance window.

**Evidence:** `.github/workflows/ci.yml:41-44` (govulncheck), `.github/workflows/ci.yml:49-54` (trivy, exit-code 1 on findings); CSP hardware SLA — N/A, inherited.

#### MP-1 — Policy and Procedures

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS) + Customer organizational program

Media protection policy governs handling of removable and physical media.
This system has no removable media and no physical media of any kind — all
storage is either the container's ephemeral, read-only root filesystem or
CSP-managed block storage backing cluster nodes, which sits entirely
outside this repository's boundary. Policy for the latter is the CSP's;
there is no per-system media policy for this repository to author.

**Evidence:** N/A — inherited/not applicable; no removable or physical media exists in this system.

#### MP-2 — Media Access

**Status:** Not Applicable
**Responsible role:** N/A

There is no removable media (USB drives, tape, optical discs, etc.) in
this system to which access could be restricted. The container has no
writable storage at all — the root filesystem is read-only
(`k8s/deployment.yaml:45`) and no scratch/emptyDir volume is mounted,
since the application never writes to disk — so there is no storage
location that is "media" in the sense this control addresses.

**Evidence:** N/A — no removable or physical media exists in this system.

#### MP-3 — Media Marking

**Status:** Not Applicable
**Responsible role:** N/A

Media marking presupposes physical or removable media that could carry a
classification/sensitivity label. This system produces no such artifact:
it emits only stdout access logs, which are not media, and stores no data
at rest of any kind.

**Evidence:** N/A — no removable or physical media exists in this system.

#### MP-4 — Media Storage

**Status:** Not Applicable
**Responsible role:** N/A

There is no media to store. The container's root filesystem is mounted
read-only (`k8s/deployment.yaml:45`) and no writable volume of any kind
is mounted — there is no storage location, ephemeral or otherwise, for
this control to govern.

**Evidence:** N/A — no removable or physical media exists in this system.

#### MP-5 — Media Transport

**Status:** Not Applicable
**Responsible role:** N/A

No media is ever created, exported, or physically transported by this
system, so there is nothing to protect in transit. Any data leaving the
system does so as network traffic over TLS (SC-8/SC-13 territory), not as
transported media.

**Evidence:** N/A — no removable or physical media exists in this system.

#### MP-6 — Media Sanitization

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Sanitization of decommissioned physical disks underlying cluster node
storage is the CSP's responsibility under its FedRAMP High P-ATO. This
repository has no persistent volumes, no PVCs, and no data written to disk
that would ever require sanitization; the container filesystem is
read-only and ephemeral, destroyed on pod termination.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### MP-7 — Media Use

**Status:** Not Applicable
**Responsible role:** N/A

There is no removable media in play, so there are no restrictions on media
use to define or enforce. The container image itself explicitly excludes
a shell or package manager (`Dockerfile:11`, distroless nonroot base),
which forecloses any interactive path to attaching or using external
media even if a pod were compromised.

**Evidence:** N/A — no removable or physical media exists in this system.

#### PE-1 — Policy and Procedures

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Physical and environmental protection policy for the data centers hosting
the Kubernetes cluster is maintained by the IaaS provider under its own
FedRAMP High P-ATO. This repository has no physical facilities and
authors no physical security policy.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### PE-2 — Physical Access Authorizations

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Authorization of individuals for physical data center access is managed
entirely by the CSP. No component of this repository grants, tracks, or
influences physical access authorization.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### PE-3 — Physical Access Control

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Physical access to the data centers hosting the Kubernetes cluster's
underlying compute is controlled by the IaaS provider under its own
FedRAMP High authorization. This repository has no physical infrastructure
and cannot implement this control directly.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### PE-4 — Access Control for Transmission

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Physical protection of network distribution and transmission lines within
the data center is a CSP facility control. This repository's exposure is
limited to the logical network policies enforced inside the cluster
(namespace NetworkPolicy), which are a separate, already-covered SC/AC
concern, not a physical-transmission-medium control.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### PE-5 — Access Control for Output Devices

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

This system has no output devices (printers, displays, etc.) of any kind;
its only output is HTTPS response bodies and JSON log lines to stdout.
Where the underlying CSP infrastructure has physical output devices (e.g.
data center console terminals), controlling access to them is the CSP's
responsibility.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### PE-6 — Monitoring Physical Access

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Monitoring of physical access to data center facilities (badge logs, CCTV,
guard patrols) is performed by the CSP as part of its FedRAMP High P-ATO.
No component of this repository observes or logs physical access.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### PE-8 — Visitor Access Records

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Visitor logging for data center facilities is a CSP facility-operations
responsibility. This repository has no facility and no visitors to a
system boundary that is purely software.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### PE-9 — Power Equipment and Cabling

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Protection of power distribution equipment and cabling supporting the
cluster's underlying hardware is a CSP data-center responsibility. This
repository defines no physical infrastructure of any kind.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### PE-10 — Emergency Shutoff

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Emergency power shutoff capability for data center equipment is a CSP
facility control. The application layer has its own graceful-shutdown
behavior on SIGTERM (`app/main.go:63-70`), which is an availability/CP
concern already documented elsewhere, not a substitute for physical
emergency power shutoff.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### PE-11 — Emergency Power

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Backup/emergency power (UPS, generators) for data center facilities is
provided and maintained by the CSP under its FedRAMP High P-ATO. This
repository has no facility-level power dependency to manage.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### PE-12 — Emergency Lighting

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Emergency lighting within data center facilities is a CSP physical
facility control with no application-layer analog in this repository.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### PE-13 — Fire Protection

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Fire detection and suppression systems for data center facilities are the
CSP's responsibility under its FedRAMP High P-ATO. This repository has no
physical facilities to protect.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### PE-14 — Environmental Controls

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Temperature and humidity control within data center facilities housing the
cluster's hardware is a CSP environmental-control responsibility, entirely
outside this repository's software boundary.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### PE-15 — Water Damage Protection

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Protection against water damage (leak detection, shutoff valves) in data
center facilities is a CSP physical control. No component of this system
has physical exposure to water damage risk.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### PE-16 — Delivery and Removal

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Authorization and control of hardware delivery and removal at data center
facilities is a CSP facility-operations responsibility. This repository
never handles physical hardware.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### PE-17 — Alternate Work Site

**Status:** Inherited
**Responsible role:** Customer organizational program

Alternate work site security (e.g. remote work security requirements for
personnel) is an organizational HR/IT-security-program matter independent
of this system's architecture. This repository has no concept of a "work
site" — it is a container image and manifests deployed to a cluster.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PE-18 — Location of System Components

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Physical siting of system components to minimize environmental/physical
hazard exposure is a CSP data-center design decision. This repository's
Kubernetes manifests express logical placement only (topology spread
across cluster nodes, `k8s/deployment.yaml:29-35`), which is an
availability control, not physical siting under PE-18.

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### PE-20 — Asset Monitoring and Tracking

**Status:** Inherited
**Responsible role:** CSP (assumed FedRAMP High-authorized IaaS)

Physical asset tracking for data center hardware is a CSP facility-
inventory responsibility. This repository has no physical assets; its
"assets" are container images tracked logically via CI-generated SBOMs
(a supply-chain concern addressed under SR-4, not PE-20's physical asset
tracking).

**Evidence:** N/A — inherited from CSP FedRAMP High P-ATO; see docs/SSP.md Shared Responsibility Model section.

#### PL-1 — Policy and Procedures

**Status:** Hybrid
**Responsible role:** Customer (this repository, system-level) + Customer organizational program (org-level)

This document (docs/SSP.md) and the design spec that produced it serve as
the system-level planning artifacts, version-controlled alongside the code
they describe. Organization-wide planning policy that would apply across
multiple systems (not just this one) is an organizational-program
responsibility outside a single repository's scope.

**Evidence:** `docs/superpowers/specs/2026-08-08-fedramp-high-hello-world-design.md` (design spec, entire document); this document, docs/SSP.md, in its entirety.

#### PL-2 — System Security and Privacy Plans

**Status:** Implemented
**Responsible role:** Customer (this repository)

This document (docs/SSP.md) is the system security plan itself, produced
alongside the design specification that drove the system's architecture.
It is version-controlled with the code it describes and updated in the
same repository whenever the system changes.

**Evidence:** `docs/superpowers/specs/2026-08-08-fedramp-high-hello-world-design.md` (design spec); this document, docs/SSP.md, in its entirety.

#### PL-4 — Rules of Behavior

**Status:** Not Applicable
**Responsible role:** N/A

This system has no end users of any kind — no authentication subsystem, no
user accounts, no interactive sessions. It serves three unauthenticated
routes (`GET /{$}`, `GET /healthz`, `GET /readyz`, `app/main.go:75-77`) to
anonymous callers. There is no user population to which rules of behavior
could apply.

**Evidence:** N/A — no end users exist for this system; see `app/main.go:75-77` for the complete route set.

#### PL-8 — Security and Privacy Architectures

**Status:** Implemented
**Responsible role:** Customer (this repository)

The design specification documents the system's security architecture
decisions up front — TLS-only transport with FIPS-validated crypto,
zero third-party dependencies to minimize attack surface, defense-in-depth
Kubernetes pod/network hardening, and a supply-chain-integrity CI
pipeline — and states the honesty caveats about what this architecture
does and does not cover, rather than retrofitting architecture
documentation after the fact.

**Evidence:** `docs/superpowers/specs/2026-08-08-fedramp-high-hello-world-design.md:1-75` (Goal, Non-goals, Architecture sections); this document, docs/SSP.md.

#### PL-10 — Baseline Selection

**Status:** Implemented
**Responsible role:** Customer (this repository)

The design spec explicitly documents the selected baseline (FedRAMP High /
NIST SP 800-53 Rev 5) and the honesty caveat that the system's actual FIPS
199 categorization would be Low/Low/Low if assessed on its real data
sensitivity, with High selected deliberately as the exercise scope.

**Evidence:** `docs/superpowers/specs/2026-08-08-fedramp-high-hello-world-design.md:8-12,32-34`.

#### PL-11 — Baseline Tailoring

**Status:** Implemented
**Responsible role:** Customer (this repository)

The design spec documents the one tailoring decision made for this
exercise: control enhancements required at the High baseline are folded
into each base control's narrative rather than itemized as separately
numbered rows, with the rationale (avoiding uncited enhancement numbers
recalled from memory) stated explicitly rather than silently applied.

**Evidence:** `docs/superpowers/specs/2026-08-08-fedramp-high-hello-world-design.md:26-31`.

#### PM-1 — Information Security Program Plan

**Status:** Inherited
**Responsible role:** Customer organizational program

An organization-wide information security program plan exists (or would
exist) independent of any single system; it is not a per-repository code
artifact. This repository's system-specific planning is captured under the
PL family above.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PM-2 — Information Security Program Leadership Role

**Status:** Inherited
**Responsible role:** Customer organizational program

Designation of a senior information security officer is an organizational
staffing decision, not something a code repository can implement or
evidence.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PM-3 — Information Security and Privacy Resources

**Status:** Inherited
**Responsible role:** Customer organizational program

Budgeting and resourcing decisions for the organization's security program
are made at the organizational level, outside any single system's
repository.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PM-4 — Plan of Action and Milestones Process

**Status:** Inherited
**Responsible role:** Customer organizational program

The organization-wide POA&M process (tracking, prioritizing, and remediating
findings across all systems) is a program-level function. This repository
does not itself run a POA&M process, though findings from its CI scans
(gosec, govulncheck, trivy) would feed into one if this were a real ATO.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PM-5 — System Inventory

**Status:** Inherited
**Responsible role:** Customer organizational program

Maintaining an inventory of all organizational systems is a program-level
function spanning systems beyond this one repository.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PM-6 — Measures of Performance

**Status:** Inherited
**Responsible role:** Customer organizational program

Organization-wide security performance measures are defined and tracked at
the program level, not per-repository.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PM-7 — Enterprise Architecture

**Status:** Inherited
**Responsible role:** Customer organizational program

Enterprise architecture that incorporates security considerations across
all organizational systems is a program-level artifact distinct from this
single system's design spec (which is scoped under PL-8).

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PM-8 — Critical Infrastructure Plan

**Status:** Inherited
**Responsible role:** Customer organizational program

Critical infrastructure protection planning is an organization- and
sector-level responsibility with no per-repository equivalent.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PM-9 — Risk Management Strategy

**Status:** Inherited
**Responsible role:** Customer organizational program

An organization-wide risk management strategy governs risk tolerance and
framing across all systems; this repository operates within such a
strategy but does not define one itself.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PM-10 — Authorization Process

**Status:** Inherited
**Responsible role:** Customer organizational program

The organizational authorization (ATO) process — including 3PAO
assessment and PMO submission — is explicitly out of scope for this
reference artifact, as stated in the design spec's non-goals. No such
process runs against this repository.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository. See `docs/superpowers/specs/2026-08-08-fedramp-high-hello-world-design.md:16-20`.

#### PM-11 — Mission and Business Process Definition

**Status:** Inherited
**Responsible role:** Customer organizational program

Defining organizational mission/business processes and their security
implications is a program-level activity that precedes and informs
individual system design; it is not authored in this repository.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PM-12 — Insider Threat Program

**Status:** Inherited
**Responsible role:** Customer organizational program

An insider threat program is an organization-wide personnel/security
function with no code-level implementation in a single system repository.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PM-13 — Security and Privacy Workforce

**Status:** Inherited
**Responsible role:** Customer organizational program

Workforce development for security and privacy roles is an organizational
HR/training function, not a per-system artifact.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PM-14 — Testing, Training, and Monitoring

**Status:** Inherited
**Responsible role:** Customer organizational program

Organization-wide plans for security testing, training, and monitoring
programs are managed at the program level. This repository's own testing
(CI: go test, gosec, govulncheck, trivy) is system-specific evidence
already documented under the CM/RA/SI families, not this cross-system
program control.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PM-15 — Security and Privacy Groups and Associations

**Status:** Inherited
**Responsible role:** Customer organizational program

Organizational participation in external security/privacy groups is a
program-level activity unrelated to any single repository's contents.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PM-16 — Threat Awareness Program

**Status:** Inherited
**Responsible role:** Customer organizational program

An organization-wide threat awareness/information-sharing program operates
independent of any single system. This repository benefits from such a
program's outputs (e.g. CVE feeds consumed by govulncheck/trivy) without
implementing the program itself.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PS-1 — Policy and Procedures

**Status:** Inherited
**Responsible role:** Customer organizational program

Personnel security policy and procedures are an organizational HR function
governing hiring, screening, and separation practices across all systems,
not something expressed in application or infrastructure code.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PS-2 — Position Risk Designation

**Status:** Inherited
**Responsible role:** Customer organizational program

Designating risk levels for positions with system access is an
organizational HR/security function performed independent of this
repository.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PS-3 — Personnel Screening

**Status:** Inherited
**Responsible role:** Customer organizational program

Background investigations and screening of personnel are conducted by the
organization's HR/security program; no code in this repository performs or
records screening.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PS-4 — Personnel Termination

**Status:** Inherited
**Responsible role:** Customer organizational program

Offboarding procedures (access revocation, credential return) upon
personnel termination are an organizational HR/IT process. This system has
no user accounts to revoke in the first place (see PL-4), so even the
access-revocation mechanics this control anticipates don't apply here.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PS-5 — Personnel Transfer

**Status:** Inherited
**Responsible role:** Customer organizational program

Re-evaluating access upon personnel role changes is an organizational HR
process with no system-level equivalent in this repository.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PS-6 — Access Agreements

**Status:** Inherited
**Responsible role:** Customer organizational program

Access agreements (e.g. NDAs, acceptable-use acknowledgments) signed by
personnel are an organizational HR artifact, not code in this repository.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PS-7 — External Personnel Security

**Status:** Inherited
**Responsible role:** Customer organizational program + CSP (assumed FedRAMP High-authorized IaaS)

Security requirements for third-party/contractor personnel are governed by
organizational contracts and, for CSP staff, the CSP's own personnel
security program under its FedRAMP High P-ATO. Neither is implemented in
this repository.

**Evidence:** N/A — inherited from customer organizational program and CSP FedRAMP High P-ATO; not implemented in this repository.

#### PS-8 — Personnel Sanctions

**Status:** Inherited
**Responsible role:** Customer organizational program

A formal sanctions process for personnel who violate security policy is an
organizational HR/disciplinary function with no code-level representation.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

#### PS-9 — Position Descriptions

**Status:** Inherited
**Responsible role:** Customer organizational program

Incorporating security responsibilities into position descriptions is an
organizational HR practice, unrelated to this repository's code or
manifests.

**Evidence:** N/A — inherited from customer organizational program; not implemented in this repository.

### Risk Assessment, System & Services Acquisition, System & Communications Protection, System & Information Integrity, Supply Chain Risk Management (RA, SA, SC, SI, SR)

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

**Evidence:** `.github/workflows/ci.yml:35-54` (gosec, govulncheck, trivy scan steps)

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

**Evidence:** `.github/workflows/ci.yml:35-54` (gosec, govulncheck, trivy), `SECURITY.md:18-23`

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

**Evidence:** `.github/workflows/ci.yml:49-54` (trivy exit-code gate)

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

**Evidence:** `.github/workflows/ci.yml:16-106` (build-test-scan and push-and-sign jobs)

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

**Evidence:** `app/main.go:39` (middleware composition), `k8s/deployment.yaml:43-47` (container securityContext), `k8s/networkpolicy.yaml:1-8` (default-deny), `.github/workflows/ci.yml:18-19` (build-test-scan job: contents:read only), `.github/workflows/ci.yml:82-85` (push-and-sign job: additional grants scoped to signing)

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

**Evidence:** `.github/workflows/ci.yml:94-106` (cosign/ghcr usage), `Dockerfile:11` (gcr.io distroless base)

---

#### SA-10 — Developer Configuration Management

**Status:** Implemented
**Responsible role:** Customer (this repository)

The entire system is under git version control with every change flowing
through the same CI gate. Build inputs are pinned rather than floating:
the Go toolchain version is fixed in both `go.mod` and the CI `setup-go`
step, the Docker builder/runtime base images are pinned by content digest
rather than a mutable tag, and every third-party GitHub Action the
pipeline uses (including first-party `actions/*` steps) is pinned to a
commit SHA — so builds are genuinely reproducible, and any
toolchain/base-image/action change is an explicit, reviewable diff rather
than a silent drift the next time a floating tag moves.

**Evidence:** `app/go.mod:3` (go 1.26), `.github/workflows/ci.yml:23-25` (setup-go pinned to 1.26), `Dockerfile:2,11` (digest-pinned golang:1.26.5, distroless-debian12:nonroot), `.github/workflows/ci.yml:21,23,63,72,87` (first-party actions pinned to commit SHAs)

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

**Evidence:** `app/main_test.go:66-82` (security headers test), `app/main_test.go:84-99` (panic-recovery no-leak test), `.github/workflows/ci.yml:31-33` (go test -race -cover)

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

**Evidence:** `app/go.mod:1-5` (no require block), `.github/workflows/ci.yml:35-44` (gosec, govulncheck)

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
on every CI run, and `go.mod` pins to Go 1.26, an actively supported
toolchain release — so an end-of-life stdlib or toolchain would surface
immediately as scan findings or a stale pin. The zero-third-party-
dependency posture also means there is no vendored or abandoned
dependency that could silently age out of support.

**Evidence:** `app/go.mod:3` (go 1.26), `.github/workflows/ci.yml:41-44` (govulncheck)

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
rule permits inbound TCP 8443, and a second explicit allow rule permits
outbound DNS (53/udp+tcp) to the `kube-system` namespace only — nothing
else may leave the pod. The egress side and the port restriction on
ingress are a positive-allowlist boundary; the *ingress source* on 8443 is
intentionally left unrestricted (no `from:` selector) because this is a
deliberately public endpoint (see AC-22), not a defect. A deployment
sitting behind a dedicated ingress controller could tighten `from:` to
that controller's namespace; whether doing so would also need to account
for kubelet-originated liveness/readiness/startup probe traffic is
CNI-implementation-dependent and should be verified against the specific
CNI in use before adding that restriction.

**Evidence:** `k8s/networkpolicy.yaml:1-8` (default-deny-all), `k8s/networkpolicy.yaml:10-23` (allow-https-ingress, no source restriction), `k8s/networkpolicy.yaml:25-44` (allow-dns-egress)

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

**Evidence:** `k8s/deployment.yaml:77-79` (read-only tls mount), `k8s/deployment.yaml:80-84` (secret volume, mode 0440)

---

#### SC-13 — Cryptographic Protection

**Status:** Implemented
**Responsible role:** Customer (this repository)

The container image is built with `GOFIPS140=v1.0.0`, which pins the
build to a specific, versioned Go Cryptographic Module rather than the
floating `latest` alias (which tracks Go's in-development stdlib
snapshot and is explicitly documented as not validated). `go.mod`
additionally sets `godebug fips140=on` so the built binary defaults to
FIPS mode regardless of runtime environment variables. Whether `v1.0.0`
specifically corresponds to a certificate on NIST's CMVP validated-modules
list should be confirmed against the current CMVP listing before this is
cited as evidence of validation in a real submission; `GOFIPS140=certified`
is Go's own alias for "whatever the latest CMVP-certified version is" and
is the more future-proof choice if that mapping matters more than exact
version pinning.

**Evidence:** `Dockerfile:8` (GOFIPS140=v1.0.0), `app/go.mod:5` (godebug fips140=on), `app/main.go:48-50` (tls.Config MinVersion TLS 1.2)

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

**Evidence:** `k8s/deployment.yaml:77-79,80-84` (tls Secret mount)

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
filesystem is mounted read-only and no writable volume of any kind is
mounted — there is no PII/CUI or any other data-at-rest to protect, and
no location where it could accumulate even by accident.

**Evidence:** `k8s/deployment.yaml:45` (readOnlyRootFilesystem: true), `k8s/deployment.yaml:76-84` (volumes: tls only, no writable mount)

---

#### SC-39 — Process Isolation

**Status:** Implemented
**Responsible role:** Customer (this repository)

Each container runs as a dedicated non-root UID/GID (65532), with all
Linux capabilities dropped, privilege escalation disabled, and the
`RuntimeDefault` seccomp profile applied — collectively removing the
kernel primitives a process would need to escape its own execution
context or interfere with sibling processes on the node.

**Evidence:** `k8s/deployment.yaml:22-28` (pod securityContext), `k8s/deployment.yaml:43-47` (container securityContext)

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

**Evidence:** `.github/workflows/ci.yml:41-54` (govulncheck, trivy)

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

**Evidence:** `Dockerfile:11-15` (distroless nonroot final stage, no shell/package manager)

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

**Evidence:** `app/main.go:140-177` (withAccessLog), `app/main.go:119-128` (accessLogEntry fields)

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

**Evidence:** `.github/workflows/ci.yml:41-54` (govulncheck, trivy)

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

**Evidence:** `app/main_test.go:66-82` (TestSecurityHeadersPresent), `app/main_test.go:84-99` (TestPanicRecoveryReturns500WithoutLeakingDetail), `.github/workflows/ci.yml:31-33`

---

#### SI-7 — Software, Firmware, and Information Integrity

**Status:** Implemented
**Responsible role:** Customer (this repository)

Every image built from a push to `main` is signed with `cosign` using
keyless, OIDC-based sigstore signing, by digest rather than by the
mutable `:sha`-tag — no long-lived private signing key exists to be
stolen, and there's no tag-reassignment window between push and sign for
an attacker to exploit. Consumers can verify the signature against the
transparency log before deploying, detecting any tampering between build
and deployment.

**Evidence:** `.github/workflows/ci.yml:94-106` (cosign install and sign steps)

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

**Evidence:** `app/main.go:107-117` (withRecovery), `app/main_test.go:84-99` (verifies no leaked detail)

---

#### SI-12 — Information Management and Retention

**Status:** Hybrid
**Responsible role:** Shared — Customer (this repository) / Organization

The application's own log schema contains no application-supplied PII/CUI
by design — there is no user data of any kind to log in the first place.
`remote_addr` is the one field worth naming explicitly: an IP address is
a linkable identifier under NIST SP 800-122, retained here as an
operational/security-investigation field (correlating requests, spotting
abuse patterns), not because it's needed for the application's function.
For this specific system (no accounts, no CUI, a demo endpoint) the
practical sensitivity is low, but a real deployment's records-management
policy should still cover `remote_addr` retention/redaction explicitly
rather than assume the log is PII-free. The retention schedule and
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

**Evidence:** `Dockerfile:8` (CGO_ENABLED=0), `k8s/deployment.yaml:48-54` (resource requests/limits), `k8s/deployment.yaml:43-47` (securityContext)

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

**Evidence:** `app/go.mod:1-5` (no third-party dependencies), `.github/workflows/ci.yml:56-66` (SBOM generation)

---

#### SR-3 — Supply Chain Controls and Processes

**Status:** Implemented
**Responsible role:** Customer (this repository)

`go.mod` declares no third-party dependencies at all — the entire
application is Go standard library plus the Go/distroless toolchain,
which collapses the supply chain to just two digest-pinned, well-known
upstream sources (the Go toolchain and the distroless base image) rather
than a sprawling transitive dependency tree.

**Evidence:** `app/go.mod:1-5` (empty require list), `Dockerfile:2,11` (golang:1.26.5 and distroless-debian12:nonroot base images, both pinned by `@sha256` digest)

---

#### SR-4 — Provenance

**Status:** Implemented
**Responsible role:** Customer (this repository)

Every image build in CI generates an SPDX-format Software Bill of
Materials enumerating every component in the final image, uploaded as a
build artifact alongside the image itself, giving downstream consumers a
verifiable record of exactly what's inside.

**Evidence:** `.github/workflows/ci.yml:56-66` (SBOM generation and upload steps)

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

**Evidence:** `.github/workflows/ci.yml:96-106` (cosign sign step), `.github/workflows/ci.yml:56-66` (SBOM as tamper-evidence baseline)

---

#### SR-10 — Inspection of Systems or Components

**Status:** Implemented
**Responsible role:** Customer (this repository)

Every built artifact is inspected before it can be distributed: `gosec`
inspects the source, `govulncheck` inspects the dependency/stdlib
surface, and `trivy` inspects the assembled container image — three
independent inspection passes on every single push and pull request, not
a periodic or sampled check.

**Evidence:** `.github/workflows/ci.yml:35-54` (gosec, govulncheck, trivy)

---

#### SR-11 — Component Authenticity

**Status:** Implemented
**Responsible role:** Customer (this repository)

The SBOM provides a verifiable enumeration of every component's identity
and version in the final image, and the `cosign` signature (applied to
the pushed image's digest, not its mutable tag — see SI-7) lets a
consumer who deploys `ghcr.io/<repo>@<that digest>` cryptographically
verify it's the exact image this pipeline built. That verifiability does
not currently extend to `k8s/deployment.yaml`, which references the
locally-built `hello-fedramp:latest` tag (this repository's existing
local-dev convention, see README) rather than the signed
`ghcr.io/<repo>@sha256:...` artifact — so as committed, nothing in `k8s/`
gives a cluster operator a way to confirm the *deployed* image matches
the *signed* one. Closing that gap requires either a kustomize `images:`
override pointing at the signed digest before `kubectl apply`, or an
admission-controller policy that verifies the cosign signature at deploy
time (see SR-9), neither of which this repository currently implements.

**Evidence:** `.github/workflows/ci.yml:56-66` (SBOM), `.github/workflows/ci.yml:96-106` (cosign sign by digest), `k8s/deployment.yaml:38` (image: hello-fedramp:latest — not the signed digest)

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

## Appendix A: Plan of Action and Milestones (POA&M)

| Weakness | Control | Severity | Remediation Plan | Target Date | Status |
|---|---|---|---|---|---|
| — | — | — | — | — | — |

No open findings are tracked here because this is a reference artifact
built fresh rather than an operating system with assessment history. In a
real deployment, this table tracks every open finding from the CI security
gates (`gosec`, `govulncheck`, `trivy`) that isn't remediated before the
next scheduled review, plus any finding from a formal 3PAO assessment —
not findings invented for this document.

## Appendix B: Continuous Monitoring Plan

- **Automated scanning cadence:** `gosec` (SAST), `govulncheck`
  (dependency/stdlib vulnerability scanning), and `trivy` (container image
  scanning) run on every push to `main` and every pull request — not on a
  fixed calendar, but on every code change, which is stricter than a
  typical monthly/quarterly ConMon scan cadence for the slice of the
  baseline they cover.
- **Recommended manual review:** run `govulncheck`/`trivy` against the
  most recently built image at least monthly even if no code has changed,
  since new CVEs are disclosed against unchanged code (the Go standard
  library, the distroless base image) on their own schedule, independent
  of this repository's commit activity.
- **Recommended reassessment cadence:** review this SSP annually, and
  immediately upon any material architecture change (new dependency,
  new exposed route, new network path, base image family change).
- **Explicitly out of scope for this document:** POA&M integration with an
  organizational tracking system, formal ConMon reporting to an
  Authorizing Official, and 3PAO-conducted annual assessments — all of
  which are Inherited from the organizational program that would exist
  around a real deployment of this system, per the Scope and Honesty
  Caveat at the top of this document.
