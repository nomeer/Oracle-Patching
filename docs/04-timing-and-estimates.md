# Timing Benchmarks (for 4-Hour Window)

| Step | Test Result | Production Actual |
| :--- | :--- | :--- |
| RMAN Cold Backup & `robocopy` | Not measured | `____` min |
| RU `opatch apply` (`39898799`) | Not measured | `____` min |
| RU `datapatch -verbose` | ~19 min | `____` min |
| CSPU `opatch napply` (`40375216`) | ~2 min | `____` min |
| CSPU `datapatch -verbose` | ~2 min | `____` min |
| Shutdowns & Startups | Not measured | `____` min |

**Recommendation:** Keep the **4-hour** maintenance window request. Record the unmeasured production timings during this window for future patching cycles.
