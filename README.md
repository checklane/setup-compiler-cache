# setup-compiler-cache

Sets up [ccache](https://ccache.dev) and [sccache](https://github.com/mozilla/sccache) on [Checklane](https://checklane.sh) Linux runners to reuse compiled code across jobs.

> **Preview:** Checklane's ccache and sccache caches work only for organizations in the preview, once switched on under Settings → Caching. Otherwise the action still installs the tools and warns that results only last until the job ends.

## Quick start

```yaml
jobs:
  build:
    runs-on: checklane-4vcpu
    steps:
      - uses: actions/checkout@v7
      - uses: checklane/setup-compiler-cache@v1
      - run: cargo build --locked
```

## Inputs

| Input | Default | What it does |
| --- | --- | --- |
| `tools` | `ccache, sccache` | Tools to set up: `ccache`, `sccache` or both, separated by commas or newlines |

## What each does

- **ccache** (C and C++): installed with apt if the runner doesn't have it. `gcc`, `g++` and `cc` go through it, so your build commands stay as they are.
- **sccache** (Rust): downloaded and verified, then set as Cargo's compiler wrapper. It also turns off Cargo's incremental builds, which sccache can't cache.

The action doesn't set up storage of its own. When the cache is on for a job, the runner tells each tool where to keep its results. A remote cache you set yourself still takes priority.
