require 'test_helper'
require 'open3'
require 'yaml'
require 'support/site_checks'

# Builds the site once and checks every page it generates.
class SiteTest < Minitest::Test
  BUILD_DIR = File.join(ROOT, 'build')
  SOURCE_DIR = File.join(ROOT, 'source')

  def self.build!
    @build ||= Dir.chdir(ROOT) { Open3.capture2e('bundle', 'exec', 'middleman', 'build', '--clean') }
  end

  # Source pages (not layouts or partials) and the HTML file each becomes.
  def self.pages
    Dir.glob('*.html.*', base: SOURCE_DIR).to_h { |source| [source, source[/\A.+?\.html/]] }
  end

  def setup
    output, status = self.class.build!
    flunk "middleman build failed:\n#{output}" unless status.success?
  end

  def each_page
    self.class.pages.each do |source, built|
      path = File.join(BUILD_DIR, built)
      assert File.exist?(path), "#{source} did not build to #{built}"

      yield built, File.read(path), source
    end
  end

  def front_matter(source)
    YAML.safe_load(File.read(File.join(SOURCE_DIR, source)).split(/^---$/)[1]) || {}
  end

  def test_builds_at_least_the_index_page
    assert_includes self.class.pages.values, 'index.html'
  end

  def test_has_no_links_to_missing_sections
    each_page { |page, html| assert_empty SiteChecks.broken_anchors(html), page }
  end

  def test_has_no_duplicate_ids
    each_page { |page, html| assert_empty SiteChecks.duplicate_ids(html), page }
  end

  def test_has_every_stylesheet_script_and_image_it_refers_to
    each_page { |page, html| assert_empty SiteChecks.missing_assets(html, BUILD_DIR), page }
  end

  # GitHub Pages serves the site under /api-documentation/, so a link from
  # the domain root would miss.
  def test_links_to_local_assets_relatively
    each_page { |page, html| assert_empty SiteChecks.root_relative_assets(html), page }
  end

  # Hashed file names make browsers fetch the new CSS and JS after a deploy.
  def test_links_to_fingerprinted_stylesheets_and_scripts
    each_page { |page, html| assert_empty SiteChecks.unfingerprinted_assets(html), page }
  end

  def test_compiles_the_stylesheets
    css_files = Dir.glob(File.join(BUILD_DIR, 'stylesheets/*.css'))
    refute_empty css_files

    css_files.each do |file|
      css = File.read(file)
      refute_match(/^\s*@import\s|^\s*\/\/|\$[a-z-]+\s*:/, css, "#{File.basename(file)} still contains SCSS")
      assert_includes css, '.content', "#{File.basename(file)} is missing the page styles"
    end
  end

  def test_uses_the_title_from_the_front_matter
    each_page do |page, html, source|
      title = front_matter(source)['title'] || 'API Documentation'

      assert_includes html, "<title>#{title}</title>", page
    end
  end

  def test_renders_every_included_section
    each_page do |page, html, source|
      Array(front_matter(source)['includes']).each do |name|
        title = File.read(File.join(SOURCE_DIR, "includes/_#{name}.md"))[/^# (.+)$/, 1]

        assert_includes html, ">#{title}</h1>", "#{page}: the #{name} include is missing"
      end
    end
  end

  def test_adds_language_tab_classes_to_code_blocks
    html = File.read(File.join(BUILD_DIR, 'index.html'))

    assert_includes html, 'class="highlight json tab-json"'
    assert_includes html, 'class="highlight shell tab-shell"'
  end

  def test_does_not_claim_a_custom_domain
    refute File.exist?(File.join(BUILD_DIR, 'CNAME')),
           'developers.booqable.com belongs to boomerang-api-documentation'
  end
end
