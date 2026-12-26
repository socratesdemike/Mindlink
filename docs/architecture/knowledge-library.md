# MINDLINK knowledge library

Apply `supabase/migrations/20261226_knowledge_library.sql` after the core schema and block-enforcement migration.

The library lets signed-in members publish and discover external learning resources, including articles, courses, videos, documents, tools and research. The application stores a title, summary, category, HTTPS URL and up to eight tags; members can also save and remove bookmarks to build a personal resource collection. MINDLINK does not host or copy third-party material.

## Access controls

- Only authenticated members can discover published resources.
- Members can publish only as themselves.
- Members can archive only their own resources.
- Members can view, add and remove only their own resource bookmarks; bookmarks can target only resources they are allowed to discover.
- Archived resources are visible only to their owner.
- Blocked members' resources are hidden from each other by the database policy.
- Anonymous access is revoked.

## Verification

Test with two ordinary accounts and one blocked pair:
1. A publishes a resource; B can discover it.
2. A archives it; B can no longer see it, while A can still see it.
3. B cannot update or archive A's resource.
4. Anonymous users cannot read the table.
5. After A blocks B, each account's resources are hidden from the other.

The feature is not production-verified until these checks pass in the target Supabase project.
