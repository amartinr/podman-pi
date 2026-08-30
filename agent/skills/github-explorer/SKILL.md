---
name: github-explorer
description: Explore, list, and search files in a GitHub repository without cloning. Uses the GitHub Git Trees API to efficiently list directory contents, fetch READMEs, and drill into subdirectories on demand. Use when the user asks to view repo structure, list files, explore a GitHub repository, or read files from a GitHub repo without cloning.
---

# GitHub Explorer

Use when the user asks to explore, list, or search files in a GitHub
repository without cloning.

## Flow

1. **Parse URL** → owner, repo, branch (default `main` → fallback `master`), path.
2. **List root** → `GET /repos/{owner}/{repo}/git/trees/{branch}` (format=json).
   Prefer this over Contents API: ~2-3 KB vs ~8-14 KB.
   Extract: `path`, `type` (blob/tree), `sha`.
3. **README** → check root for README, README.md, etc. If found,
   fetch first 512 chars via raw.githubusercontent.com.
4. **Subdirectories** → ONLY if explicitly requested.
   Use `GET /repos/{owner}/{repo}/git/trees/{sha}`.
5. **Search file** → BFS up to 2 levels. First match → fetch.
6. **Error** → if both `main` and `master` fail, verify with `/repos/{owner}/{repo}`.

## Escalation (phrase-agnostic)

| Intent | Action |
|---|---|
| "show repo / directory" | tree root only |
| "describe repo / what does it do" | tree root + README (512 chars) |
| "list files / show structure" | tree root + 1 subdir level |
| "read file X" | only that file |
| "explore more" | drill into requested area |

## Rules

- **Ambiguous → conservative**: never fetch file content unless the user
  names a file or explicitly asks to read something.
- **Lazy loading**: never list subdirectory trees without explicit request.
- **One level at a time**: list → confirm → drill deeper.
- **No parallel over-fetching**: one file at a time unless several are requested.
