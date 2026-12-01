# Previous / Next / Chapter links at the bottom of every "Coding Interview Patterns in Rust" problem.
#
# Why: the ~110 problem pages were only reachable from the sidebar. Google crawled many of them
# but did not index them ("Crawled - currently not indexed"): short pages with no internal link
# pointing to them. These links chain every problem to its neighbors and to its chapter page.
#
# Why a plugin and not a line in each page: editing 110 pages would bump their last_modified_date
# (pre-commit hook) and flood "recently updated" on the home page and in the RSS feed. The links
# are added at build time instead; the .md files stay untouched.
#
# How it works:
# - A chapter is a folder under 007_coding_interview_patterns/ (01_two_pointers/ ...). Its index.md
#   is the chapter page (intro + problem list), hidden from the sidebar with nav_exclude.
# - Inside a chapter, problems are ordered like in the book: "pNNN - ..." pages by page number,
#   then "bonusNNN - ..." pages by number.
# - The first problem links back to its chapter page; the last one links to the next chapter page.
#
# Works because the site is built by GitHub Actions (.github/workflows/pages.yml) and by
# tools/local/jekyll-local.sh, not by the legacy GitHub Pages builder that ignores _plugins/.

module CipNav
  SERIES_DIR = "/007_coding_interview_patterns/".freeze

  # Book order: regular pages first, then bonus pages, each by number.
  def self.sort_key(page)
    title = page.data["title"].to_s
    bonus = title.start_with?("bonus") ? 1 : 0
    number = title[/\d+/].to_i
    [bonus, number, title]
  end

  def self.link(page, baseurl)
    "[#{page.data['title']}](#{baseurl}#{page.url})"
  end
end

Jekyll::Hooks.register :site, :pre_render do |site|
  baseurl = site.config["baseurl"].to_s
  # Pages are matched on their source path, not their URL: the series page has a permalink
  # (/coding_interview_patterns/), so its URL no longer contains the folder name.
  pages = site.pages.select { |p| p.path.include?(CipNav::SERIES_DIR) && p.name.end_with?(".md") }
  series = pages.find { |p| p.path.end_with?("#{CipNav::SERIES_DIR}index.md") }
  chapters = pages.select { |p| p.name == "index.md" && p != series }.sort_by(&:path)
  next if series.nil? || chapters.empty?

  chapters.each_with_index do |chapter, ci|
    problems = pages.select { |p| File.dirname(p.path) == File.dirname(chapter.path) && p.name != "index.md" }
                    .sort_by { |p| CipNav.sort_key(p) }
    next_chapter = chapters[ci + 1]

    problems.each_with_index do |page, i|
      prev_link = i.zero? ? "#{CipNav.link(chapter, baseurl)} (chapter intro)" : CipNav.link(problems[i - 1], baseurl)
      next_link =
        if i < problems.size - 1
          CipNav.link(problems[i + 1], baseurl)
        elsif next_chapter
          "#{CipNav.link(next_chapter, baseurl)} (next chapter)"
        else
          "#{CipNav.link(series, baseurl)} (all chapters)"
        end

      page.content = page.content.to_s + <<~MD


        ----

        * **Chapter:** #{CipNav.link(chapter, baseurl)}, part of #{CipNav.link(series, baseurl)}
        * **Previous:** #{prev_link}
        * **Next:** #{next_link}
      MD
    end
  end
end
