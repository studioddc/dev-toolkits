# WordPress-to-Static Migration Workflow

This document describes the generic migration workflow this toolkit is built
around. It is intentionally platform-agnostic with respect to the specific
static export tool used (WordPress export plugins, external crawlers, or
custom export scripts all produce the same category of output: a directory
of static HTML files and assets).

## Workflow Stages

1. **WordPress Source**
   The live or staging WordPress installation, treated as the source of
   truth for content and structure during the migration.

2. **Static Export**
   Generation of a static HTML export from the WordPress source. The export
   tool is not part of this toolkit; this toolkit validates its output.

3. **URL Rewriting**
   Internal links and asset references are reviewed against the intended
   deployment target, in particular the deployment base path. See
   `subdirectory-deployment.md` for the specific rule this toolkit enforces.

4. **Validation**
   Automated checks are run against the export: HTML completeness, broken
   internal links, missing assets, root-relative URL correctness, canonical
   URLs, redirects, sitemap, and robots.txt. See `validation-checklist.md`
   for the full checklist and the scripts that implement each check.

5. **Visual Structure Checks**
   Automated checks confirm structural presence, not visual correctness. Key
   templates (homepage, a representative content page, any custom template)
   should be reviewed manually in a browser before deployment.

6. **Deployment**
   The validated static export is deployed to its target location, whether
   that is the domain root or a subdirectory.

7. **Final Verification**
   Post-deployment, HTTP status validation and a spot check of key pages are
   run against the live URLs, not the local export, to confirm the
   deployment itself did not introduce new issues.

8. **WordPress Cleanup Only After Successful Validation**
   The source WordPress installation is retired or archived only after the
   static deployment has passed both pre-deployment validation and
   post-deployment verification. A migration is not complete because the
   export was generated; it is complete once the deployed result has been
   verified.

## Why Validation Is a Separate, Mandatory Stage

Static export tools can produce output that looks complete at a glance while
missing content, breaking navigation, or shipping links that will fail once
deployed to a different path than the one they were generated for. Treating
validation as an explicit, scripted stage -- rather than a visual pass over a
few pages -- is what makes this workflow repeatable across different
projects and export tools.
