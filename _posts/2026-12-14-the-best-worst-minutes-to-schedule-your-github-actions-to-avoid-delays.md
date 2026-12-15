---
title: "The best and worst minutes to schedule your GitHub Actions to avoid delays"
date: 2026-12-14 09:00 -0800
published: true
---

[![Heatmap of median delay for each minute and hour UTC. Green is a short delay and red is a long delay.](/uploads/2026/gha-delay-heatmap.png)](/uploads/2026/gha-delay-heatmap.png)

GitHub Actions allow you to schedule when an action will be repeatedly triggered. For example she'll see how, every morning GitHub Actions automatically scans my Docker images for CVEs using Trivvy, with a configuration block like this:

```yaml
on:
  schedule:
    - cron: "55 6 * * *"
      timezone: "America/Los_Angeles"
```

Because GitHub's platform is running zillions of scheduled jobs all the time, they sometimes get a little... backed up and delayed. Sometimes for hours, usually tens of minutes. I did some empirical research to figure out the best times to schedule GitHub Actions to minimize delays.

Takeaways:

- The **best minute** to minimize delay is `:55`. Runs at `:55` started about 2 minutes late. 90% of them started within 4 minutes. The longest delay was 28 minutes. `:41` has a slightly lower median delay, but 10% of its runs started more than 10 minutes late.
- The **worst minutes** for schedule delay are `:59` through `:13`. They typically start 9 to 14 minutes late; sometimes more than 40 minutes late.
- The UTC hours of `00:00`, `06:00` and `12:00` **had the longest delays**.
- Hourly workflows never had a **run skipped**. Workflows scheduled more often than every 15 minutes saw runs skipped. Actions skipped ~60% of the runs of workflows scheduled every 5 minutes. It skipped 92% of the runs of workflows scheduled every minute. No workflow ran more often than about once every 10 minutes.
- The **cron expression format** made no difference. Ranges, lists, named days or timezone all had similar schedule delays.
- **Dependabot** schedules had similar delays to Actions schedules at the same minutes.

[![Box-and-whisker chart of delay for each minute of the hour.](/uploads/2026/gha-delay-spread-by-minute.png)](/uploads/2026/gha-delay-spread-by-minute.png)

### Methodology, briefly

A brief disclosure: I worked at GitHub from 2023-2025. I don't have any proprietary knowledge of how GitHub Actions work.

I created a lot of scheduled workflows: one for each minute of the hour, and a bunch more that wrote the same schedules in different ways, such as with a timezone or a list of minutes, From November 24 to December 15, 2026, I compared when each run started with when it was scheduled.

The workflows, scripts and data are all in [`bensheldon/gha-delays`](https://github.com/bensheldon/gha-delays). The charts are the meaningful bit.

Aside: I assume that by sharing this it will cause developers to redistribute their schedules and that will change the answer for what are the best minutes in the future.
