# Community feed keyset pagination

The feed loads 20 posts per page in descending primary-key order. The next request uses the last displayed post ID as a cursor; it does not use offsets or a fixed first-page ceiling. Each page fetches one extra post to determine whether more results exist.

Likes and comments are loaded only for the post IDs on the current page, limiting interaction queries to the visible page. Publishing a post, changing a like or submitting a comment refreshes the newest page so the member sees the latest state.

## Correctness and limits

- The primary-key ID provides a unique, stable ordering key.
- RLS remains responsible for visibility, including blocked-member rules.
- This removes the UI's 50-post cap; it does not prove unlimited storage, throughput or global-scale capacity.
- Comments per post are currently fetched as a group for the page; if activity grows substantially, comments should receive their own bounded pagination.
