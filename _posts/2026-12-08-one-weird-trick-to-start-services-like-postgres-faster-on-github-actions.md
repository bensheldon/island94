---
title: "One weird trick to start services like Postgres faster on GitHub Actions"
date: 2026-12-08 09:08 -0800
published: true
embedding:
  model: "sentence-transformers/all-MiniLM-L6-v2@1110a243:v3"
  digest: "92f966c54b388730"
  vector: "Av/4AAj39QEJAf8I/fsB9Qr69gX2/wAG+/r0+P0DCfwMBAAWA/r1Bgj4/wQM/fn4BAL+/QX6BAL+APsAAPz/+gIBA/YI/wQGAAD1BQH8Au8A+gUH9QgHBAL9BQn7AQsA9wP9/gT+AwUK+f4H/wEN/AgKAw3//AUAEf0A7/0FBQAE9BL9B/b48wQF9wP7APz2/QADAwnq8/8E/f8AAf8ABvf7//MFB//6AAL8Agv6/AAJCgsFA/j2AgUB9Q3//gL/AAb5BAEJ/gb6+QP7CwD1/AYA+gb8/AAC8v78CQED/QAD8QEOCf4EAQYEBwD5AvwF/vwBBggKAAf5BwL5A/gDAv0I/v/5BAABEfj+//sCAvryAwH9AhAF+vv78wMC+/4B/fsG/gX+AgX1APf39vX6APgF/vn4Bv8KDAoD/PkG9QAHBAABAfcECAAABAgD/QX+/vwB+/H//ff2AgUDA/0H//QC/f/+/QsE+v38Afr6/QYD+QYC/AQGBwL4BAb99wH9"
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

> * Docker's built in health check system
> * The runner polling the docker container health via the `docker inspect` command

The runner service performs an incremental backoff at intervals of approximately 2, 4, 8, 16, 32 seconds. This means that the check-in points are:

1. +2 seconds
2. +6 seconds (2 + 4 seconds)
3. +14 seconds (2 + 4 + 8 seconds)
4. +30 seconds (2 + 4 + 8 + 16 seconds)
5. +62 seconds (2 + 4 + 8 + 16 + 32 seconds)
6. +94 seconds (2 + 4 + 8 + 16 + 32 + 32 seconds)
7. ... and so forth at +32 every interval

So that means if you use a 10 second readiness interval on your docker health check, the GitHub Actions runner won't see that it's ready until +14 seconds. Which might be unnecessarily long depending on when your service actually started.
