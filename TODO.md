# TODO - Filter city/state -> locality for property fetch

## Step 1: Understand current filter flow

- Confirm which fields are sent to backend from `PropertyService.getDealerProperties`.
- Confirm how `PropertiesScreen` and `PropertyProvider` pass selected state/city.

## Step 2: Plan code change

- Update `PropertyService.getDealerProperties` to send selected values into `locality` (not `city`/`state`) when fetching properties.
- Keep pagination logic intact (`loadMoreProperties`).

## Step 3: Implement code updates

- Modify `PropertyService` request body mapping.

## Step 4: Validate

- Ensure compilation passes.
- Manually verify UI selection triggers fetch and results show locality-based filtering.
