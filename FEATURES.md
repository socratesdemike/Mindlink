# MINDLINK feature inventory

This inventory distinguishes code present in the repository from features that are only part of the product vision. A page or interface is not considered production-ready until its database migration, access rules and real user journey have been tested.

## Implemented in the current web prototype

- Email registration, sign-in, sign-out and password recovery flows.
- Member profiles with editable skills summaries and HTTPS portfolio links.
- Member directory with server-side search and progressive UUID keyset pagination.
- Community feed with posts, likes and comments.
- Connection requests and response flows.
- Private direct-message interface.
- In-app notification inbox for connection requests, accepted connections, new messages, post comments and likes (database migration and live workflow verification pending).
- Searchable member knowledge library for articles, courses, videos, documents, tools and research (database migration and live workflow verification pending).
- Opportunities board for jobs, scholarships, projects, learning and collaboration.
- Member blocking and reporting foundations.
- Database-side starter rate limits for high-volume member actions (migration and threshold testing pending).
- Moderator workspace, appeals and moderation notices.
- Privacy centre with data-export and account-deletion-request interfaces.
- Public product overview and responsive MINDLINK interface preview.

**Verification status:** these capabilities exist in the codebase, but this does not certify that they all work against the current production Supabase database. Database migrations, Row Level Security, grants and separate-account workflows must be tested before a production-readiness claim.

## Planned or not yet demonstrated as complete

- Public and private communities with join requests, manager approvals and member-only discussion spaces (database migration and live RLS verification pending).
- Advanced knowledge/resource library and learning pathways.
- Project collaboration workspaces and shared portfolios.
- Notifications and notification preferences.
- Intelligent, explainable discovery and recommendations.
- Rich media upload, processing and content delivery.
- Administrative operations, abuse/rate controls and support workflows.
- Native mobile applications and public developer APIs.
- Multi-region infrastructure and billion-account capacity.

## Definition of done

A feature is complete only when the user journey works, permissions are enforced by the backend, failure states are handled, automated checks pass, and the workflow is verified in the target environment. A visual preview or roadmap item is not a working feature.

## Prioritisation

Prioritise the safe first release before adding breadth: database correctness, authentication, member profiles, discovery, connections, posts, messaging, opportunities, reporting/blocking, privacy controls, backups and operational monitoring.
