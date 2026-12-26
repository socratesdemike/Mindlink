# Member talent showcase profiles

Apply `supabase/migrations/20261226_talent_showcase_profiles.sql` after the core MINDLINK schema.

Members can add a concise skills summary and an HTTPS portfolio/project link to their profile. The member directory can search the skills summary and show the portfolio link, helping members showcase abilities and discover collaborators.

The migration preserves existing profile rows. It adds a bounded skills field, an HTTPS-only portfolio URL and a trigram index when the `pg_trgm` extension is already installed. If the member-search migration has not been applied yet, the index block safely skips index creation; apply the member-search migration and rerun this migration to create the optional index.

Test with two member accounts: update one profile, search by a distinctive skill from the other account, confirm the portfolio link is HTTPS, and confirm one account cannot update another member's profile.
