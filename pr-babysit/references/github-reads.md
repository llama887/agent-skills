# Read PR state completely

Use a connected GitHub tool when it exposes the necessary fields and pagination. Otherwise use authenticated `gh`. Bind the confirmed repository and PR number, then inspect:

```bash
gh pr view "$pr_number" --repo "$pr_repo" --json url,state,isDraft,baseRefName,baseRefOid,headRefName,headRefOid,mergeable,mergeStateStatus,reviewDecision
gh pr diff "$pr_number" --repo "$pr_repo"
gh pr checks "$pr_number" --repo "$pr_repo" --required
gh api --paginate "repos/$pr_repo/issues/$pr_number/comments?per_page=100"
gh api --paginate "repos/$pr_repo/pulls/$pr_number/reviews?per_page=100"
gh api --paginate "repos/$pr_repo/pulls/$pr_number/comments?per_page=100"
gh api --paginate "repos/$pr_repo/commits/$pr_head_sha/check-runs?per_page=100"
gh api --paginate "repos/$pr_repo/commits/$pr_head_sha/statuses?per_page=100"
```

`gh pr checks` has nonzero statuses for pending/failing checks. Inspect output rather than treating any nonzero result as a network failure. When protection is unreadable, the required-check query and repository CI aggregator can help, but missing permission is not proof of an empty policy. Rediscover required check contexts from GitHub or repo configuration rather than hard-coding them.

REST inline comments do not expose whether threads are resolved. Use GraphQL to page the threads. Bind `pr_owner`, `pr_name`, and integer `pr_number` from the confirmed repository. This query includes the first 100 comments in each thread and exposes whether more remain.

```bash
gh api graphql --paginate \
  -F owner="$pr_owner" -F name="$pr_name" -F number="$pr_number" \
  -f query='
query($owner:String!,$name:String!,$number:Int!,$endCursor:String) {
  repository(owner:$owner,name:$name) {
    pullRequest(number:$number) {
      reviewThreads(first:100,after:$endCursor) {
        pageInfo { hasNextPage endCursor }
        nodes {
          id isResolved isOutdated path line
          comments(first:100) {
            pageInfo { hasNextPage endCursor }
            nodes { id databaseId body url createdAt author { login } commit { oid } }
          }
        }
      }
    }
  }
}'
```

If a thread's comments have another page, query that thread by its node ID using `node(id:$id) { ... on PullRequestReviewThread { comments(first:100,after:$endCursor) { pageInfo { hasNextPage endCursor } nodes { id body url createdAt author { login } commit { oid } } } } }` and page until complete. Do not assume the outer pagination covers nested comments.

Read the PR head again after collecting evidence. If it changed, discard readiness conclusions and refresh affected evidence. Summarize large check payloads without printing token-bearing details URLs. Keep raw evidence out of tracked files.

Submitted approvals and change requests have commit IDs. Verify freshness and current policy. For comments without a revision, use the text and code to establish whether the concern still applies. Never drop an unresolved concern solely because its timestamp precedes the latest push.

GraphQL and REST have separate rate limits. If GraphQL is exhausted, REST can supply PR metadata, checks, reviews and comments. It cannot establish unresolved-thread state on its own. Record that gap and wait for the supported watcher or hand off; do not hammer either API.
