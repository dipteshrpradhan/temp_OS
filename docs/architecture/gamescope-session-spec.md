# Gamescope Wayland Session Integration Specification

- **Owner:** Person B — Gaming Graphics & Compatibility Lead
- **Reviewers:** Person A — Platform Lead; Person C — QA, Monitoring & Release
- **Status:** Draft — Pending Technical Review
- **Milestone:** M2
- **Last Updated:** 2026-10-22

## 1. Purpose and Scope

This document specifies the proposed architecture and implementation-readiness requirements for a Gamescope-based gaming session in THELKA OS.

The objective is to define the session's responsibilities, interfaces, privilege boundaries, validation requirements, and implementation dependencies before runtime development begins.

This document is a design specification, not evidence that the proposed session has been implemented or tested.

### 1.1 Design goals

- Provide a dedicated gaming-session experience using Gamescope where the selected platform supports it.
- Keep the gaming session running as a non-root user.
- Define clear boundaries between platform services, user-session services, and graphics components.
- Investigate graphics features and device access without assuming universal hardware or driver support.
- Establish test evidence and ownership before implementation.
- Preserve compatibility with the architecture decisions and platform interfaces approved by the project.

### 1.2 Out of scope

This specification does not define or implement:

- Systemd service units, launch scripts, wrappers, or session-switching code.
- Package manifests, image recipes, or display-manager configuration.
- NVIDIA driver packaging or Proton compatibility policy.
- Audio tuning, GameMode configuration, or performance tuning.
- Production hardware-validation results.

### 1.3 Current implementation status

The Gamescope session is a proposed M2 component. Production implementation remains gated by the approvals and dependencies in TASK-012.

All technical matrix entries in this document initially have the status **Unverified**. A research citation alone does not prove that a feature works in the selected THELKA OS configuration.

## 2. Architecture Context

### 2.1 Conceptual session topology

The following is a conceptual model, not an approved runtime design.

1. The platform provides boot, login, user identity, session supervision, and access to the appropriate display and input devices.
2. A session-launch mechanism starts the gaming session under the logged-in user's identity.
3. Gamescope provides the proposed gaming display environment.
4. A game or gaming client runs within the supported session environment and uses its graphics API and driver stack.
5. The platform and session supervisor manage shutdown, failure handling, and any supported transition to the secondary desktop session.

The exact launch mechanism, seat ownership, device-access mechanism, and transition behavior remain unresolved.

### 2.2 Conceptual graphics path

A possible graphics path is:

Game or gaming client → graphics API → graphics driver → kernel graphics subsystem → display hardware.

Gamescope participates in the display and composition path. The exact path depends on the game's API, driver, buffer-sharing mechanisms, synchronization support, display configuration, and whether direct scanout is available.

The diagram is illustrative. It does not imply that all games use Vulkan natively, that all DirectX workloads follow the same translation path, or that Gamescope always composites every frame.

### 2.3 Proposed service boundaries

| Component or responsibility | Proposed classification | Rationale and unresolved interface |
|---|---|---|
| Boot and platform initialization | System service or platform-managed process | Owned by Person A; exact implementation depends on the approved base. |
| Login and seat management | Platform-managed system/session component | Must establish user identity, session ownership, and device-access rules. Person A must define the interface. |
| Gaming session launcher | User-session service or platform-managed session entry point | Must start the session under the user's identity. The final mechanism is not yet selected. |
| Gamescope | User-session process | Provides the proposed gaming display environment for the logged-in user. |
| Game or gaming client | User-session process | Runs with the user's identity and accesses the graphics stack through supported interfaces. |
| Monitoring and test collection | Classification to be confirmed with Person C | Must not require unrestricted privileges merely to collect ordinary session diagnostics. |
| Session shutdown and switching | Ownership to be agreed between Person A and Person B | Must coordinate session teardown, seat ownership, and transition to the secondary desktop. |

**Security invariant:** the gaming session must not run as root. Any required privileged operation must be separately justified, minimized, and assigned to an appropriate platform component. This requirement does not establish that every graphics operation is currently available to an unprivileged session.

## 3. Requirements-to-Evaluate Matrix

Every item below is an investigation requirement. A status may change only when the assigned owner records supporting evidence.

| Area | Verification question | Verification method | Evidence required to pass | Owner | Status |
|---|---|---|---|---|---|
| Direct KMS scanout | Under what hardware, driver, and display conditions can Gamescope use direct scanout? What happens when it cannot? | Review upstream documentation and applicable implementation details; define a supported test on the chosen platform. | Documented prerequisites, observable test criteria, and results for the selected configuration. | Person B | Unverified |
| Zero-copy buffer paths | Can the intended graphics path share buffers without an additional copy, and under which conditions? | Examine the selected buffer-sharing and graphics-driver path; identify supported instrumentation or diagnostic evidence. | Evidence identifying the tested path and its limitations; do not infer zero-copy solely from successful rendering. | Person B | Unverified |
| Explicit synchronization | Which protocol, compositor, driver, and version combinations are required for correct synchronization? | Review protocol and driver documentation, then define compatibility and runtime checks. | Version requirements, capability checks, and test evidence for the selected combination. | Person B | Unverified |
| Tearing control | Is the relevant tearing-control protocol supported by the chosen compositor, display stack, and hardware? | Verify protocol support and document a test that distinguishes advertised capability from actual behavior. | Protocol/capability evidence and results from an appropriate supported test environment. | Person B | Unverified |
| Capabilities | Does the session require `CAP_SYS_NICE` or another Linux capability? If so, what operation requires it, and can the need be eliminated or narrowly delegated? | Review process requirements and upstream documentation; inspect the intended execution model and permissions. | Per-capability justification, evidence of necessity, and a reviewed least-privilege proposal if required. | Person B, with Person A | Unverified |
| DRM master and DRM lease acquisition | Which component owns DRM master or creates any required lease, and can the intended session obtain the required display access? | Review DRM/KMS and seat-management interfaces; test only in an approved environment. | Documented ownership model, access prerequisites, and observed results for the selected configuration. | Person A, with Person B | Unverified |
| DRM and input device access | How will the session obtain authorized GPU and input-device access without running as root? | Compare candidate permission and device-broker mechanisms; inspect the selected platform's behavior. | Defined access-control model, ownership boundaries, and successful authorization tests. | Person A | Unverified |
| Seat management | Which component acquires, supervises, and releases the seat? How is device access revoked or transferred? | Review candidate login/session architectures and the selected base's supported interfaces. | Agreed seat-ownership contract, lifecycle behavior, and validation cases. | Person A | Unverified |
| Session switching | How can the user switch between the gaming session and the secondary desktop session without conflicting session ownership? | Define the state transitions, failure cases, and interface contract; review with Person A and Person C. | Approved transition model and test cases covering launch, return, failure, and cleanup. | Person A, with Person B and Person C | Unverified |

A failed or unavailable capability is not automatically a defect. The specification must distinguish mandatory requirements from optional optimizations and record an acceptable fallback where one exists.

## 4. Privilege and Device-Access Analysis

The selected architecture must preserve the non-root requirement while ensuring that graphics and input access are authorized by the platform.

Candidate mechanisms below are investigation options, not recommendations that have already been validated.

| Option | Potential role | Assumptions and limitations to investigate |
|---|---|---|
| Platform-managed login and seat permissions | Grant authorized access to devices associated with the active session. | Depends on the selected login and seat-management stack, device permissions, and session lifecycle. |
| A narrowly scoped system component or broker | Perform a specific privileged operation on behalf of an authorized user session. | Requires a defined interface, authorization checks, failure handling, and a justified privilege boundary. |
| Service or executable capabilities | Grant a limited capability where a documented operation genuinely requires it. | Must identify the exact requirement, assess whether an alternative exists, and verify the effects of granting it. No capability is prescribed by this specification. |
| Direct device access by the user session | Allow access through permissions and ownership established by the platform. | Must verify that the required GPU and input operations work without inappropriate privilege escalation. |
| DRM master or DRM lease managed by the platform | Coordinate display ownership where required by the selected architecture. | Acquisition, delegation, and release semantics must be verified. The gaming process must not be assumed to acquire display ownership independently. |

### 4.1 Required security properties

- The gaming process runs as the logged-in user, not root.
- Privileged responsibilities are separated from ordinary rendering and game execution.
- Device access is authorized and limited to the intended session.
- Session termination and failure do not leave unauthorized device access or stale ownership behind.
- Any capability grant has a documented technical justification and security review.
- Diagnostics avoid collecting unnecessary sensitive user or application data.

The implementation mechanism cannot be selected until Person A documents the platform's login, seat, service-supervision, and device-permission interfaces.

## 5. Platform and Validation Interfaces

### 5.1 Interfaces required from Person A

| Interface | Required definition | Owner | Status |
|---|---|---|---|
| Platform foundation | Approved platform and relevant runtime assumptions following DEC-001 and DEC-002. | Person A | Requested |
| Login and session entry | How the user enters the gaming session and which component owns session launch. | Person A | Requested |
| Seat and device access | The selected seat-management model and authorized GPU/input-device access mechanism. | Person A | Requested |
| User-session supervision | How session processes are started, supervised, stopped, and cleaned up. | Person A | Requested |
| Secondary desktop integration | The interface for handoff to and from the secondary desktop session under DEC-004. | Person A | Requested |
| Recovery behavior | Expected behavior when the launcher, Gamescope, or the session fails. | Person A, with Person C | Requested |

### 5.2 Validation inputs required from Person C

| Input | Required definition | Owner | Status |
|---|---|---|---|
| Test environment | What the VM and CI environments can realistically validate. | Person C | Requested |
| Native hardware boundary | Which requirements need native Linux hardware and why. | Person C, with Person B | Requested |
| Evidence format | How test commands, logs, environment details, results, and failures are recorded. | Person C | Requested |
| Acceptance and release gates | Which checks are mandatory and what constitutes a pass, failure, or blocked result. | Person C | Requested |
| Failure and recovery tests | Required cases for failed launch, process exit, lost device access, and session teardown. | Person C, with Person A and Person B | Requested |

A `Requested` interface is not an agreed interface. Update its status only after the responsible owner provides or approves the definition.

## 6. Architecture Decisions and Provisional Assumptions

The following decisions remain pending. This specification does not approve or replace them.

### DEC-001 — Platform foundation

The approved platform affects service supervision, image composition, rollback, runtime dependencies, and the method used to deliver graphics components.

Until DEC-001 is approved, platform-specific service definitions and packaging assumptions remain provisional.

### DEC-002 — Upstream ecosystem

The selected upstream ecosystem affects package versions, driver availability, Gamescope integration, update cadence, and the effort needed to maintain compatible graphics components.

The specification must not prescribe a universal driver or library version without validating the chosen ecosystem and the requirements of the selected Gamescope build.

### DEC-004 — Secondary desktop session

The secondary desktop choice affects login/session ownership, seat handoff, display-manager integration, and the transition between desktop and gaming experiences.

The session-switching design remains provisional until DEC-004 and the associated Person A interfaces are agreed.

### 6.1 Relationship to the M1 prototype

The M1 minimal image and headless VM prototype must be accepted before runtime implementation proceeds into M2.

VM results can validate only the behaviors represented by that environment. They must not be presented as proof of native GPU driver functionality, direct scanout, VRR, or physical display behavior unless the test environment genuinely exercises those capabilities.

## 7. Implementation-Readiness Breakdown

These are proposed follow-on work items, not assigned task IDs. Their execution remains subject to the gate in TASK-012.

1. **Confirm the platform session and device-access contract**
   - Dependency: DEC-001 and DEC-002 approvals, plus Person A's interface definitions.
   - Deliverable: agreed login, seat, device-access, and user-session supervision interfaces.

2. **Validate the Gamescope graphics requirements**
   - Dependency: chosen platform and driver stack, plus an agreed validation plan.
   - Deliverable: evidence-backed support matrix covering synchronization, display features, buffer paths, and capability requirements.

3. **Design the user-session lifecycle and recovery behavior**
   - Dependency: platform session contract and agreed process-supervision model.
   - Deliverable: reviewed lifecycle design covering startup, shutdown, failure, and cleanup.

4. **Integrate the gaming session with the platform**
   - Dependency: M1 prototype accepted, DEC-001/002/004 approved, interface contracts documented, and the specification signed off.
   - Deliverable: implementation of the approved session entry and supervision model.

5. **Validate session behavior and release readiness**
   - Dependency: an implementation suitable for testing and Person C's approved validation plan.
   - Deliverable: test results, documented limitations, failure/recovery evidence, and release-gate status.

These items must not duplicate or assume the outputs of TASK-010 or TASK-011. Task IDs are assigned separately by the project lead.

## 8. Risk Register

| Risk | Impact | Mitigation | Owner |
|---|---|---|---|
| Pending architecture decisions change the session model. | Rework of the service and packaging design. | Keep base-specific choices provisional until decisions are approved. | Person A |
| The unprivileged session cannot obtain required device access. | Gaming session may not start or may lack display/input functionality. | Verify the selected seat and permission model; investigate alternatives before implementation. | Person A |
| A graphics feature is assumed to be universally available. | Incorrect compatibility claims or fragile behavior. | Record prerequisites, evidence, fallbacks, and status in the requirements matrix. | Person B |
| VM tests are mistaken for native graphics validation. | False confidence in hardware compatibility. | Identify environment limitations in every relevant test result. | Person C |
| Session switching leaves conflicting ownership or stale processes. | Failed transitions or unstable display sessions. | Define lifecycle and recovery cases before runtime implementation. | Person A |
| Privilege grants expand unnecessarily. | Increased security exposure. | Require documented justification, least privilege, and review for every proposed grant. | Person A, with Person B |
| Graphics stack updates invalidate earlier findings. | Regression or loss of a previously supported feature. | Record relevant software versions and define regression checks. | Person B, with Person C |

## 9. Open Questions

1. Which candidate login and seat-management arrangement best fits the approved platform?
2. What device permissions and session ownership model does that arrangement provide?
3. Is any Linux capability required for the selected Gamescope execution model, and can the requirement be eliminated or narrowly delegated?
4. Under what conditions can the selected graphics stack use direct scanout, zero-copy paths, explicit synchronization, and tearing control?
5. Which graphics requirements can be validated in the M1 VM prototype, and which require native Linux hardware?
6. How will session failure, shutdown, and transitions to the secondary desktop be supervised?
7. Which version constraints are actually necessary for the selected platform and Gamescope build?
8. What evidence is sufficient for Person C to mark each requirement as passed, failed, or blocked?

Each question must be resolved, accepted as a documented limitation, or explicitly carried forward as a blocker before the relevant implementation item proceeds.

## 10. Review and Approval

### Required reviewers

- **Person B:** graphics architecture, Gamescope behavior, synchronization, and requirements evidence.
- **Person A:** platform integration, login/session ownership, device access, and privilege boundaries.
- **Person C:** testability, evidence quality, failure handling, and release gates.

### Completion conditions

- All nine requirements-matrix rows contain the required fields.
- Unverified behavior is clearly distinguished from documented behavior and observed test results.
- Person A's platform interfaces and Person C's validation requirements are recorded with explicit statuses.
- DEC-001, DEC-002, and DEC-004 remain accurately represented as pending until formally approved.
- Follow-on items have dependencies but no invented task IDs.
- The specification has been reviewed and its sign-off or outstanding blockers are recorded in the project handoff record.

**Current outcome:** Draft prepared for technical review. No runtime implementation or native Linux hardware validation is claimed.
