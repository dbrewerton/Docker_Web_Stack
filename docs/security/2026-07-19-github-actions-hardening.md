# GitHub Actions Supply-Chain Hardening Decision Record

- **Repository:** `dbrewerton/Docker_Web_Stack`
- **Date:** 2026-07-19
- **Status:** Implemented on `main`
- **Implementation PR:** [#2](https://github.com/dbrewerton/Docker_Web_Stack/pull/2)
- **Merge commit:** `f526b73535052b108e2fc206d35d223f6c90dfa5`
- **Human decision owner:** Daniel Brewerton
- **AI implementation role:** Analyze findings, verify upstream references, propose controls, implement the approved change, and report validation limits.

## Context

Aikido reported three workflow supply-chain concerns in `.github/workflows/deploy.yml`:

1. `appleboy/scp-action@v0.1.7` used a mutable tag.
2. `appleboy/ssh-action@v1.0.3` used a mutable tag.
3. `actions/checkout@v4` persisted the default `GITHUB_TOKEN` because `persist-credentials` was not disabled.

Although Aikido reported only the two Appleboy actions for immutable pinning, the same control was applied to `actions/checkout` for a consistent workflow policy.

## Risk assessment

### Mutable action references

A version tag can be moved to a different commit if an upstream repository or maintainer account is compromised. A full commit SHA is immutable and makes the executed action source deterministic.

### Persisted checkout credentials

Checkout persists the workflow token in local Git configuration by default. Later steps, including third-party actions, may be able to read it. This workflow copies configuration files and runs remote Docker commands; it does not push commits and therefore does not require persisted Git credentials.

### Token permissions

The workflow only reads repository contents. Explicit `contents: read` permission follows least privilege and prevents dependence on broader repository defaults.

## Decision tree

### AI analysis path

1. Inspect the exact workflow on the default branch.
2. Confirm whether each finding is present.
3. Determine whether checkout credentials are required:
   - If the workflow pushes commits or tags, retain credentials only for the minimum necessary step.
   - If the workflow performs no Git writes, set `persist-credentials: false`.
4. Determine required token permissions:
   - If only repository files are read, set `permissions: contents: read`.
   - If additional permissions are required, grant only the named scopes.
5. Resolve each existing action tag directly against its upstream Git repository using `git ls-remote`.
6. Prefer a minimal security patch over unrelated action upgrades so deployment behavior remains unchanged.
7. Preserve readable version comments beside immutable SHA references.
8. Create a reviewable branch and PR.
9. Merge normally when human approval is explicit.
10. Use force only if separately justified and verified; no force was required.

### Human decision path

1. Human supplied the scanner findings.
2. AI confirmed the findings and proposed a consolidated patch.
3. Human stated: **“Approved on both modifications by AI per human.”**
4. AI created PR #2 without changing deployment behavior.
5. Human stated: **“Approval granted for merge to main with --force if required.”**
6. AI attempted the normal safe merge path first.
7. Normal merge succeeded; force was not used.
8. Human requested durable documentation of the human and AI decision paths.

## Approved implementation

```yaml
permissions:
  contents: read

jobs:
  deploy:
    steps:
      - name: Checkout Code
        uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683 # v4.2.2
        with:
          persist-credentials: false

      - name: Copy Stack Configurations to Server
        uses: appleboy/scp-action@917f8b81dfc1ccd331fef9e2d61bdc6c8be94634 # v0.1.7

      - name: Restart Docker Containers on Server
        uses: appleboy/ssh-action@029f5b4aeeeb58fdfe1410a5d17f967dacf36262 # v1.0.3
```

## SHA provenance

The immutable references were resolved directly from the corresponding upstream Git tags:

| Action | Human-readable version | Immutable commit |
|---|---:|---|
| `actions/checkout` | `v4.2.2` | `11bd71901bbe5b1630ceea73d27597364c9af683` |
| `appleboy/scp-action` | `v0.1.7` | `917f8b81dfc1ccd331fef9e2d61bdc6c8be94634` |
| `appleboy/ssh-action` | `v1.0.3` | `029f5b4aeeeb58fdfe1410a5d17f967dacf36262` |

Resolution method:

```bash
git ls-remote https://github.com/actions/checkout.git 'refs/tags/v4.2.2*'
git ls-remote https://github.com/appleboy/scp-action.git 'refs/tags/v0.1.7*'
git ls-remote https://github.com/appleboy/ssh-action.git 'refs/tags/v1.0.3*'
```

## Alternatives considered

### Keep mutable version tags

Rejected because tags do not provide immutable supply-chain provenance.

### Pin only the two actions reported by Aikido

Rejected because checkout executes code too, and a consistent full-SHA policy is easier to audit.

### Upgrade every action to its newest major version

Deferred. That would combine security hardening with behavioral upgrades and expand testing scope. The approved patch pins the already-used versions.

### Retain checkout credentials

Rejected because this workflow performs no authenticated Git writes.

### Force the merge

Not used. The human authorized force only if required, and the standard squash merge succeeded.

## Invariants preserved

The change did not alter:

- Secret names
- Server host or user handling
- SSH key handling
- Files copied to the server
- Deployment destination
- Remote working directory
- Docker pull or restart commands
- Push-to-`main` deployment trigger

## Validation and limitations

Completed:

- Verified the workflow content before and after the change.
- Resolved all pinned SHAs from upstream Git tags.
- Confirmed PR #2 was mergeable.
- Merged through the standard GitHub pull-request path.
- Confirmed no force operation was used.

Operational limitation:

The connected GitHub interface used during implementation could not inspect push-triggered workflow runs. Final deployment success must therefore be confirmed in the repository Actions history and on the target host.

## Rollback

If deployment behavior is unexpectedly affected:

1. Revert merge commit `f526b73535052b108e2fc206d35d223f6c90dfa5` through a new pull request.
2. Do not restore mutable tags as a permanent solution.
3. Investigate the failed pinned action commit or workflow permission requirement.
4. Apply a new reviewed full-SHA pin or narrowly scoped permission change.

## Future action-update procedure

For every action upgrade:

1. Review the upstream release and changelog.
2. Resolve the release tag to its full commit SHA from the upstream repository.
3. Update both the SHA and trailing version comment.
4. Keep `persist-credentials: false` unless authenticated Git writes are explicitly introduced.
5. Keep workflow permissions at the minimum required scopes.
6. Review the diff through a pull request.
7. Validate the deployment.
8. Record human approval and validation evidence.
