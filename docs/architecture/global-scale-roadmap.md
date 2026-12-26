# MINDLINK global-scale architecture roadmap

**Status:** long-range architecture direction; not a claim about current production capacity  
**Engineering philosophy:** ALIENS TECHNOLOGY  
**Product owners:** Michael F. Otieno (founder) and Okechole Kehai (founding partner)

## 1. Ambition and engineering truth

MINDLINK's ambition is to remain open to growth from its first members through a worldwide network. Long-range planning should consider scenarios ranging from billions to extremely large account populations, including a 10-billion to 10-trillion account *aspiration scenario*.

Those figures are planning scenarios, not current capacity, service guarantees, forecasts, or a promise that a finite system can serve infinite users. No finite database or compute budget can store or serve an infinite population. Capacity must be demonstrated with measured load, reliability, cost, security and recovery tests.

Always distinguish:
- **Registered accounts:** total accounts stored over time.
- **Monthly/daily active members:** accounts using the service in a period.
- **Concurrent sessions:** people active at the same moment.
- **Requests and events per second:** actual workload placed on services.
- **Stored data and media:** profile, content, message, index and media volume.

A platform with billions of registered accounts does not need to load billions of profiles into one page or one application process. It must retrieve only the relevant, authorised slice of data.

## 2. Architecture evolution

### Phase 0 — Reliable product foundation (now)

- Keep the current mobile-first web client lightweight and progressively enhanced.
- Keep authentication and PostgreSQL data access behind explicit Row Level Security policies.
- Use stable UUID identities and server-enforced ownership checks.
- Paginate all potentially growing collections; never fetch an entire member directory into browser memory.
- Add indexes from observed query plans and real query patterns.
- Establish automated migrations, backups, restore drills, error reporting and security tests.
- Keep privileged credentials out of the browser and source repository.

### Phase 1 — Growth-ready modular backend

Introduce a versioned server-side API boundary for workflows that need rate limits, abuse controls, business rules or privileged operations. Keep the API stateless so additional instances can be added behind a load balancer.

Separate concerns into well-defined modules before creating independently deployed services:
- identity and account lifecycle;
- member profiles and discovery;
- connections and messaging;
- content and media;
- opportunities and search;
- trust, safety and moderation;
- notifications and user preferences.

Use asynchronous jobs for email, notifications, media processing, indexing and other work that should not delay a member's request. Make jobs retry-safe and idempotent.

### Phase 2 — High-volume data and discovery

- Use keyset/cursor pagination for deep or frequently changing feeds and directories; avoid unbounded offset scans.
- Use PostgreSQL full-text/trigram search initially where appropriate, then introduce a dedicated search index when measured load or relevance needs justify it.
- Keep search indexes rebuildable from the authoritative database.
- Add read replicas for read-heavy workloads only after measuring replica lag and consistency requirements.
- Partition high-volume append-oriented tables by time or another measured access pattern.
- Consider tenant/member-based sharding only when a single database has demonstrated limits. Define cross-shard identity, transactions, uniqueness, migrations and recovery before splitting data.
- Cache public or safely cacheable results with explicit expiry and invalidation. Never cache private data across users.

### Phase 3 — Global delivery and regional resilience

- Serve static assets and public media through a global content-delivery network.
- Run stateless application services in multiple regions when traffic and support capability justify it.
- Define data residency, privacy, encryption, key management and cross-region replication rules before storing member data in additional jurisdictions.
- Design graceful degradation: a search outage must not expose private data or prevent account recovery; a notification outage must not lose the underlying message.
- Define recovery point and recovery time objectives, then test failover and restoration.

### Phase 4 — Independently scalable services

Split a module into a separately deployed service only when measured traffic, fault isolation, security boundaries or team ownership justify the operational cost. Use documented APIs and event contracts, schema versioning, tracing, service-level objectives and tested rollback procedures.

## 3. Member discovery contract

The member directory must:
- return a bounded page, never the whole directory;
- enforce profile visibility and block rules in the database/API;
- support server-side search with input validation and abuse controls;
- use stable ordering and cursor pagination for deep traversal;
- request only fields required for the result card;
- avoid exposing private profile fields, account identifiers or relationship graphs;
- rate-limit scraping and detect abusive enumeration;
- offer relevant filters and recommendations without using sensitive traits as ranking signals.

The current web directory has progressive 30-member pages and server-side name/username/biography search. This removes the arbitrary 100-profile page ceiling. It is an initial product implementation, not proof of billion-account capacity; offset pagination should be replaced by keyset pagination before deep-directory traffic becomes large.

## 4. Capacity gates

Do not scale based on slogans or guessed user counts. Before each infrastructure step:
1. Define realistic read/write mixes, active-user ratios, peak concurrency, geography and data sizes.
2. Run load tests with representative data and production-like indexes.
3. Measure p50/p95/p99 latency, error rate, throughput, database CPU/IO, connection saturation, queue lag and cost per active member.
4. Identify the actual bottleneck and test the proposed remedy.
5. Verify privacy, RLS, rate limits, backups, restore and failure behaviour under load.
6. Record results, capacity limits, headroom and the next review threshold.

A release is not scale-ready merely because a benchmark reaches a large request count. It must also pass correctness, isolation, resilience, accessibility, abuse and cost tests.

## 5. Non-negotiable safeguards

- Least privilege and deny-by-default access.
- RLS and server-side authorisation tests for ordinary members, blocked members, moderators and administrators.
- Encryption in transit and at rest, secret rotation and audited privileged access.
- Rate limits and anti-automation controls for sign-up, search, messaging and invitations.
- Data minimisation, member export, deletion workflows and documented retention.
- Tested backup restoration, incident response and rollback.
- Accessibility, low-bandwidth support and privacy-preserving observability.
- No unsupported claims of infinite capacity, perfect security or guaranteed availability.

## 6. Decision rule

Prefer the simplest architecture that meets measured service objectives with safe headroom. Add caching, queues, replicas, partitions, regions or shards only when evidence justifies them. Every major change requires a short architecture decision record, migration plan, security review, rollback plan and measurable acceptance tests.

**Definition of done:** the system's capacity is measured, its limits are known, its failure modes are tested, member data remains protected, and the next scale step is documented before it is needed.
