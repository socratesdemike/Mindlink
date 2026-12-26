# MINDLINK community spaces

Apply `supabase/migrations/20261226_community_spaces.sql` after the core schema and block-enforcement migration.

The first community-space release supports:
- Creating public or private communities.
- Discovering active community listings.
- Joining public communities immediately.
- Requesting membership in private communities.
- Owner/moderator approval of pending membership requests.
- Publishing and reading posts inside communities.
- Leaving communities and manager removal of other members.

The directory loads 30 communities at a time using a stable UUID keyset cursor. The creator is assigned the owner membership by a database trigger. Regular members and moderators can leave; the owner cannot leave until ownership transfer is implemented. Community metadata is discoverable to signed-in members; private community posts and member lists remain restricted to active members. Member-block rules also hide blocked members from one another's community membership listings and hide posts authored by a blocked account.

## Access verification

Test with accounts A, B and C:
1. A creates a public community. A is its owner; B can discover and join; C can read posts only after joining.
2. A creates a private community. B can discover its listing and request to join but cannot read posts or member lists while pending.
3. A approves B. B can then read and publish posts.
4. B cannot approve another member or edit community ownership.
5. A can remove B; B then loses access to private posts.
6. A member cannot read or publish in a community after leaving.
7. A blocked member's community posts and membership listing are hidden from the blocking account, and vice versa.
8. Anonymous users cannot read community data.

The migration's SQL syntax checks do not prove RLS behaviour. Complete these independent-account tests before enabling public rollout.
