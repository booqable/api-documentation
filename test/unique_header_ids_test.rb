require 'test_helper'
require File.join(ROOT, 'lib/unique_header_ids')

class UniqueHeaderIdsTest < Minitest::Test
  def test_leaves_a_page_with_unique_ids_unchanged
    html = "<h1 id='orders'>Orders</h1>\n<h2 id='orders-2'>Orders</h2>"

    assert_equal html, unique_header_ids(html)
  end

  def test_keeps_the_first_header_and_numbers_the_repeats
    html = "<h2 id='check-availability'>A</h2><h2 id='check-availability'>B</h2><h2 id='check-availability'>C</h2>"

    assert_equal "<h2 id='check-availability'>A</h2><h2 id='check-availability-2'>B</h2><h2 id='check-availability-3'>C</h2>",
                 unique_header_ids(html)
  end

  def test_skips_numbers_already_taken_by_other_headers
    html = "<h3 id='http-request'>A</h3><h3 id='http-request-2'>B</h3><h3 id='http-request'>C</h3><h3 id='http-request-2'>D</h3>"

    assert_equal "<h3 id='http-request'>A</h3><h3 id='http-request-2'>B</h3><h3 id='http-request-3'>C</h3><h3 id='http-request-4'>D</h3>",
                 unique_header_ids(html)
  end

  def test_leaves_ids_on_other_elements_alone
    html = "<h1 id='orders'>Orders</h1><div id='orders'></div>"

    assert_equal html, unique_header_ids(html)
  end

  def test_returns_an_empty_page_unchanged
    assert_equal '', unique_header_ids('')
  end
end
