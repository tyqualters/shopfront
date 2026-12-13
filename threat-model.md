# Threat Model: Shopfront

**Version:** 0.1  **Last updated:** 2026-11-29  **Status:** Draft

## 1. Overview
This is a multi-tenant Software-as-a-Service (SaaS) eCommerce platform. Clients can create shops and products, which can be purchased by end users. Each shop will get its own dedicated page and will be managed by a single owner. Products when purchased will be assigned an order.

**In scope:** API, authentication, tenant isolation, database, session handling

**Out of scope (for now):** payments, CD pipeline

## 2. Architecture

```mermaid
flowchart LR
    U[Browser / React SPA] -->|HTTPS| A[API Server]
    A --> D[(Database)]
    A --> R[(Redis: sessions)]
```

**Trust boundaries**
- TB1: Internet → API (all input is untrusted)
- TB2: API → Database / Redis
- TB3: Shop owner A ↔ Shop owner B (logical boundary inside the same database)

## 3. Assets
| Asset | Why it matters |
|---|---|
| Tenant business data | Confidentiality and integrity; core product promise |
| Customer PII | Privacy and legal exposure |
| User credentials | Account takeover |
| Session tokens | Impersonation |
| Application secrets (DB creds, signing keys) | Full compromise |

## 4. Actors
| Actor | Trust level |
|---|---|
| Customer (anonymous, no account) | None / Low |
| Shop owner | Medium (within own shops only) |
| Malicious shop owner | Authenticated, hostile toward other owners' shops |
| Platform operator | High (infrastructure access only; not an application account) |

## 5. Assumptions
- The database is not reachable from the internet.
- Redis is not reachable outside the container network and requires authentication.
- Redis holds both session tokens and stock reservations, using separate key prefixes. It is configured so session and reservation keys are not evicted under memory pressure (e.g. `noeviction`), and a Redis restart is treated as possible reservation loss, which the conditional DB decrement at completion covers.
- Secrets are injected via environment, not stored in the repo.
- Production TLS will be handled by a reverse proxy.
- Access control is identity-based (IBAC). No roles exist, and owner identity is derived from the session only, never from request data.
- Payment completion is stubbed during development. Any stub endpoint that marks an order as paid is dev-only and not part of the deployed attack surface.

## 6. Threats (STRIDE)

| ID | Threat | Component | STRIDE | Likelihood | Impact | Mitigation | Status |
|---|---|---|---|---|---|---|---|
| T1 | Shop owner A reads or modifies owner B's shops, products, or orders by changing an ID (IDOR / broken object-level authorization) | API / DB | Info disclosure, Tampering | Medium | High | Ownership (shop → owner) enforced in every query's `WHERE` clause; integration tests | In progress |
| T2 | Stolen session token is reused | Auth | Spoofing | Medium | High | httpOnly + SameSite cookies, short expiry, server-side revocation | Implemented |
| T3 | SQL injection through an API parameter | API / DB | Tampering, Info disclosure | Medium | High | Parameterized queries only; ZAP scan in CI | Planned |
| T4 | Credential stuffing against login | Auth | Spoofing | High | Medium | Rate limiting, lockout/backoff, strong password hashing | Accepted |
| T5 | Cross-site request forgery on state-changing routes | API / SPA | Spoofing | Medium | Medium | CSRF token or SameSite=strict; CORS allowlist | Planned |
| T6 | Owner actions can't be traced to a user | API | Repudiation | Medium | Medium | Audit log with owner, shop, action, timestamp | Accepted |
| T7 | Request flooding exhausts the server | API | Denial of service | Medium | Medium | Rate limits, request size limits, timeouts | Accepted |
| T8 | Secrets leaked via repo or logs | Build / Ops | Info disclosure | Low | High | Secret scanning in CI; no secrets in logs | Implemented |
| T9 | Vulnerable dependency exploited | Build | Multiple | Medium | Variable | Dependency scanning in CI; pinned versions | In progress |
| T10 | Stored or reflected XSS via shop, product, or profile fields | SPA / API | Tampering, Spoofing | Medium | High | React default output escaping; no `dangerouslySetInnerHTML`; URL scheme validation on link fields; Content-Security-Policy header | In progress |
| T11 | Stock reservation outlives its payment (abandonment, crash, failure), is abused to hold a shop's inventory, or a payment confirmation is replayed | API / DB | Denial of service, Tampering | Medium | Medium | Reservations stored in Redis with a TTL (set atomically, e.g. `SET NX EX`); multi-item reservations all-or-nothing (Lua or transaction); release on every failure path; cap on pending orders per client; price snapshot on order; authoritative stock decrement at completion is an atomic conditional DB update (`WHERE stock >= ?`) as a backstop if Redis state is lost; `pending → paid` enforced as a conditional update | Planned |

## 7. Accepted risks
| Risk | Reason accepted |
|---|---|
| No MFA or email verification | Out of scope for portfolio |
| No rate limits or timeouts | Out of scope; usually handled by a WAF or reverse proxy |
| No automated account lockouts | Out of scope |
| No audit logging | Out of scope for portfolio |

## 8. Verification
Status describes what has been built. Verified describes what has been proven by a test or scan.

| Threat | How it's verified | Verified |
|---|---|---|
| T1 | Integration tests: owner A's session against owner B's shop, product, and order IDs returns 404/403 | No |
| T2 | Integration test: expired or revoked token returns 401 | No |
| T3 | Bound parameters throughout (code review) plus OWASP ZAP API scan in CI | No |
| T5 | Integration test: cross-origin or tokenless state-changing request is rejected | No |
| T8 | CI secret scan | No |
| T9 | CI dependency scan | No |
| T10 | ZAP scan plus manual test with script payloads in shop and product fields | No |
| T11 | Integration tests: concurrent reservations for the last item, reservation expiry via TTL, release after failed payment, replayed confirmation, completion after Redis state is flushed (DB decrement must still refuse to oversell) | No |

ZAP CI is still a work in progress, so scan-based entries remain unverified until it is running.

## 9. Open questions / future work
- Revisit after payments are added
- Add deployment/infrastructure threats when CD exists
- If customers can look up an order after purchase (confirmation page or tracking link), order identifiers must be unguessable (random UUIDs, not sequential integers)

## 10. Other concerns / justifications
| Concern | Justification |
|---|---|
| Customer cross-tenant isolation | Not required. Only shop owners have accounts; customers are anonymous. |
| Admin escalation | No admins. Access control is IBAC, not RBAC. Shop owners are directly tied to their shops by foreign key. |
| Mass assignment of `owner_id` or role fields | Owner identity comes from the session only and no role fields exist. When creating child objects (e.g. products), the supplied shop is verified to belong to the session's owner. Covered by T1. |
| Product price/quantity manipulation | The client sends only product IDs and quantities. Totals are computed server-side from the database, and quantities are validated (positive integer, bounded). Stock is reserved while payment is pending and adjusted at completion or failure. Covered by T11. |
