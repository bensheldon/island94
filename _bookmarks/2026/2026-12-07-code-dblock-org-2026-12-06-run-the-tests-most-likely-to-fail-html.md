---
link: https://code.dblock.org/2026/12/06/run-the-tests-most-likely-to-fail.html
date: 2026-12-07 16:56 UTC
published: true
title: Run the Tests Most Likely to Fail
tags: []
embedding:
  model: "sentence-transformers/all-MiniLM-L6-v2@1110a243:v3"
  digest: "7fedcdd6bc6a03a1"
  vector: "//33BgP98gf1Bv39APj49P7+BQP0AQQCBwH4Awf0AwIFCAr8APv7BwMB+AX7CfwDCP8HBPz++/z69gH/AQD4/fn6BgkI+wUM/gD7AAf+/Pzx8vYEAAMH/gH8CQIECQMJCwkBBgL+Ev4CAQv/A/wPAQwFDPsEAfoDCwkE/AX9EgAG+f0H+QkDBwcDAgT8APYH/v/3CwP3/P38APz/AAMHCQYG/gEHAgH5/AL+8/b3+gsAAvz+//71/AT+/wcBB/4JAQAFAQIN9wX4AAn2Df8AARAA//75C///8/wE/QP6/wD+Bf4HAwUO/P7///X0AwL4BfkAAfgFAPf/APkDAvoL/v8D9f8BAwP6CwD59wII//v//QEA/hUHAvv/+f70Bvb9/wP++wP2+wUE8wAJ8v7+Aff1/wUDCgIE/w37Agf5AQABAP0GBAb6A/UHBf/9A/oF/gD8/vwC/gT1CAIGAu4M/QL8+QYJBQcH+wb9//Py8/kA7wP6/AAB/wf4+QkB9/UH"
---

Frontrun reads Ruby’s Coverage counters with Coverage.peek_result after each test and subtracts the previous snapshot. The lines whose counts went up belong to that test. It never clears or stops the counters, so the totals in SimpleCov stay correct.
