# Database-side anti-abuse rate limits

Apply `supabase/migrations/20261226_abuse_rate_limits.sql` after the core schema, knowledge-library and community-spaces migrations.

The migration adds database-side per-member insert limits for posts, comments, messages, connection requests, opportunities, reports, community posts and knowledge resources. It uses transaction-scoped advisory locks so concurrent requests for the same member/action type cannot trivially race past the count check.

## Starter limits

| Action | Limit |
|---|---:|
| Posts | 10 per hour |
| Comments | 40 per hour |
| Messages | 60 per hour |
| Connection requests | 20 per day |
| Opportunities | 5 per day |
| Reports | 10 per day |
| Community posts | 20 per hour |
| Knowledge resources | 10 per day |

These are conservative starter settings, not a substitute for bot detection, CAPTCHA, edge-level abuse controls or operational moderation. Tune them from observed pilot usage and provide an appeal/support path for false positives.

## Verification

Test in a non-production or controlled account:
- Actions below each threshold succeed.
- The next action above a threshold is rejected with a clear retry-later message.
- Another account has an independent limit.
- Concurrent attempts do not exceed the configured threshold.
- A new time window permits activity again.

The trigger function is SECURITY DEFINER, uses an empty search path, is not executable by API roles directly and only accepts a fixed allowlist of table/column pairs.
