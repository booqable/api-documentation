require 'test_helper'
require 'middleman-core'
require 'middleman-core/renderers/redcarpet'
require File.join(ROOT, 'lib/unique_head')

class UniqueHeadTest < Minitest::Test
  def render(markdown)
    Redcarpet::Markdown.new(UniqueHeadCounter.new).render(markdown)
  end

  def test_uses_the_parameterized_header_text_as_id
    assert_equal "<h1 id='list-all-orders'>List all orders</h1>", render('# List all orders').strip
  end

  def test_strips_html_tags_from_the_id
    assert_includes render('## The <code>order</code> object'), "id='the-order-object'"
  end

  def test_numbers_repeated_headers_so_ids_stay_unique
    html = render("# Orders\n\n## Orders\n\n### Orders")

    assert_includes html, "<h1 id='orders'>"
    assert_includes html, "<h2 id='orders-2'>"
    assert_includes html, "<h3 id='orders-3'>"
  end

  def test_hashes_headers_that_parameterize_to_nothing
    html = render('# 注文')

    assert_includes html, "id='#{Digest::SHA1.hexdigest('注文')[0, 10]}'"
  end

  def test_counts_headers_per_renderer
    render('# Orders')

    assert_includes render('# Orders'), "id='orders'"
  end
end
