# MINDLINK delivery roadmap

This roadmap reflects the current repository state. It is a delivery plan, not a claim that every listed capability is already production-ready.

## Stage 1 — Product foundation (code present; production verification pending)

- Public landing page and product overview.
- Supabase-backed authentication and core data model.
- Profiles with skills/portfolio showcase, member discovery and connection requests.
- Feed, likes, comments, direct messages and opportunities.
- Privacy, reporting, blocking and moderation foundations.
- In-app notifications for connection and community activity (implementation present; database rollout pending).
- Searchable knowledge library for member-contributed learning resources (implementation present; database rollout pending).
- Public/private community spaces with moderated membership and group discussions (implementation present; database rollout pending).
- Architecture principles and global-scale evolution plan.

**Exit gate:** migrations applied safely; signup, confirmation, sign-in, recovery and sign-out verified; core workflows tested with independent accounts; RLS and grants reviewed.

## Stage 2 — Secure first public release (active priority)

- Complete release-hardening review and apply focused migrations.
- Verify staff-only notes and least-privilege access.
- Test all core journeys with member, moderator and administrator roles.
- Add automated SQL and inline-browser-script checks.
- Complete mobile, keyboard-accessibility and error-state review.
- Confirm backups, restore procedure, monitoring, abuse response and support ownership.

**Exit gate:** documented test evidence, no known critical/high security defects, verified production database state, and a tested rollback/recovery plan.

## Stage 3 — Product usefulness and retention

- Build communities and group spaces.
- Add knowledge/resource sharing and learning pathways.
- Add portfolios, project collaboration and saved resources.
- Add notification preferences and reliable notifications.
- Conduct user interviews and a limited pilot; prioritise improvements from observed needs.

**Exit gate:** pilot users can complete key tasks reliably and report meaningful value; moderation and support operations are staffed.

## Stage 4 — Advanced discovery and ecosystem

- Add explainable, opt-in recommendations.
- Improve search relevance and abuse resistance.
- Add safe media workflows and documented integrations.
- Build partner, API and interoperability capabilities only where justified.

**Exit gate:** quality, privacy, fairness, reliability and cost are measured before wider rollout.

## Stage 5 — Global scale

- Benchmark representative workloads and establish capacity limits.
- Add caching, queues, CDN, read replicas and regional delivery when measurements justify them.
- Introduce partitioning or sharding only after a demonstrated bottleneck and a tested migration plan.
- Run resilience, backup restoration, incident and regional-failure exercises.

**Exit gate:** measured service-level objectives, cost per active member, recovery targets and security controls are met at each scale step.

## Progress reporting rules

- Keep one cumulative score against the full long-term product vision.
- Score workstreams using documented acceptance criteria and evidence.
- Distinguish code present, automated checks passed, production deployed and live workflow verified.
- Never count a mockup, plan or unexecuted migration as a completed production feature.
- Recalculate the score only when evidence changes.
