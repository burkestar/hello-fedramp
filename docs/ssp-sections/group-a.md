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

**Evidence:** `k8s/deployment.yaml:21-27` (pod securityContext), `k8s/deployment.yaml:42-46` (container securityContext), `k8s/serviceaccount.yaml:6` (automountServiceAccountToken: false), `k8s/namespace.yaml:5-8` (Pod Security Admission restricted)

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

**Evidence:** `app/main.go:39` (handler chain wraps every route in withAccessLog), `app/main.go:140-159` (withAccessLog implementation)

#### AU-3 — Content of Audit Records

**Status:** Implemented
**Responsible role:** Customer (this repository)

Each audit record is a JSON object carrying timestamp, a per-request
random request ID, HTTP method, path, response status, duration, remote
address, and user agent — covering what event occurred, when, its outcome
(status code), and the source of the request, satisfying the required
audit-record content elements for this system's scope.

**Evidence:** `app/main.go:119-128` (accessLogEntry struct), `app/main.go:146-155` (fields populated per request)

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

**Evidence:** `k8s/deployment.yaml:44` (readOnlyRootFilesystem: true — no local log storage exists to exhaust)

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

**Evidence:** `app/main.go:156-158` (best-effort log write with no failure-path handling — logging failures are not surfaced by the application itself)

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

**Evidence:** `app/main.go:156-157` (json.Marshal → single-line structured JSON, machine-parseable by design)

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

**Evidence:** `app/main.go:147` (`Time: start.UTC().Format(time.RFC3339Nano)`)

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

**Evidence:** `k8s/deployment.yaml:44` (readOnlyRootFilesystem: true), `k8s/deployment.yaml:45-46` (capabilities drop: ALL)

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

**Evidence:** `app/main.go:157` (logs are written to stdout only via logger.Println; no retention configuration exists in this repository)

#### AU-12 — Audit Record Generation

**Status:** Implemented
**Responsible role:** Customer (this repository)

Audit-record generation is centralized in one middleware function applied
to the full route set, so generation is both complete (every request
produces exactly one record) and consistent (identical schema for every
route). There is no per-handler opt-in/opt-out — `helloHandler`,
`healthzHandler`, and `readyzHandler` are all wrapped identically at the
point where the server's handler chain is constructed.

**Evidence:** `app/main.go:39` (`withRecovery(withSecurityHeaders(withAccessLog(logger, newMux())))`), `app/main.go:140-159` (withAccessLog)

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

**Evidence:** `.github/workflows/ci.yml:31-34` (gosec), `.github/workflows/ci.yml:36-39` (govulncheck), `.github/workflows/ci.yml:44-49` (trivy, exit-code 1 on HIGH/CRITICAL)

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

**Evidence:** `.github/workflows/ci.yml:3-6` (triggers on every push and pull_request), `.github/workflows/ci.yml:36-49` (govulncheck + trivy scans)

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
