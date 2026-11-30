# Copy `last_modified_date` into `last_modified_at` for every page.
#
# Why: the site stores the update date in `last_modified_date` (set by tools/hooks/pre-commit,
# used by the footer, the sitemap and the RSS feed). jekyll-seo-tag, which writes the JSON-LD
# block in the <head>, reads `last_modified_at` instead. Without this plugin the JSON-LD
# "dateModified" always equals "datePublished", so Google never sees that an article was updated.
#
# Doing it at build time keeps a single source of truth: no extra line in the front matter,
# nothing for the pre-commit hook to maintain, and it applies to all pages at once.
# A page that sets `last_modified_at` explicitly keeps its own value.
#
# Works because the site is built by GitHub Actions (.github/workflows/pages.yml) and by
# tools/local/jekyll-local.sh, not by the legacy GitHub Pages builder that ignores _plugins/.

#
# The home page and the category index pages carry a fake 1964 last_modified_date (keeps them
# out of "recently updated"). It is not a real date, so it is not copied.

Jekyll::Hooks.register :pages, :post_init do |page|
  date = page.data["last_modified_date"]
  next unless date.respond_to?(:year) && date.year >= 2000
  page.data["last_modified_at"] ||= date
end
