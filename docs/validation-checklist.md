# Migration Validation Checklist

A static migration must not be considered successful because deployed URLs
return HTTP 200. HTTP status confirms a server responded; it does not
confirm the page is complete, correctly linked, or search-engine ready. This
checklist and the scripts behind it are designed to validate the parts an
HTTP status check cannot see.

## Pre-Deployment Checklist

| Area | Script | What It Catches |
|---|---|---|
| HTML Completeness | `scripts/check-html-completeness.sh` | Missing title, heading, navigation, main content region, or meta description; truncated exports |
| Broken Internal Links | `scripts/check-broken-links.sh` | Internal links that do not resolve to a file in the export |
| Missing Assets | `scripts/check-missing-assets.sh` | Referenced images, stylesheets, or scripts that do not exist in the export |
| Root-Relative URLs | `scripts/check-root-relative-urls.sh` | References that will resolve outside the intended directory once deployed to a subdirectory (see `subdirectory-deployment.md`) |
| Canonical URLs | `scripts/check-canonical-and-redirects.sh` | Missing canonical tags, or canonical tags pointing to a staging or incorrect domain |
| Redirects | `scripts/check-canonical-and-redirects.sh` | Structural issues in a redirects mapping file: duplicate sources, self-redirects, missing destinations |
| Sitemap | `scripts/check-sitemap-robots.sh` | Missing sitemap.xml, malformed sitemap, entries referencing the wrong domain |
| Robots.txt | `scripts/check-sitemap-robots.sh` | Missing robots.txt, a blanket `Disallow: /` left over from staging, missing or incorrect Sitemap directive |
| Structural Comparison | `scripts/compare-structure.sh` | Pages that exported with a materially different heading structure or word count than the source, indicating an incomplete export |

## Post-Deployment Checklist

| Area | Script | What It Catches |
|---|---|---|
| HTTP Status | `scripts/check-http-status.sh` | Broken URLs, unexpected redirect chains, or failures introduced by the deployment itself |

## What This Checklist Does Not Replace

- A manual review of key page templates in a real browser, including
  responsive behavior.
- Visual comparison of critical pages against the original design intent.
- A check of any interactive or JavaScript-dependent functionality that a
  static export cannot reproduce by nature.

## Running the Full Checklist

`scripts/run-all-checks.sh <config-file>` runs every applicable check in
sequence against a single project configuration file and prints a pass/fail
summary. See `examples/migration.env.example` for the configuration format.
