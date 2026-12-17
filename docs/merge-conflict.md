# Merge Conflict Resolution

## Conflict Details
- **File:** `scripts/health_check.sh`
- **Cause:** Both `main` and `fix/disk-threshold-75` modified `DISK_THRESHOLD` on the same line (`85` on `main`, `75` on the feature branch).

## Resolution
Inspected the conflict markers (`<<<<<<< HEAD`, `=======`, `>>>>>>> fix/disk-threshold-75`), chose the stricter value (`DISK_THRESHOLD=75`) for earlier disk warnings, removed the markers, and committed the merge.
