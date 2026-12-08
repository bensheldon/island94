---
title: "One weird trick to start services like Postgres faster on GitHub Actions"
date: 2026-12-08 09:08 -0800
published: true
embedding:
  model: "sentence-transformers/all-MiniLM-L6-v2@1110a243:v3"
  digest: "8cfd7e2b3d25b904"
  vector: "Af/4/wb59QAIAv8I/fwD9Qz69gX3/v8G+fr1+PwDCPwLBP8VAvr2CAn3/gQL/fn4BAL//QX5BgL+APsAAPwA+QEBBPYIAAQG/wD0BQL8Ae8A+gUI9ggHBAX9BAr7AAwB9wP8/QX9BAUK9/4I/wEN/AkKAg7//QYBEP4B8f0GBgAD8xL8Bvb39AMF+QP7Af31//8EAgrr8/8F+wAA//8BBfb8/vIDCP/6/wL7Awv6/f8ICQwGA/b3AgYB9QwA/AEAAQX5AwEI/wX6+gP6DAD1+gX/+gX9/AAC8v38CAEE/gAE8AEOCf8EAQYDBgD6AvwE/v4CBQcJAQf6BwL5AvcDAv0H/v/6BP8DEfj+//oDAvrxBAD8AxAF+vv89QQD+wAB/vsF/wX/AgX1APf39vX6APgF/fn3Bv8MDQkE/PkH9QAGAwABAvgFCAAABQgE/QX///sB/PEA/fj2AwQEAv0GAPUB/P/8/QoD/P77Afv6/QYC+gQC/gUHBwP4BAf+9wL9"
---

The TLDR: If you're using a service with a ready-check on GitHub Actions, you might be able to speed up startup by ~10 seconds by choosing a shorter readiness interval.

…because the GitHub Actions platform has a separate and unconfigurable readiness-check with an aggressive incremental backoff formula that will almost certainly overshoot your service's actual readiness.

The change, using Postgres as an example, looks like this, changing the health interval from 10 seconds to 1 second:

```diff
  services:
    postgres:
      image: postgres:18
      options: >-
        --health-cmd pg_isready
-       --health-interval 10s
+       --health-interval 1s
        --health-timeout 5s
        --health-retries 5
```

You likely have code that looks like this because the `10s` value is [straight out of the GitHub Actions documentation and I have suggested to change it](https://github.com/github/docs/pull/43243).

### Getting into the details

As explained in [this `actions/runner` comment](https://github.com/actions/runner/issues/496#issuecomment-634735909) and [this one](https://github.com/actions/runner/issues/496#issuecomment-649957114), there's two different healthchecks happening in a GitHub Action:

> * Docker's built in health check system [which you can configure as `options`]
> * The runner polling the docker container health via the `docker inspect` command [which you can't configure]

The runner service performs an incremental backoff at intervals of approximately 2, 4, 8, 16, 32 seconds. This means that the check-in points are:

1. +2 seconds
2. +6 seconds (2 + 4 seconds)
3. +14 seconds (2 + 4 + 8 seconds)
4. +30 seconds (2 + 4 + 8 + 16 seconds)
5. +62 seconds (2 + 4 + 8 + 16 + 32 seconds)
6. +94 seconds (2 + 4 + 8 + 16 + 32 + 32 seconds)
7. ... and so forth at +32 every interval

So that means if you use a 10 second readiness interval on your docker health check, the GitHub Actions runner won't see that it's ready until +14 seconds. Which might be unnecessarily long depending on when your service actually started.
