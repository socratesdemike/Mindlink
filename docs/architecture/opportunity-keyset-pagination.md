# Opportunity directory keyset pagination

The opportunity directory loads 30 open records at a time, ordered by descending numeric ID. The next page uses the last displayed ID as a cursor, so the interface does not stop at a fixed first-page cap or use increasingly expensive offset pagination.

Category filters are applied by the database before pagination. Changing the filter resets the cursor and starts a new query. The page fetches one extra row to determine whether another page exists.

## Correctness notes

- The primary-key ID provides a stable, unique ordering key.
- The query is scoped to open opportunities; the database RLS policy remains the authority for visibility.
- New records appear when the user refreshes or restarts the listing.
- This improves listing pagination; it does not prove global-scale database capacity.
- Keep an eye on the numeric ID ordering assumption if the product later moves to a different key strategy.
