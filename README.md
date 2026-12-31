# StudioDDC Dev Toolkits

Open-source toolkits by [StudioDDC](https://studioddc.com/) for WordPress and web development work.

| Toolkit | What it covers |
| --- | --- |
| [WordPress Static Migration](wordpress-static-migration/) | Validation for WordPress-to-static migrations: HTML completeness, broken links, missing assets, root-relative URLs, canonical URLs, redirects, sitemaps, robots.txt and structural comparison. |
| [Technical SEO for WordPress](technical-seo-wordpress/) | Technical SEO tools and reference docs: crawling, indexation, canonical URLs, redirects, structured data, sitemaps, robots.txt, internal linking, multilingual SEO and performance checks. |
| [WP-CLI Operations](wp-cli-operations/) | Safe WP-CLI automation for content operations, metadata, taxonomies, media, maintenance and bulk administration. |
| [Web Design System](web-design-system/) | A minimal, accessible, performance-conscious design system in plain HTML, CSS and vanilla JavaScript, with no build step or dependencies. |

Each toolkit keeps its own README, documentation and MIT license. Their full commit history from the former standalone repositories is preserved.

## Getting started

```bash
git clone https://github.com/studioddc/dev-toolkits.git
cd dev-toolkits
```

Then open the README of the toolkit you need. Each toolkit works on its own: run its commands from inside its folder. There is nothing to build or install at the root.

## Conventions

- Audit and validation scripts are read-only. Scripts that can change data default to a dry run and need an explicit `--confirm`.
- Examples use placeholder domains such as `example.com`. Never commit credentials or client data.
- Documentation, code and comments are in English.

## License

[MIT](LICENSE). Each toolkit folder also keeps its own `LICENSE` file.
