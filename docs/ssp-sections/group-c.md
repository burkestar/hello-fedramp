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

**Evidence:** `.github/workflows/ci.yml:38-41` (govulncheck), `.github/workflows/ci.yml:46-51` (trivy); CSP maintenance records — N/A, inherited.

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

**Evidence:** `.github/workflows/ci.yml:38-41` (govulncheck), `.github/workflows/ci.yml:46-51` (trivy, exit-code 1 on findings); CSP hardware SLA — N/A, inherited.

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
this system to which access could be restricted. The only writable storage
the container ever touches is a size-limited `emptyDir` scratch volume
that is destroyed with the pod (`k8s/deployment.yaml:79-80,86-88`), which
is not "media" in the sense this control addresses.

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
read-only (`k8s/deployment.yaml:44`), and its one writable path is a
16Mi `emptyDir` (`k8s/deployment.yaml:79-80,86-88`) that never persists
past the pod's lifecycle — it is not a media storage location subject to
this control.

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
a shell or package manager (`Dockerfile:9`, distroless nonroot base),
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
across cluster nodes, `k8s/deployment.yaml:28-34`), which is an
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
