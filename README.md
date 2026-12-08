<div align="center">

# SAMS

### Smart Attendance Management System

**Secure · Scalable · Offline-First · Privacy-Aware**

A smart attendance management platform designed for educational institutions using mobile biometric authentication, account-based identity verification, dynamic QR codes, cryptographic verification and asynchronous data synchronization.

[![Java](https://img.shields.io/badge/Java-25-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white)](https://openjdk.org/)
[![Spring Boot](https://img.shields.io/badge/Spring_Boot-4.1.3-6DB33F?style=for-the-badge&logo=springboot&logoColor=white)](https://spring.io/projects/spring-boot)
[![React](https://img.shields.io/badge/React-61DAFB?style=for-the-badge&logo=react&logoColor=black)](https://react.dev/)
[![React Native](https://img.shields.io/badge/React_Native-20232A?style=for-the-badge&logo=react&logoColor=61DAFB)](https://reactnative.dev/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-17-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![Redis](https://img.shields.io/badge/Redis-7-DC382D?style=for-the-badge&logo=redis&logoColor=white)](https://redis.io/)
[![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![Maven](https://img.shields.io/badge/Maven-C71A36?style=for-the-badge&logo=apachemaven&logoColor=white)](https://maven.apache.org/)
[![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)](https://github.com/features/actions)

![Status](https://img.shields.io/badge/Project_Status-Under_Development-orange?style=flat-square)
![Architecture](https://img.shields.io/badge/Architecture-Modular_Monolith-blue?style=flat-square)
![Approach](https://img.shields.io/badge/Approach-Offline_First-success?style=flat-square)
![Security](https://img.shields.io/badge/Security-By_Design-purple?style=flat-square)

[Overview](#-project-overview) •
[Architecture](#-system-architecture) •
[Workflows](#-end-to-end-workflows) •
[Installation](#-getting-started) •
[Security](#-security-architecture) •
[Roadmap](#-development-roadmap)

</div>


## 📑 Table of Contents

- [Project Overview](#-project-overview)
- [Problem Statement](#-problem-statement)
- [Proposed Solution](#-proposed-solution)
- [Project Objectives](#-project-objectives)
- [Key Features](#-key-features)
- [User Roles](#-user-roles)
- [Technology Stack](#-technology-stack)
- [System Architecture](#-system-architecture)
- [End-to-End Workflows](#-end-to-end-workflows)
- [Security Architecture](#-security-architecture)
- [Database Architecture](#-database-architecture)
- [Backend Architecture](#-backend-architecture)
- [API Specification](#-api-specification)
- [Repository Structure](#-repository-structure)
- [Getting Started](#-getting-started)
- [Testing Strategy](#-testing-strategy)
- [Performance Evaluation](#-performance-evaluation)
- [Deployment Strategy](#-deployment-strategy)
- [Troubleshooting](#-troubleshooting)
- [Development Roadmap](#-development-roadmap)
- [Research and Academic Information](#-research-and-academic-information)
- [Contributing](#-contributing)
- [License](#-license)


## 📖 Project Overview

SAMS (Smart Attendance Management System) is a security-oriented attendance management platform designed to modernize attendance recording, verification, monitoring and administration in educational institutions.

The system combines mobile biometric authentication, account-based identity verification, dynamic QR codes, secure data storage and offline-first synchronization to improve attendance integrity and reduce proxy attendance.

SAMS is designed to support institutions with limited classroom infrastructure and inconsistent internet connectivity without requiring dedicated biometric or IoT hardware in every classroom.

The project follows a modular monolithic architecture, allowing independent development of functional modules while maintaining a unified backend and database infrastructure.

> SAMS is currently under active development. The backend foundation and container infrastructure are configured. Attendance, security, mobile and administrative modules are being implemented incrementally.


## 🎯 Problem Statement

Traditional attendance management systems face several challenges:

- Time-consuming manual attendance recording.
- Proxy attendance and impersonation.
- Unauthorized modification of attendance records.
- Dependence on dedicated biometric hardware.
- Dependence on continuous internet connectivity.
- Difficulty managing attendance across multiple departments.
- Lack of centralized monitoring and reporting.
- Inadequate accountability for administrative changes.
- High infrastructure and maintenance costs.
- Limited integration between classroom and campus attendance.

Static QR-based attendance systems are vulnerable to QR sharing, replay and remote submission.

Biometric systems requiring dedicated classroom hardware may introduce substantial deployment and maintenance costs.

SAMS aims to address these challenges through a mobile-centric, secure and offline-capable architecture.


## 💡 Proposed Solution

SAMS proposes a multi-layered attendance verification mechanism combining:

1. User authentication.
2. Student-specific identity and classroom presence verification (mechanism to be finalized).
3. Native mobile biometric authentication.
4. Cryptographic verification of attendance challenges and records.
5. Time-sensitive dynamic QR codes.
6. Attendance session validation.
7. Duplicate and replay detection.
8. Encrypted offline attendance records.
9. Asynchronous server synchronization.
10. Tamper-evident audit logging.

The system is designed to support both online and offline attendance recording while reducing dependence on dedicated classroom hardware.

### Important Security Boundary

Mobile biometric authentication verifies that an enrolled biometric was successfully authenticated on a device.

It does not independently prove that the biometric belongs to a particular registered student.

Dynamic QR codes also do not independently guarantee physical classroom presence because real-time relay attacks remain possible.

SAMS permits students to sign in on any supported mobile device without permanent device registration, single-device restrictions or device approval. Native biometrics and dynamic QR codes alone cannot prevent a classmate from signing in with shared credentials and using their own enrolled biometric. A student-specific identity and presence verification mechanism independent of phone ownership is therefore a required design milestone. Until it is implemented and evaluated, proxy prevention is an objective, not a demonstrated guarantee.


## 🏆 Project Objectives

- Reduce proxy attendance and unauthorized attendance submissions.
- Minimize classroom infrastructure requirements.
- Support online and offline attendance operations.
- Support account access across mobile devices without device binding, while requiring student-specific verification for attendance.
- Protect attendance records against unauthorized modification.
- Provide centralized academic and attendance management.
- Support asynchronous and idempotent synchronization.
- Enable role-based access control.
- Maintain tamper-evident audit trails.
- Support institutional scalability.
- Protect student privacy.
- Evaluate security, performance and usability through experimental testing.


## ✨ Key Features

The following features represent the intended complete SAMS implementation.

### Authentication and Authorization

- Secure user authentication.
- Password hashing using Argon2id.
- Access and refresh token management.
- Role-based access control.
- Account activation and deactivation.
- Session expiration and revocation.
- Authentication rate limiting.
- Account-based multi-device sign-in and session revocation.

### Academic Management

- Institution management.
- Department and branch management.
- Academic year management.
- Semester management.
- Section management.
- Subject management.
- Faculty assignment.
- Student enrollment.
- Classroom management.
- Timetable management.

### Attendance Management

- Faculty-controlled attendance sessions.
- Dynamic QR code generation.
- Time-sensitive attendance challenges.
- Mobile biometric verification.
- Account-linked attendance requests with student-specific verification (planned).
- Duplicate attendance prevention.
- Attendance session expiration.
- Manual correction with authorization.
- Attendance history.
- Subject-wise attendance calculation.
- Student-wise attendance reporting.

### Offline Attendance

- Pre-provisioned attendance session authorization.
- Offline QR verification.
- Local encrypted attendance storage.
- Cryptographic record integrity and bounded offline account authorization (planned).
- Pending attendance submission queue.
- Automatic synchronization.
- Idempotent submission processing.
- Conflict detection and resolution.
- Server-side reconciliation.

### Administrative Dashboard

- Student and faculty management.
- Department and section management.
- Attendance analytics.
- Attendance percentage calculation.
- Low-attendance identification.
- Attendance correction approval.
- Report generation.
- Account and session management.
- Security monitoring.
- Audit log inspection.

### Campus Gate Integration

- Student identification using barcode scanning.
- Campus entry and exit events.
- Authorized scanner registration.
- Offline event queueing.
- Centralized synchronization.
- Campus-level attendance reporting.

Campus gate attendance is separate from classroom attendance and does not independently establish classroom presence. Gate scanners authenticate as system devices; no Gate Operator user role is required.


## 👥 User Roles

| Role | Responsibilities |
|---|---|
| Super Admin | Institution configuration and system administration |
| Department Admin | Manage academic data and users within the assigned department |
| HoD (Head of Department) | View student details, attendance records and academic reports across all years, semesters and sections of exactly one assigned department. No cross-department access. |
| Faculty | Attendance sessions and classroom attendance management |
| Student | Attendance submission and personal attendance history |
| Auditor | Authorized inspection of audit records |

### Role and Access Scope

```mermaid
flowchart TD
    A[Super Admin] --> B[Department Admin]
    A --> C[HoD]
    B --> D[Department academic administration]
    C --> E[All students in exactly one assigned department]
    F[Faculty] --> G[Assigned classes and subjects]
    H[Student] --> I[Own account and attendance]
    J[Auditor] --> K[Explicitly authorized audit records]
```

Department Admin and HoD are department-scoped roles. HoD access includes every student belonging to the assigned department, not merely students in a particular class or section. Each HoD account is assigned to exactly one department. Cross-department access is strictly prohibited for the HoD role, including direct API requests, searches, reports and exports. Faculty access is assignment-scoped. Student access is self-scoped. The backend enforces these boundaries on every request; administrative write permissions and auditor scope require explicit policy decisions. There is no Institution Admin or Gate Operator role.


### Department-Level Access Isolation

Each HoD account is associated with exactly one academic department. The HoD can view all students in that department across every academic year, semester and section, but cannot access student information from any other department. Viewing records does not automatically grant permission to modify them.

The backend will enforce role-based access control (RBAC) and department-based attribute checks (ABAC). The department scope must be derived from the authenticated account's server-side assignment, never trusted from a client-provided department ID. Apply the same scope to individual records, lists, searches, analytics, reports and exports. Unauthorized cross-department requests must be denied (HTTP 403, or HTTP 404 where resource concealment is appropriate).

```mermaid
flowchart TD
    A[Authenticated HoD] --> B[Resolve assigned department on server]
    B --> C{Requested student belongs to assigned department?}
    C -->|Yes| D[Allow authorized read access]
    C -->|No| E[Deny access]
```

| Example request by CSE HoD | Result |
|---|---|
| Any CSE student, year or section | Allowed |
| CSE attendance reports | Allowed |
| ECE or EEE student details | Denied |
| Reports or exports containing other departments | Denied or restricted to CSE |

## 🛠 Technology Stack

### Backend

| Technology | Purpose |
|---|---|
| Java | Backend programming |
| Spring Boot | Application framework |
| Spring MVC | REST API development |
| Spring JDBC | Database connectivity |
| Spring Data JPA | Data access abstraction |
| Hibernate | Object-relational mapping |
| Spring Security | Authentication and authorization |
| Bean Validation | Input validation |
| Spring Boot Actuator | Application monitoring |
| Maven | Build and dependency management |
| Flyway | Database migrations |
| HikariCP | Database connection management |

### Web Frontend

| Technology | Purpose |
|---|---|
| React | Component-based user interface |
| Vite | Frontend development and build tooling |
| JavaScript | Frontend application development |
| React Router | Client-side navigation |
| Tailwind CSS | Responsive styling |
| Redux Toolkit or equivalent | Shared application state |
| Fetch API / Axios | Backend API communication |

### Mobile Application

| Technology | Purpose |
|---|---|
| React Native | Cross-platform mobile development |
| TypeScript | Application development |
| Native Biometric APIs | Device biometric authentication |
| Android Keystore | Device-backed cryptographic keys |
| iOS Keychain / Secure Enclave | Protected key management where supported |
| SQLite | Local structured storage |
| Camera APIs | QR scanning |
| Network Information APIs | Connectivity detection |

### Database and Storage

| Technology | Purpose |
|---|---|
| PostgreSQL 17 | Primary relational database |
| Redis 7 | Cache and temporary security state |
| SQLite | Offline mobile data storage |
| Docker Volumes | Persistent container storage |

### DevOps and Infrastructure

| Technology | Purpose |
|---|---|
| Git | Distributed version control |
| GitHub | Source code hosting |
| GitHub Codespaces | Cloud development environment |
| Docker | Application containerization |
| Docker Compose | Multi-container orchestration |
| GitHub Actions | Planned CI/CD automation |
| Nginx | Planned reverse proxy |
| HTTPS / TLS | Secure network communication |
| Kubernetes | Optional future scaling infrastructure |

### Testing and Development Tools

| Tool | Purpose |
|---|---|
| JUnit | Automated Java testing |
| Mockito | Unit testing with mocks |
| Testcontainers | Integration testing |
| Postman | REST API testing |
| OWASP ZAP | Authorized application security testing |
| JMeter / k6 | Load and performance testing |
| Android Studio | Android application development |
| VS Code / IntelliJ IDEA | Development environment |


## 🏗 System Architecture

SAMS follows a client-server architecture with a modular monolithic backend.

```mermaid
flowchart TB

    subgraph Clients
        A[Admin Web Application]
        B[Faculty Web or Mobile Application]
        C[Student Mobile Application]
        D[Automated Campus Gate Scanner]
    end

    subgraph EntryLayer
        E[HTTPS and Reverse Proxy]
        F[REST API]
        G[Authentication and Authorization]
    end

    subgraph Backend
        H[User Management]
        I[Academic Management]
        J[Attendance Engine]
        K[Student Identity Verification]
        L[QR Security Module]
        M[Offline Sync Module]
        N[Audit Module]
        O[Reporting Module]
    end

    subgraph DataLayer
        P[(PostgreSQL)]
        Q[(Redis)]
    end

    A --> E
    B --> E
    C --> E
    D --> E

    E --> F
    F --> G

    G --> H
    G --> I
    G --> J
    G --> K

    J --> L
    J --> M
    J --> N
    J --> O

    H --> P
    I --> P
    J --> P
    K --> P
    M --> P
    N --> P
    O --> P

    L --> Q
    J --> Q
    G --> Q
```

### Architectural Principles

- Separation of concerns.
- Modular application design.
- Stateless APIs where appropriate.
- Explicit state management for attendance sessions.
- Secure communication.
- Centralized authorization.
- Transactional data consistency.
- Offline-first mobile operations.
- Idempotent synchronization.
- Least-privilege access.
- Observable application behaviour.

### Current Docker Architecture

```mermaid
flowchart LR

    A[Windows Host] -->|localhost:8080| B

    subgraph Docker_Compose
        subgraph Private_Network
            B[Spring Boot Backend]
            C[(PostgreSQL 17)]
            D[(Redis 7)]

            B -->|postgres:5432| C
            B -->|redis:6379| D
        end

        C --> E[(PostgreSQL Volume)]
        D --> F[(Redis Volume)]
    end

    A -. localhost:5432 .-> C
    A -. localhost:6379 .-> D
```

Docker Compose creates an internal network through which the backend communicates with PostgreSQL and Redis using their service names.

The published database and backend ports are restricted to the local host in the current development configuration.

---

## 🔄 End-to-End Workflows

The workflows below describe the proposed complete system.

### 1. Institution Initialization

```mermaid
flowchart TD
    A[Super Admin Login] --> B[Create Institution]
    B --> C[Create Departments and Assign Department Admins and HoDs]
    C --> D[Department Admin Configures Academic Years]
    D --> E[Create Semesters and Sections]
    E --> F[Register Faculty]
    F --> G[Register Students]
    G --> H[Create Subjects]
    H --> I[Assign Faculty]
    I --> J[Configure Timetable]
    J --> K[Institution Ready]
```

The Super Admin creates departments and assigns department-level roles. Each Department Admin configures academic data within their assigned department before attendance operations begin.

### 2. Student Registration

1. Department Admin creates or imports student records within the assigned department.
2. A unique registration number is assigned.
3. Academic department, semester and section are mapped.
4. Student activates the account.
5. Student creates or updates the initial password.
6. Student authenticates through the mobile application.
7. Student may sign in on any supported mobile device using account credentials.
8. The application establishes an account session and retrieves authorized academic information.
9. Attendance requires student-specific verification independent of phone ownership.

### 3. Account Sign-in and Attendance Identity

```mermaid
sequenceDiagram
    participant S as Student
    participant M as Any Supported Mobile Device
    participant B as Backend
    S->>M: Enter account credentials
    M->>B: Authenticate account
    B-->>M: Account session
    Note over M,B: No permanent device registration or approval
    S->>M: Request attendance
    M->>B: Student-specific identity evidence and QR challenge
    B->>B: Verify account, identity, eligibility and challenge
    B-->>M: Confirm, reject or require review
```

The identity evidence mechanism is not yet selected or implemented. Native mobile biometrics can protect local app access but cannot establish the student's identity on an arbitrary phone. Local cryptographic keys may protect cached data; they do not restrict which phone a student can use. Offline capture requires prior account authentication and valid cached authorization on the phone being used; first-time offline login is not assumed to work.

### 4. Faculty Attendance Session

1. Faculty authenticates.
2. Faculty selects an assigned subject and section.
3. The system verifies faculty authorization.
4. The timetable and attendance eligibility are checked.
5. An attendance session is created.
6. The server generates an authorized QR challenge.
7. A dynamic QR code is displayed.
8. The challenge refreshes periodically.
9. Eligible students submit attendance.
10. Faculty closes the session.
11. Attendance totals are finalized.
12. An audit event is recorded.

```mermaid
flowchart TD
    A[Faculty Authentication] --> B[Select Class]
    B --> C{Authorized?}

    C -->|No| D[Reject Request]
    C -->|Yes| E[Create Attendance Session]

    E --> F[Generate Signed QR Challenge]
    F --> G[Display Dynamic QR]
    G --> H[Accept Attendance Requests]
    H --> I{Session Active?}

    I -->|Yes| F
    I -->|No| J[Close Session]

    J --> K[Finalize Attendance]
    K --> L[Generate Report]
```

The proposed QR refresh interval is approximately three seconds.

The final interval must be selected after evaluating camera scanning reliability, usability, network latency and replay resistance.

### 5. Online Student Attendance

```mermaid
sequenceDiagram
    participant S as Student
    participant M as Mobile App
    participant B as Backend
    participant R as Redis
    participant D as PostgreSQL
    S->>M: Sign in on any supported phone
    S->>M: Local biometric authentication where supported
    S->>M: Scan dynamic QR
    M->>B: Account session, QR and student-specific identity evidence
    B->>B: Verify account, identity, QR and attendance eligibility
    B->>R: Validate freshness and replay state
    B->>D: Record attendance only if verification succeeds
    D-->>B: Transaction result
    B-->>M: Confirm, reject or flag for review
```

Student-specific identity and physical presence evidence remain unresolved design requirements. The above flow is a target architecture, not an implemented verification protocol.

#### Server-Side Verification

The attendance engine must verify:

- Valid user authentication.
- Active student account.
- Student-specific identity evidence independent of device ownership.
- Classroom presence evidence under the selected anti-proxy policy.
- QR authenticity and integrity.
- Challenge freshness.
- Active attendance session.
- Student enrollment.
- Department and section eligibility.
- Duplicate attendance constraints.
- Replay prevention.
- Applicable attendance policies.

The attendance record is confirmed only after successful database commitment.

QR challenges may be shared by eligible students in the same class.

Replay detection must therefore use student-specific or request-specific identifiers rather than globally consuming the shared QR challenge after the first successful scan.

### 6. Offline Attendance Workflow

Offline attendance requires authorized session information and verification keys to be provisioned before connectivity is lost.

A faculty-side offline session mechanism must use bounded, server-authorized credentials and locally available session information.

```mermaid
flowchart TD
    A[Previously Provisioned Session] --> B[Faculty Starts Authorized Offline Session]
    B --> C[Display Signed Dynamic QR]
    C --> D[Student Opens Mobile App]

    D --> E{Network Available?}

    E -->|Yes| F[Online Attendance]
    E -->|No| G[Offline Verification]

    G --> H[Local Biometric Authentication and Cached Account Authorization]
    H --> I[Scan QR Code]
    I --> J[Verify QR Signature Locally]
    J --> K{Locally Valid?}

    K -->|No| L[Reject Submission]
    K -->|Yes| M[Capture Provisional Account-linked Evidence]

    M --> N[Encrypt Local Attendance Record]
    N --> O[Store Pending Record]
    O --> P[Connectivity Restored]
    P --> Q[Synchronize with Backend]

    Q --> R{Server Validation Successful?}
    R -->|Yes| S[Confirm Attendance]
    R -->|No| T[Reject or Flag for Review]
```

#### Offline Attendance Record

A local pending record may contain:

- Unique attendance event ID.
- Student identifier.
- Account authorization reference.
- Attendance session identifier.
- QR challenge payload.
- QR signature.
- Student-specific identity evidence reference, where supported by the final offline design.
- Local capture timestamp.
- Key identifier.
- Synchronization state.
- Record version.

Offline records remain provisional until authoritative server-side validation. If adequate identity or presence evidence cannot be collected offline, attendance must remain pending review or be rejected, rather than automatically confirmed. No permanent student-device association is required.

Device clocks are not treated as fully trusted.

Offline acceptance requires explicit handling of clock drift, key expiration, revocation, session authorization and the maximum permitted offline duration.

### 7. Asynchronous Synchronization

```mermaid
sequenceDiagram
    participant M as Mobile Application
    participant L as Local Database
    participant B as Backend
    participant D as PostgreSQL

    M->>L: Read pending records
    L-->>M: Pending attendance events
    M->>B: Submit synchronization batch

    loop Each attendance event
        B->>B: Verify signatures and eligibility
        B->>D: Check unique event and attendance constraints

        alt Valid new event
            B->>D: Commit attendance
        else Duplicate event
            B->>B: Return existing result
        else Invalid event
            B->>B: Record rejection or review state
        end
    end

    B-->>M: Individual event results
    M->>L: Update synchronization states
```

#### Synchronization States

```mermaid
stateDiagram-v2
    [*] --> Pending
    Pending --> Syncing
    Syncing --> Confirmed
    Syncing --> Pending: Temporary failure
    Syncing --> Rejected: Invalid record
    Syncing --> UnderReview: Conflict
    UnderReview --> Confirmed
    UnderReview --> Rejected
    Confirmed --> [*]
    Rejected --> [*]
```

Synchronization retries must not create duplicate attendance records.

The backend should enforce idempotency through persistent unique identifiers and database constraints.

### 8. Campus Gate Attendance

```mermaid
flowchart LR
    A[Student ID Card] --> B[Barcode Scanner]
    B --> C[Authorized Automated Gate Device]
    C --> D{Connectivity Available?}

    D -->|Yes| E[Backend API]
    D -->|No| F[Local Event Queue]

    F --> G[Asynchronous Sync]
    G --> E
    E --> H[(Campus Entry and Exit Records)]
```

Campus gate events and classroom attendance events are maintained as distinct record types.

### 9. Attendance Reporting

```mermaid
flowchart TD
    A[Verified Attendance Records] --> B[Attendance Aggregation]
    B --> C[Student-wise Reports]
    B --> D[Subject-wise Reports]
    B --> E[Section-wise Reports]
    B --> F[Department-wise Reports]
    B --> G[Institution Analytics]
```

Attendance percentage:

```text
Attendance Percentage =
    (Attended Eligible Sessions / Total Eligible Sessions) × 100
```

Cancelled sessions, approved exemptions and institutional policies must be considered during calculation.


## 🔐 Security Architecture

SAMS adopts security-by-design principles.

### Security Principles

| Principle | Application |
|---|---|
| Least Privilege | Grant only required permissions |
| Zero Trust Principles | Explicitly verify identity and authorization |
| Defense in Depth | Multiple independent protection layers |
| Privacy by Design | Avoid collecting raw biometric information |
| Fail Secure | Reject unverifiable requests |
| Secure Defaults | Restrict network and resource access |
| Accountability | Record security-sensitive operations |
| Data Integrity | Verify cryptographic authenticity |

### Planned Cryptographic Algorithms

| Algorithm | Purpose |
|---|---|
| Argon2id | Secure password hashing |
| AES-256-GCM | Confidentiality and integrity of offline records |
| ECDSA P-256 | QR signing and authorized faculty or gate credential verification where applicable |
| SHA-256 | Hashing and integrity verification against trusted values |
| HMAC-SHA-256 | Tamper-evident audit log chaining |
| CSPRNG | Secure nonce, session ID and challenge generation |
| TLS | Protection of data in transit |

### Cryptographic Requirements

- Use vetted cryptographic libraries.
- Avoid custom cryptographic implementations.
- Generate unpredictable challenges.
- Use unique nonces for AES-GCM under each key.
- Store private keys in protected storage.
- Support key identifiers and key rotation.
- Validate signatures before accepting attendance.
- Use authenticated encryption for sensitive offline data.
- Define key expiration and revocation policies.
- Never expose private keys through application logs.

### Dynamic QR Payload

Proposed logical payload:

```json
{
  "version": 1,
  "sessionId": "session-uuid",
  "challengeId": "challenge-uuid",
  "issuedAt": "UTC_TIMESTAMP",
  "expiresAt": "UTC_TIMESTAMP",
  "keyId": "qr-signing-key-01",
  "signature": "BASE64URL_SIGNATURE"
}
```

The signed bytes must use an explicitly defined canonical representation.

QR payloads must not contain passwords, private keys or unnecessary student information.

### Threat Model

| Threat | Planned Mitigation | Residual Risk |
|---|---|---|
| QR sharing | Short-lived signed challenges | Real-time relay remains possible |
| Replay attack | Unique event IDs, freshness and server validation | Offline freshness uncertainty |
| Shared student credentials | Student-specific identity and presence verification (mechanism pending) | Proxy remains possible until the mechanism is validated |
| Another person's enrolled biometric | Treat native biometrics as local authentication only | Cannot establish student identity on arbitrary phones |
| Password compromise | Argon2id and rate limiting | Credential theft |
| SQL injection | Parameterized queries and ORM | Unsafe custom queries |
| Broken access control | Resource-level authorization | Implementation errors |
| Offline data modification | AEAD and server-side evidence verification | Compromised device environment |
| Duplicate attendance | Database uniqueness constraints | Incorrect business rules |
| Audit log modification | HMAC chains and external checkpoints | Privileged key compromise |
| Network interception | HTTPS / TLS | Compromised endpoints |
| Session abuse | Expiration and authorization | Stolen valid credentials |
| Denial of service | Rate limiting and resource controls | Large distributed attacks |

### Audit Log Architecture

```mermaid
flowchart LR
    A[Audit Event 1] --> B[HMAC 1]
    B --> C[Audit Event 2]
    C --> D[HMAC 2]
    D --> E[Audit Event 3]
    E --> F[HMAC 3]
    F --> G[Trusted Checkpoint]
```

Proposed calculation:

```text
Current MAC = HMAC-SHA-256(
    secret_key,
    previous_mac || canonical_audit_event
)
```

The audit chain is tamper-evident, not inherently tamper-proof.

Protection against truncation and complete chain reconstruction requires separately protected checkpoints, signing keys and appropriate operational controls.

### Privacy Requirements

- Do not collect or transmit raw fingerprint images.
- Use platform biometric authentication mechanisms.
- Collect only required student and session information.
- Restrict access to attendance history.
- Define institutional data retention policies.
- Record authorized administrative corrections.
- Use synthetic or anonymized data for research and testing.
- Avoid logging sensitive credentials and authentication tokens.


## 🗄 Database Architecture

PostgreSQL is the authoritative persistent storage system.

Redis is used for temporary state and performance optimization.

### Proposed Database Tables

| Table | Purpose |
|---|---|
| institutions | Institution information |
| departments | Academic departments |
| academic_years | Academic year configuration |
| semesters | Semester details |
| sections | Student sections |
| classrooms | Classroom information |
| users | Authentication identities |
| roles | Role definitions |
| user_roles | User-role relationships, including department scope for department-level roles |
| students | Student profiles |
| faculty | Faculty profiles |
| subjects | Academic subjects |
| enrollments | Student subject enrollment |
| faculty_assignments | Faculty subject assignments |
| timetables | Scheduled classes |
| account_sessions | Account session metadata and revocation state |
| attendance_sessions | Attendance session metadata |
| attendance_records | Verified attendance records |
| synchronization_events | Offline synchronization events |
| attendance_corrections | Authorized record corrections |
| audit_logs | Security and administrative audit records |
| gate_devices | Registered campus gate devices |
| gate_events | Campus entry and exit records |
| refresh_tokens | Refresh token management |

### Conceptual ER Diagram

```mermaid
erDiagram
    INSTITUTION ||--o{ DEPARTMENT : contains
    DEPARTMENT ||--o{ SECTION : manages
    SECTION ||--o{ STUDENT : contains

    USER ||--o{ USER_ROLE : assigned
    ROLE ||--o{ USER_ROLE : defines

    USER ||--o| STUDENT : represents
    USER ||--o| FACULTY : represents

    USER ||--o{ ACCOUNT_SESSION : authenticates
    STUDENT ||--o{ ENROLLMENT : has
    SUBJECT ||--o{ ENROLLMENT : includes

    FACULTY ||--o{ FACULTY_ASSIGNMENT : receives
    SUBJECT ||--o{ FACULTY_ASSIGNMENT : assigned

    SUBJECT ||--o{ ATTENDANCE_SESSION : has
    FACULTY ||--o{ ATTENDANCE_SESSION : creates
    SECTION ||--o{ ATTENDANCE_SESSION : attends

    ATTENDANCE_SESSION ||--o{ ATTENDANCE_RECORD : contains
    STUDENT ||--o{ ATTENDANCE_RECORD : receives
    ACCOUNT_SESSION ||--o{ ATTENDANCE_RECORD : authorizes

    ATTENDANCE_RECORD ||--o{ ATTENDANCE_CORRECTION : may_have
    USER ||--o{ AUDIT_LOG : generates
```

This diagram is conceptual.

The final physical schema will include primary keys, foreign keys, indexes, constraints, tenant boundaries and migration scripts.

### Redis Usage

| Data | Purpose |
|---|---|
| Active attendance sessions | Fast session lookup |
| QR challenge metadata | Short-lived challenge validation |
| Request identifiers | Temporary replay detection |
| Rate-limit counters | Authentication and API protection |
| Cached academic data | Reduce repetitive database queries |
| Session revocation state | Temporary authorization support |

Redis is not the authoritative attendance database.

Permanent duplicate prevention and attendance integrity must remain enforceable through PostgreSQL constraints and transactions.

### Database Design Requirements

- UUID or other appropriate primary keys.
- Foreign key constraints.
- Exactly one non-null department assignment per HoD account, enforced by database constraints and service validation.
- Unique attendance constraint for each student and session.
- Unique synchronization event identifiers.
- Transactional attendance recording.
- Indexed frequently queried fields.
- UTC timestamps.
- Explicit migration history.
- Least-privilege database roles.
- Backup and restoration procedures.

---

## ⚙ Backend Architecture

SAMS will use a feature-based modular monolith with layered responsibilities.

```mermaid
flowchart TD
    A[Client Application] --> B[REST Controller]
    B --> C[DTO and Validation]
    C --> D[Service Layer]
    D --> E[Domain and Security Rules]
    E --> F[Repository Layer]
    F --> G[(PostgreSQL)]

    D --> H[(Redis)]
    D --> I[Audit Service]
```

### Planned Package Structure

```text
backend/
└── src/
    └── main/
        ├── java/
        │   └── com/sams/
        │       ├── SamsApplication.java
        │       ├── config/
        │       ├── common/
        │       │   ├── exception/
        │       │   ├── response/
        │       │   └── validation/
        │       ├── security/
        │       ├── auth/
        │       ├── user/
        │       ├── institution/
        │       ├── academic/
        │       ├── student/
        │       ├── faculty/
        │       ├── identity/
        │       ├── attendance/
        │       ├── qr/
        │       ├── synchronization/
        │       ├── reporting/
        │       ├── audit/
        │       └── gate/
        └── resources/
            ├── application.yaml
            ├── application-dev.yaml
            ├── application-prod.yaml
            └── db/
                └── migration/
```

Individual business modules may contain:

```text
module/
├── controller/
├── service/
├── repository/
├── entity/
├── dto/
└── mapper/
```

### Layer Responsibilities

| Layer | Responsibility |
|---|---|
| Controller | HTTP request and response handling |
| Service | Business logic and transaction boundaries |
| Repository | Persistent data access |
| Entity | Database-mapped domain state |
| DTO | External request and response contracts |
| Mapper | Conversion between entities and DTOs |
| Security | Authentication and authorization |
| Configuration | Application component configuration |
| Exception Handler | Consistent error responses |

---

## 🔌 API Specification

### Base URL

```text
Development: http://localhost:8080
Planned API Prefix: /api/v1
```

### Currently Available Management Endpoint

| Method | Endpoint | Purpose |
|---|---|---|
| GET | /actuator/health | Application health |

### Planned Authentication APIs

| Method | Endpoint |
|---|---|
| POST | /api/v1/auth/login |
| POST | /api/v1/auth/refresh |
| POST | /api/v1/auth/logout |
| POST | /api/v1/auth/change-password |
| POST | /api/v1/auth/forgot-password |
| GET | /api/v1/auth/me |

### Planned Academic APIs

| Method | Endpoint |
|---|---|
| GET | /api/v1/departments |
| POST | /api/v1/departments |
| GET | /api/v1/sections |
| POST | /api/v1/sections |
| GET | /api/v1/subjects |
| POST | /api/v1/subjects |
| GET | /api/v1/timetables |
| POST | /api/v1/timetables |

### Planned Student and Faculty APIs

| Method | Endpoint |
|---|---|
| GET | /api/v1/students |
| POST | /api/v1/students |
| GET | /api/v1/students/{id} |
| PATCH | /api/v1/students/{id} |
| GET | /api/v1/faculty |
| POST | /api/v1/faculty |
| GET | /api/v1/faculty/{id} |

### Planned Account Session APIs

| Method | Endpoint |
|---|---|
| GET | /api/v1/auth/sessions |
| DELETE | /api/v1/auth/sessions/{id} |

Student-specific attendance verification endpoints will be defined after the identity mechanism is selected. No student device registration or approval API is required.

### Planned Attendance APIs

| Method | Endpoint |
|---|---|
| POST | /api/v1/attendance/sessions |
| GET | /api/v1/attendance/sessions/{id} |
| GET | /api/v1/attendance/sessions/{id}/qr |
| POST | /api/v1/attendance/sessions/{id}/close |
| POST | /api/v1/attendance/submit |
| POST | /api/v1/attendance/sync |
| GET | /api/v1/attendance/history |
| POST | /api/v1/attendance/corrections |

### Planned Reporting APIs

| Method | Endpoint |
|---|---|
| GET | /api/v1/reports/student/{id} |
| GET | /api/v1/reports/section/{id} |
| GET | /api/v1/reports/subject/{id} |
| GET | /api/v1/reports/department/{id} |
| GET | /api/v1/reports/export |

### Proposed Success Response

```json
{
  "success": true,
  "message": "Attendance recorded successfully",
  "data": {
    "attendanceId": "attendance-uuid",
    "status": "CONFIRMED"
  }
}
```

### Proposed Error Response

```json
{
  "success": false,
  "code": "ATTENDANCE_SESSION_EXPIRED",
  "message": "The attendance session has expired",
  "timestamp": "UTC_TIMESTAMP"
}
```

### HTTP Status Codes

| Code | Meaning |
|---|---|
| 200 | Successful request |
| 201 | Resource created |
| 204 | Successful request without response body |
| 400 | Invalid request |
| 401 | Authentication required |
| 403 | Insufficient permissions |
| 404 | Resource not found |
| 409 | Resource conflict |
| 422 | Request violates applicable business rules |
| 429 | Too many requests |
| 500 | Internal server error |
| 503 | Service unavailable |

The business endpoints and response contracts above are proposed and are not yet implemented.

---

## 📁 Repository Structure

```text
SAMS/
├── .github/
│   └── workflows/
├── .vscode/
├── backend/
│   ├── .mvn/
│   │   └── wrapper/
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/
│   │   │   │   └── com/sams/
│   │   │   │       └── SamsApplication.java
│   │   │   └── resources/
│   │   │       └── application.yaml
│   │   └── test/
│   │       └── java/com/sams/
│   │           └── SamsApplicationTests.java
│   ├── .gitattributes
│   ├── .gitignore
│   ├── Dockerfile
│   ├── mvnw
│   ├── mvnw.cmd
│   └── pom.xml
├── database/
├── docs/
├── frontend-mobile/
├── frontend-web/
├── infrastructure/
├── iOT/
├── tests/
├── .env.example
├── .gitignore
├── docker-compose.yaml
└── README.md
```

| Directory | Description |
|---|---|
| backend | Spring Boot backend |
| frontend-web | Planned administrative web application |
| frontend-mobile | Planned student and faculty mobile application |
| database | Database design and supporting scripts |
| docs | Project documentation |
| infrastructure | Deployment and infrastructure configuration |
| iOT | Campus gate device integration |
| tests | System-level testing |
| .github/workflows | Planned CI/CD workflows |

---

## 🚀 Getting Started

### Prerequisites

For full Docker-based development:

- Git
- Docker Desktop or Docker Engine
- Docker Compose
- Internet connectivity for initial image and dependency downloads

For native application development:

- Java 25
- Maven 3.9+ or Maven Wrapper
- Node.js 24
- npm
- VS Code or IntelliJ IDEA
- Android Studio for native Android development

### 1. Clone the Repository

```bash
git clone https://github.com/gnanadeep30805/SAMS.git
cd SAMS
```

Skip cloning if the repository is already available locally.

### 2. Verify Development Tools

```bash
java --version
mvn --version
node --version
npm --version
git --version
docker --version
docker compose version
```

Verify Docker Engine connectivity:

```bash
docker info
```

### 3. Configure Environment Variables

Windows PowerShell:

```powershell
if (-not (Test-Path .env)) {
    Copy-Item .env.example .env
}
```

Linux or macOS:

```bash
test -f .env || cp .env.example .env
```

Configure `.env`:

```dotenv
POSTGRES_DB=sams
POSTGRES_USER=sams_admin
POSTGRES_PASSWORD=replace_with_strong_password
POSTGRES_PORT=5432

REDIS_PASSWORD=replace_with_different_strong_password
REDIS_PORT=6379

SERVER_PORT=8080
```

Use distinct strong passwords.

Do not commit the actual `.env` file.

Verify:

```bash
git check-ignore .env
```

### 4. Validate Docker Compose

```bash
docker compose config --quiet
```

### 5. Start the Entire Backend Infrastructure

Stop any native Spring Boot process on port 8080 before starting the containerized backend.

```bash
docker compose up -d --build
```

This command:

1. Downloads required base images.
2. Builds the Spring Boot backend image.
3. Creates the PostgreSQL container.
4. Creates the Redis container.
5. Creates persistent storage volumes.
6. Creates the Docker bridge network.
7. Waits for configured database health checks.
8. Starts the backend container.

### 6. Verify Container Status

```bash
docker compose ps
```

Expected services:

| Container | Image / Build | Expected State |
|---|---|---|
| sams-postgres | postgres:17 | Running and healthy |
| sams-redis | redis:7-alpine | Running and healthy |
| sams-backend | Custom Spring Boot image | Running |

### 7. Verify Backend Health

PowerShell:

```powershell
Invoke-RestMethod http://localhost:8080/actuator/health
```

Linux or macOS:

```bash
curl http://localhost:8080/actuator/health
```

Expected health status:

```json
{
  "status": "UP"
}
```

Additional fields may be present depending on application configuration.

### 8. Verify PostgreSQL

```bash
docker compose exec postgres psql -U sams_admin -d sams
```

Execute:

```sql
SELECT version();

SELECT current_database();

SELECT current_user;
```

Exit:

```sql
\q
```

Use the configured database name and username if they differ from the defaults.

### 9. Verify Redis

```bash
docker compose exec redis sh -c 'REDISCLI_AUTH="$REDIS_PASSWORD" redis-cli ping'
```

Expected response:

```text
PONG
```

### 10. View Application Logs

```bash
docker compose logs -f backend
```

PostgreSQL logs:

```bash
docker compose logs postgres
```

Redis logs:

```bash
docker compose logs redis
```

### 11. Stop the Infrastructure

```bash
docker compose down
```

Persistent named volumes are retained.

> WARNING: `docker compose down -v` removes associated named volumes and may permanently delete stored data. Use it only when intentionally resetting a disposable development environment.

---

### Alternative: Run Spring Boot Natively

During backend development, PostgreSQL and Redis can run in Docker while Spring Boot runs directly on the host.

This provides faster development and easier debugging.

Start the database containers:

```powershell
docker compose stop backend
docker compose up -d postgres redis
```

The current Spring Boot configuration requires datasource and Redis environment variables.

Set them in the same PowerShell session that starts the backend.

```powershell
$env:SPRING_DATASOURCE_URL = "jdbc:postgresql://localhost:5432/sams"
$env:SPRING_DATASOURCE_USERNAME = "sams_admin"

$env:SPRING_DATASOURCE_PASSWORD = Read-Host "PostgreSQL password"

$env:SPRING_DATA_REDIS_HOST = "localhost"
$env:SPRING_DATA_REDIS_PORT = "6379"

$env:SPRING_DATA_REDIS_PASSWORD = Read-Host "Redis password"

$env:SERVER_PORT = "8080"

cd backend

.\mvnw.cmd spring-boot:run
```

Adjust ports and credentials to match the actual `.env` configuration.

The passwords above are prompted rather than written into repository files. The ordinary Read-Host prompt is visible while typing.

Docker Compose automatically loads its root `.env` file for interpolation.

Spring Boot running directly on the host does not automatically receive all variables from that file.

Do not run the native backend and the containerized backend on the same host port simultaneously.

### Build Backend

Windows:

```powershell
cd backend
.\mvnw.cmd clean verify
```

Linux or macOS:

```bash
cd backend
./mvnw clean verify
```

### Web and Mobile Applications

The web and mobile directories are currently reserved for future implementation. The web frontend uses JavaScript (not TypeScript); mobile TypeScript remains a proposed choice.

Frontend installation and execution commands will be added after their respective application packages are initialized.

---

## 🧪 Testing Strategy

### Unit Testing

- Attendance validation rules.
- Password verification.
- QR signature verification.
- Account session and attendance identity verification policies.
- Attendance calculations.
- Synchronization state transitions.

### Integration Testing

- PostgreSQL connectivity.
- Redis connectivity.
- Database transactions.
- Repository operations.
- Authentication flows.
- API authorization.
- HoD department isolation for individual student records, lists, searches, reports and exports.
- Duplicate attendance handling.

### End-to-End Testing

- Student registration.
- Sign-in on different supported phones.
- Faculty session creation.
- Online attendance submission.
- Offline attendance capture.
- Synchronization after reconnection.
- Attendance reporting.
- Administrative correction.

### Security Testing

- Authentication bypass.
- Broken access control.
- Token tampering.
- QR replay.
- Real-time QR relay.
- Shared credentials and another person’s enrolled biometric.
- Duplicate submissions.
- Offline record modification.
- Unauthorized attendance correction.
- Audit log integrity.
- Input validation.

Security testing must be performed only against authorized environments.

### Existing Test

The current backend contains a Spring Boot application context test.

This verifies that the application context can initialize under the supplied test configuration.

It does not independently establish successful live PostgreSQL and Redis integration.

### Execute Tests

Windows:

```powershell
.\mvnw.cmd test
```

Linux:

```bash
./mvnw test
```

---

## 📊 Performance Evaluation

SAMS will be evaluated using controlled experiments.

| Metric | Measurement |
|---|---|
| Attendance processing time | Time from submission to confirmation |
| QR scanning time | Time required to scan a challenge |
| Signature verification time | Cryptographic verification latency |
| API response time | p50, p95 and p99 latency |
| Throughput | Requests processed per second |
| Synchronization latency | Time required to confirm pending records |
| Duplicate rejection rate | Rejected duplicate submissions |
| Proxy resistance | Results of defined adversarial scenarios |
| Offline reliability | Valid events successfully reconciled |
| Resource utilization | CPU, memory and storage usage |
| Scalability | Performance under concurrent classroom sessions |
| Usability | Student and faculty interaction success rates |

The target deployment scenario is approximately 150 classrooms.

Actual concurrency requirements must be calculated from:

- Number of active classrooms.
- Students per classroom.
- Attendance window duration.
- Number of concurrent attendance sessions.
- Frequency of QR challenge generation.
- Network conditions.

Measured results will be documented after implementation.

No performance benchmarks are claimed before experimental validation.

---

## ☁ Deployment Strategy

### Development

```mermaid
flowchart LR
    A[Developer Device] --> B[GitHub Repository]
    A --> C[Local Docker Compose]
    B --> D[GitHub Codespaces]
```

### Planned Production Deployment

```mermaid
flowchart TD
    A[Web and Mobile Clients] --> B[HTTPS Reverse Proxy]
    B --> C[Spring Boot Application]

    C --> D[(PostgreSQL)]
    C --> E[(Redis)]

    D --> F[Backup Storage]
    C --> G[Monitoring and Logging]

    H[GitHub Repository] --> I[GitHub Actions]
    I --> J[Automated Tests]
    J --> K[Container Build]
    K --> L[Security Scanning]
    L --> M[Container Registry]
    M --> C
```

### Production Requirements

- HTTPS enforcement.
- Restricted database network access.
- Least-privilege database accounts.
- Secure secret management.
- Non-root container execution.
- Dependency vulnerability scanning.
- Database backups.
- Recovery testing.
- Application monitoring.
- Controlled database migrations.
- Secure key rotation.
- Restricted Actuator access.
- Resource limits.
- Security incident response procedures.

Docker Compose is currently used for local development.

Kubernetes is an optional future deployment approach, subject to actual scalability and operational requirements.

---

## 🛠 Troubleshooting

### Docker Engine Is Unavailable

```bash
docker info
```

Start Docker Desktop and confirm its engine is running.

For custom Docker Desktop installations, launch the executable from its actual installation directory.

### Port 8080 Is Already in Use

Windows:

```powershell
Get-NetTCPConnection -LocalPort 8080 -State Listen
```

Stop the conflicting application gracefully or change the host port in `.env`.

### PostgreSQL Authentication Failure

Verify that the configured credentials match the database initialized in the persistent volume.

Changing PostgreSQL environment variables after initialization does not automatically change existing database passwords or roles.

Update the database credentials through an authorized administrative operation.

Do not delete persistent volumes to resolve authentication problems unless a complete development reset is intentional.

### Redis Authentication Failure

Verify that the backend and Redis use the same configured password.

Recreate the affected containers after modifying configuration when required.

### Maven Parent POM Error

Verify the Spring Boot version in `backend/pom.xml`.

The current configured version is:

```xml
<version>4.1.3</version>
```

Rebuild:

```powershell
.\mvnw.cmd -U clean verify
```

### Environment Variable Resolution Error

The backend requires the following variables:

```text
SPRING_DATASOURCE_URL
SPRING_DATASOURCE_USERNAME
SPRING_DATASOURCE_PASSWORD
SPRING_DATA_REDIS_HOST
SPRING_DATA_REDIS_PORT
SPRING_DATA_REDIS_PASSWORD
```

Docker Compose supplies these automatically to the backend container.

For native backend execution, configure them in the host environment before startup.

### Backend Container Exits

Inspect the logs:

```bash
docker compose logs --tail=100 backend
```

Check database status:

```bash
docker compose ps
```

Rebuild after correcting the configuration:

```bash
docker compose up -d --build
```

### Git Hash Algorithm Mismatch

Check the repository object format:

```bash
git rev-parse --show-object-format
```

This repository currently uses SHA-256.

Ensure that the Git client, remote repository and selected protocol support the repository's object format.

Do not delete the `.git` directory as a troubleshooting shortcut.

---

## 🗺 Development Roadmap

### Phase 1 — Project Foundation

- [x] Initialize Git repository
- [x] Configure project directory structure
- [x] Configure Git ignore rules
- [x] Initialize Spring Boot
- [x] Configure Java and Maven
- [x] Configure Dockerfile
- [x] Configure PostgreSQL container
- [x] Configure Redis container
- [x] Configure Docker Compose
- [ ] Verify complete containerized runtime
- [ ] Create baseline custom REST API

### Phase 2 — Database Foundation

- [ ] Finalize database requirements
- [ ] Design ER diagrams
- [ ] Implement PostgreSQL schema
- [ ] Configure Flyway
- [ ] Integrate Spring Data JPA
- [ ] Configure Hibernate
- [ ] Implement database constraints
- [ ] Configure least-privilege application role
- [ ] Implement integration tests

### Phase 3 — User and Academic Management

- [ ] Institution management
- [ ] Department management
- [ ] Academic year management
- [ ] Student management
- [ ] Faculty management
- [ ] Subject management
- [ ] Enrollment management
- [ ] Timetable management

### Phase 4 — Application Security

- [ ] Spring Security integration
- [ ] Argon2id password hashing
- [ ] Authentication
- [ ] Access and refresh tokens
- [ ] Role-based authorization
- [ ] Resource-level authorization
- [ ] Enforce exactly one assigned department per HoD and deny cross-department student access
- [ ] Rate limiting
- [ ] Security event logging

### Phase 5 — Web Application

- [ ] Initialize React and Vite
- [ ] Configure routing
- [ ] Authentication interface
- [ ] Admin dashboard
- [ ] Faculty dashboard
- [ ] Academic management
- [ ] Attendance session interface
- [ ] Reporting and analytics

### Phase 6 — Mobile Application

- [ ] Initialize React Native
- [ ] Authentication interface
- [ ] Student dashboard
- [ ] Native biometric integration for local authentication
- [ ] Multi-device account sign-in
- [ ] Secure key management
- [ ] QR scanning
- [ ] Attendance history

### Phase 7 — Attendance Engine

- [ ] Attendance session management
- [ ] Dynamic QR generation
- [ ] QR signature verification
- [ ] Student-specific identity and classroom presence verification (mechanism pending)
- [ ] Attendance submission
- [ ] Duplicate prevention
- [ ] Session expiration
- [ ] Attendance finalization

### Phase 8 — Offline Architecture

- [ ] Local database
- [ ] Offline account and faculty session authorization provisioning
- [ ] Define feasible offline student identity and presence evidence
- [ ] Encrypted record storage
- [ ] Pending submission queue
- [ ] Synchronization worker
- [ ] Idempotency
- [ ] Conflict resolution
- [ ] Reconciliation and review

### Phase 9 — Campus Gate Integration

- [ ] Barcode scanner integration
- [ ] Gate device authentication
- [ ] Entry and exit event recording
- [ ] Offline event queue
- [ ] Backend synchronization
- [ ] Campus attendance reporting

### Phase 10 — Audit and Reporting

- [ ] HMAC audit chains
- [ ] Trusted audit checkpoints
- [ ] Student reports
- [ ] Faculty reports
- [ ] Department analytics
- [ ] Attendance export
- [ ] Administrative correction workflow

### Phase 11 — Testing and Deployment

- [ ] Unit testing
- [ ] Integration testing
- [ ] End-to-end testing
- [ ] Security testing
- [ ] Load testing
- [ ] Offline reliability evaluation
- [ ] GitHub Actions CI/CD
- [ ] Production deployment
- [ ] Monitoring and recovery procedures

### Phase 12 — Research and Documentation

- [ ] Literature survey
- [ ] System methodology
- [ ] Security threat model
- [ ] Experimental design
- [ ] Comparative evaluation
- [ ] Performance results
- [ ] Research paper preparation
- [ ] Final project documentation

---

## 🎓 Research and Academic Information

### Project Title

**SAMS: Smart Attendance Management System Using Mobile Biometric Authentication and Dynamic QR Codes in Online and Offline Environments**

### Research Areas

- Mobile biometric authentication.
- Account-based authentication and student-specific identity verification.
- Dynamic QR code verification.
- Offline-first application architecture.
- Secure asynchronous synchronization.
- Cryptographic attendance verification.
- Proxy attendance resistance.
- Tamper-evident audit logging.
- Privacy-preserving attendance management.

### Institution

Nadimpalli Satyanarayana Raju Institute of Technology (NSRIT)

Department of Computer Science and Engineering

### Project Contributors

| Name | Role |
|---|---|
| Gnanadeep Yenneti | Student / Developer |
| Sreerama Murthy Velaga | Professor / Academic Contributor |
| Revathi Gompa | Assistant Professor / Academic Contributor |

### Research Publication

The project is intended to support an academic research paper evaluating secure online and offline attendance management.

Target publication venue: IEEE Access.

Publication and acceptance are not claimed.

### Keywords

Smart Attendance Management, Mobile Biometrics, Student Identity Verification, Dynamic QR Codes, Offline-First Architecture, Asynchronous Synchronization, Cryptographic Verification, Proxy Attendance Prevention, Data Integrity.


## 🤝 Contributing

Contributions should follow the project's modular structure and security requirements.

### Development Workflow

1. Synchronize the local repository.
2. Create a feature branch.
3. Implement the required module.
4. Write relevant tests.
5. Verify application behaviour.
6. Review security implications.
7. Commit the changes.
8. Push the feature branch.
9. Create a pull request.
10. Review before merging.

### Branch Naming

```text
feature/authentication
feature/student-identity-verification
feature/attendance-engine
feature/offline-sync

fix/database-connection
fix/qr-validation

docs/architecture
docs/api-specification

test/security-validation
```

### Commit Conventions

```text
feat: implement student registration
fix: resolve database connection error
docs: update system architecture
test: add attendance validation tests
refactor: reorganize attendance module
build: configure Docker backend image
ci: configure automated Maven build
chore: update project configuration
```

### Security Guidelines

- Never commit passwords or private keys.
- Never expose actual student records in test fixtures.
- Use environment variables or approved secret storage.
- Validate authorization at the backend.
- Do not trust client-provided identity or timestamps.
- Keep dependencies updated.
- Document security-sensitive implementation decisions.

### Responsible Disclosure

Security vulnerabilities should be reported privately to the repository maintainer.

Do not publish active credentials, sensitive records or exploitable vulnerability details in public issues.


## 📄 License

A project license has not yet been specified.

Until an explicit license is added, no additional permission to reuse, redistribute or modify the project is granted by this README.


## 👨‍💻 Developer

**Gnanadeep Yenneti**

Computer Science and Engineering

NSRIT

[![GitHub](https://img.shields.io/badge/GitHub-gnanadeep30805-181717?style=for-the-badge&logo=github)](https://github.com/gnanadeep30805)

<div align="center">

