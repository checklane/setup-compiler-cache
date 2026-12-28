# setup-compiler-cache

A GitHub Action that sets up [ccache](https://ccache.dev) and [sccache](https://github.com/mozilla/sccache) on [Checklane](https://checklane.sh) Linux runners, so compiled code is reused between jobs.

> **Coming soon:** the ccache and sccache caches are not available yet. Until then the action installs the tools and warns that results are only kept until the job ends.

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
| `tools` | `ccache, sccache` | Which to set up: `ccache`, `sccache` or both |

## What each does

- **ccache** (C and C++): installed with apt if the runner doesn't have it. `gcc`, `g++` and `cc` go through it, so your build commands stay as they are.
- **sccache** (Rust): downloaded and checked, then set as Cargo's compiler wrapper. It also turns off Cargo's incremental builds, which sccache can't cache.

The action sets no storage of its own. A Checklane runner with the cache switched on for your organization already tells each tool where to keep its results, and a remote cache you set yourself still wins.
