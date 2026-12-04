# Performance run 2026-12-04T12:11:28+01:00

- Label: defer lunr only
- Target: live (https://www.40tude.fr)
- Commit: b8179b42+dirty
- Runs per page/profile: 5 (median kept)
- Lighthouse: 13.6.0, Mozilla/5.0  AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36

| Page | Profile | Perf | FCP | LCP | TBT | CLS | SI | Weight | Requests | search-data.json | Report |
|---|---|---|---|---|---|---|---|---|---|---|---|
| home | mobile | 100 | 1.08s | 1.08s | 47 ms | 0.005 | 1.08s | 390 KiB | 24 | 0 KiB | [html](home_mobile.html) |
| home | desktop | 100 | 0.32s | 0.32s | 0 ms | 0.002 | 0.32s | 386 KiB | 25 | 0 KiB | [html](home_desktop.html) |
| article | mobile | 73 | 4.49s | 4.49s | 73 ms | 0 | 4.49s | 1064 KiB | 14 | 0 KiB | [html](article_mobile.html) |
| article | desktop | 97 | 0.99s | 0.99s | 0 ms | 0 | 0.99s | 1064 KiB | 14 | 0 KiB | [html](article_desktop.html) |
