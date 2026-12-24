require 'nokogiri'

# Checks on the built HTML page. Each returns the problems it finds, so an
# empty list means the page passed.
module SiteChecks
  module_function

  # In-page links (href="#id") whose target id is not on the page.
  def broken_anchors(html)
    doc = Nokogiri::HTML(html)
    ids = doc.css('[id]').map { |node| node['id'] }

    doc.css('a[href^="#"]').map { |a| a['href'] }
       .reject { |href| href == '#' || ids.include?(href.delete_prefix('#')) }
       .uniq
  end

  # Ids used by more than one element, which break in-page links.
  def duplicate_ids(html)
    Nokogiri::HTML(html).css('[id]').map { |node| node['id'] }
            .tally.select { |_, count| count > 1 }.keys
  end

  # Local stylesheets, scripts and images the page refers to that are not
  # in +root+.
  def missing_assets(html, root)
    local_assets(html)
      .map { |ref| ref.split(/[?#]/).first }
      .reject { |path| File.exist?(File.join(root, path)) }
      .uniq
  end

  # Local assets linked from the domain root ("/stylesheets/...").
  def root_relative_assets(html)
    local_assets(html).select { |ref| ref.start_with?('/') }.uniq
  end

  # Local stylesheets and scripts without a content hash in their name.
  def unfingerprinted_assets(html)
    local_assets(html)
      .select { |ref| ref.match?(/\.(css|js)\z/) }
      .reject { |ref| ref.match?(/-\h{8}\.(css|js)\z/) }
      .uniq
  end

  # Stylesheets, scripts and images served from this site.
  def local_assets(html)
    doc = Nokogiri::HTML(html)
    refs = doc.css('link[href]').map { |n| n['href'] } +
           doc.css('script[src], img[src]').map { |n| n['src'] }

    refs.reject { |ref| ref.match?(%r{\A(?:[a-z][a-z0-9+.-]*:|//|#)}i) }
  end
end
