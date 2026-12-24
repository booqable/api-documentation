require 'test_helper'
require File.join(ROOT, 'lib/toc_data')

class TocDataTest < Minitest::Test
  def test_nests_h2_under_h1_and_h3_under_h2
    toc = toc_data(<<~HTML)
      <h1 id="orders">Orders</h1>
      <h2 id="list-orders">List orders</h2>
      <h3 id="filters">Filters</h3>
      <h1 id="lines">Lines</h1>
    HTML

    assert_equal %w[orders lines], toc.map { |h| h[:id] }
    assert_equal ['list-orders'], toc[0][:children].map { |h| h[:id] }
    assert_equal ['filters'], toc[0][:children][0][:children].map { |h| h[:id] }
    assert_empty toc[1][:children]
  end

  def test_uses_header_text_without_tags_as_title
    toc = toc_data('<h1 id="the-order-object">The <code>order</code> object</h1>')

    assert_equal 'The order object', toc[0][:title]
  end

  def test_leaves_out_h4_and_deeper
    toc = toc_data('<h1 id="orders">Orders</h1><h4 id="note">Note</h4>')

    assert_equal ['orders'], toc.map { |h| h[:id] }
    assert_empty toc[0][:children]
  end

  def test_drops_headers_with_no_parent_level_before_them
    toc = toc_data('<h2 id="orphan">Orphan</h2><h1 id="orders">Orders</h1>')

    assert_equal ['orders'], toc.map { |h| h[:id] }
  end

  def test_returns_nothing_for_a_page_without_headers
    assert_empty toc_data('<p>No headers</p>')
  end
end
