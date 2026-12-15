---
title: "The best minutes to schedule your GitHub Actions to avoid delays"
date: 2026-12-14 09:00 -0800
published: false
---

GitHub Actions allow you to schedule when an action will be repeatedly triggered. For example she'll see how, every morning GitHub Actions automatically scans my Docker images for CVEs using Trivvy, with a configuration block like this:

```yaml
on:
  schedule:
    - cron: "55 6 * * *"
      timezone: "America/Los_Angeles"
```

Because GitHub's platform is running probably millions of scheduled jobs all the time, they sometimes get a little... backed up and delayed. Sometimes hours, usually tens of minutes. So I did some empirical research to figure out the best times to schedule GitHub Actions to minimize delays. Briefly:

- `00:00` is the worst time to schedule, with 20+ minute delays between the scheduled time and when a job is actually run. 
- `:41` has the lowest median delay; `:55` has the lowest maximum.
- How you schedule (cron format, string, timezone) doesn't have an effect. 

Here's the details: 

![Heatmap of median delay for every minute of every UTC hour. Green means a short delay and red means a long one. The 00:00, 06:00 and 12:00 UTC rows are red until about half past the hour. Minutes 41 to 57 are green in most hours. Minute 59 is red in every hour.](/uploads/2026/gha-delay-heatmap.png)

![Box-and-whisker chart of delay for each minute of the hour. Minutes 0 to 13 usually start 8 to 13 minutes late. Their delays vary a lot. Delays shrink through the hour. Minutes 44 to 57 usually start 2 to 4 minutes late and vary little. Minute 59 jumps back up to about 11 minutes. Every minute's longest delay came from a backlog at midnight UTC. Those longest delays range from 27 to 55 minutes.](/uploads/2026/gha-delay-spread-by-minute.png)


### Methodology, briefly

A brief disclosure: I worked at GitHub from 2023-2025. I don't have any proprietary knowledge of how GitHub Actions work. 

I created a lot of scheduled workflows: one for each minute of the hour, and a bunch more that wrote the same schedules in different ways, such as with a timezone or a list of minutes, From November 24 to December 11, 2026, I compared when each run started with when it was scheduled

The workflows, scripts and data are all in [bensheldon/gha-delays](https://github.com/bensheldon/gha-delays). The charts are the meaningful bit.
