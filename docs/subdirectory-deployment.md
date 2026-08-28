# Subdirectory Deployment and Root-Relative URLs

## The Problem

WordPress commonly generates internal links and asset references as
root-relative paths: paths beginning with a single `/`, such as
`/about/` or `/assets/css/style.css`. A root-relative path resolves against
the domain root, not against the current page's directory.

This is correct when the site is deployed at the domain root, for example
`https://example.com/`. It becomes incorrect the moment the static export is
deployed inside a subdirectory, for example
`https://static.example.com/project/`. A root-relative reference such as
`/about/` will resolve to `https://static.example.com/about/`, not
`https://static.example.com/project/about/`. The link silently points
outside the intended static project directory.

This failure mode is easy to miss because the export still looks correct
when opened locally or from the domain root, and individual links may still
return an HTTP response -- just from the wrong location.

## The Rule

**Every root-relative reference in a static export deployed inside a
subdirectory must be rewritten to include that subdirectory's base path.**

A reference such as `/about/` deployed under base path `/project` must
become `/project/about/`. This applies to navigation links, internal content
links, canonical URLs, sitemap entries, and asset references (stylesheets,
scripts, images).

An export must never ship with a reference that, once deployed, resolves
outside the intended static project directory.

## How This Toolkit Enforces the Rule

`scripts/check-root-relative-urls.sh` accepts an optional base path argument.

- When a base path is supplied, every root-relative reference in the export
  is checked against it. Any reference that does not start with the base
  path is flagged as `[NEEDS REWRITE]` and the script exits with a non-zero
  status.
- When no base path is supplied, the script assumes root deployment and
  lists root-relative references for awareness only.

This check should always be run with the real intended base path before a
subdirectory deployment, not left at its root-deployment default.

## Practical Guidance

- Decide the final deployment base path before generating the static export,
  not after.
- If the export tool supports configuring a base path or base href directly,
  prefer that over post-processing the exported files.
- If post-processing is required, rewrite root-relative references
  consistently across HTML, sitemap.xml, and any inline references to
  canonical URLs.
- Re-run `check-root-relative-urls.sh` with the real base path after any
  rewriting step, not just once at the start.
