# MINDLINK: long-term architecture principles

**Status:** architectural direction for the first release and future evolution  
**Product owners:** Michael F. Otieno (founder) and Okechole Kehai (founding partner)

MINDLINK should become a durable, useful network for people, knowledge, talent and opportunities. The ambition is global reach; the engineering strategy is to earn that reach through trust, usefulness and reliability.

## 1. Product principles

1. **People before engagement metrics.** Optimise for meaningful learning, collaboration and opportunity—not compulsive scrolling.
2. **Trust is a core feature.** Make privacy, consent, account recovery, reporting, moderation and transparent controls part of the product from the beginning.
3. **Accessible by default.** Mobile-first layouts, low-bandwidth pages, readable interfaces, keyboard support and progressive enhancement.
4. **User agency and portability.** Let members control profile visibility, export their data and close accounts. Avoid trapping people in the service.
5. **Useful discovery.** Match people to skills, interests, learning goals and opportunities with explainable controls; never make sensitive traits a ranking signal.
6. **Build for change.** Prefer documented interfaces, migrations and replaceable components over dependence on one vendor.

## 2. First-release architecture

- **Web client:** semantic HTML, accessible CSS and small modular JavaScript. Keep pages fast and usable on modest Android devices.
- **Identity and data:** Supabase Auth and PostgreSQL initially, with Row Level Security enforced in the database. The browser may contain only a publishable/anonymous key; privileged keys stay server-side.
- **Data model:** profiles, posts, comments, reactions, connection requests and private messages. Add opportunities, groups, saved items and notifications only with clear ownership and access rules.
- **Backend boundary:** as workflows become more complex, move privileged operations into server-side functions/API services. Never trust client-side validation as a security boundary.
- **Media:** use controlled object storage, upload limits, content-type validation, malware scanning where available, and image resizing.
- **Observability:** structured error reporting, uptime checks, performance metrics and audit events that avoid collecting unnecessary personal data.

## 3. Security and privacy baseline

- Deny access by default; grant the minimum database permissions needed.
- Test every Row Level Security policy using at least two independent accounts and an unauthenticated session.
- Validate ownership on the server/database, not only in the interface.
- Rate-limit sign-in, messaging, posting, invitations and recovery flows.
- Protect against spam, scraping, account enumeration, malicious links and abusive content.
- Use secure session handling, verified email, recovery-flow tests and a clear account deletion process.
- Keep secrets out of Git, browser bundles, logs and issue reports; rotate any credential that is exposed.
- Publish plain-language privacy, terms, community rules and a way to report safety concerns.
- Maintain encrypted backups, test restoration, and document incident response before scaling.

## 4. Quality gates before public launch

A green syntax or link check is necessary but not sufficient. The first public release is not complete until all of these are verified:

- Production database migration applied successfully and repeatability reviewed.
- Signup, email confirmation, login, logout and password recovery tested end-to-end.
- Profile creation and editing tested, including duplicate usernames and invalid inputs.
- Posts, comments and reactions tested across separate accounts.
- Connection requests tested for requester, recipient and unrelated third-party access.
- Private messages tested for sender, recipient and unrelated third-party access.
- Anonymous users cannot read private member data or protected content.
- Mobile usability, accessibility basics, broken links and page performance reviewed.
- Backup/restore and rollback procedures documented.
- Monitoring, abuse reporting, support contact and incident-response owner established.

## 5. Evolution over the next two decades

### Stage A — Reliable foundation
Finish and test the core community experience. Keep the system simple, observable and affordable. Establish clear data ownership and migration discipline.

### Stage B — Useful intelligence
Introduce opt-in recommendations for people, knowledge and opportunities. Explain why a recommendation appears, allow users to tune or disable it, and evaluate quality and fairness. AI must assist users and moderators, not silently make high-impact decisions about them.

### Stage C — A knowledge and opportunity network
Add verified learning resources, communities, portfolios, collaboration spaces, scholarships, jobs and project listings. Add verification and anti-fraud processes appropriate to each feature.

### Stage D — Open ecosystem
Offer documented APIs, safe integrations, export tools and interoperable identity/content features. Use standards where practical; avoid forcing users or partners into proprietary formats.

### Stage E — Scale responsibly
Only split services when measured traffic, reliability or team boundaries justify it. Introduce queues, caching, regional delivery, read replicas and service separation incrementally. Maintain tested disaster recovery and transparent governance.

## 6. Operating rules

- Measure retention by member-reported value and successful outcomes, not time spent alone.
- Do not promise impossible uptime, perfect security or guaranteed AI accuracy.
- Make architecture decisions in short records explaining context, trade-offs and date.
- Review dependencies, access permissions, data retention and abuse patterns regularly.
- Never launch a feature merely because its interface exists; launch it after its real workflow and access controls pass tests.

**Definition of done:** a feature is complete only when its user journey works in production, its permissions are tested, failures are handled, it is documented and it can be maintained by someone other than its original author.
