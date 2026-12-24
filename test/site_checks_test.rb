require 'test_helper'
require 'tmpdir'
require 'support/site_checks'

class SiteChecksTest < Minitest::Test
  def test_broken_anchors_is_empty_when_every_anchor_has_a_target
    html = %(<a href="#orders">Orders</a><h1 id="orders">Orders</h1>)

    assert_empty SiteChecks.broken_anchors(html)
  end

  def test_broken_anchors_lists_anchors_without_a_target
    html = %(<a href="#orders">Orders</a><a href="#lines">Lines</a><h1 id="orders">Orders</h1>)

    assert_equal ['#lines'], SiteChecks.broken_anchors(html)
  end

  def test_broken_anchors_ignores_links_that_are_not_anchors
    html = %(<a href="https://booqable.com">Booqable</a><a href="#">Top</a>)

    assert_empty SiteChecks.broken_anchors(html)
  end

  def test_duplicate_ids_is_empty_when_ids_are_unique
    html = %(<h1 id="orders">Orders</h1><h2 id="orders-2">Orders</h2>)

    assert_empty SiteChecks.duplicate_ids(html)
  end

  def test_duplicate_ids_lists_ids_used_more_than_once
    html = %(<h1 id="orders">Orders</h1><h2 id="orders">Orders</h2>)

    assert_equal ['orders'], SiteChecks.duplicate_ids(html)
  end

  def test_missing_assets_is_empty_when_every_asset_exists
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'screen.css'), '')
      html = %(<link href="screen.css" rel="stylesheet"><a href="https://booqable.com">x</a>)

      assert_empty SiteChecks.missing_assets(html, dir)
    end
  end

  def test_missing_assets_lists_local_assets_that_do_not_exist
    Dir.mktmpdir do |dir|
      html = %(<link href="stylesheets/screen.css"><script src="javascripts/all.js"></script><img src="images/logo.png">)

      assert_equal %w[stylesheets/screen.css javascripts/all.js images/logo.png],
                   SiteChecks.missing_assets(html, dir)
    end
  end

  def test_missing_assets_ignores_external_urls_anchors_and_data_uris
    Dir.mktmpdir do |dir|
      html = %(<a href="mailto:support@booqable.com">x</a><a href="#top">x</a><img src="data:image/png;base64,AAAA"><script src="//cdn.example.com/a.js"></script>)

      assert_empty SiteChecks.missing_assets(html, dir)
    end
  end

  def test_root_relative_assets_is_empty_for_relative_links
    html = %(<link href="stylesheets/screen.css"><script src="javascripts/all.js"></script><a href="https://booqable.com">x</a>)

    assert_empty SiteChecks.root_relative_assets(html)
  end

  def test_root_relative_assets_lists_links_from_the_domain_root
    html = %(<link href="/stylesheets/screen.css"><img src="/images/logo.png"><script src="//cdn.example.com/a.js"></script>)

    assert_equal %w[/stylesheets/screen.css /images/logo.png], SiteChecks.root_relative_assets(html)
  end

  def test_unfingerprinted_assets_is_empty_when_css_and_js_have_a_hash
    html = %(<link href="stylesheets/screen-7b2dc11b.css" rel="stylesheet"><script src="javascripts/all-5d0d3d43.js"></script>)

    assert_empty SiteChecks.unfingerprinted_assets(html)
  end

  def test_unfingerprinted_assets_lists_css_and_js_without_a_hash
    html = %(<link href="stylesheets/screen.css" rel="stylesheet"><script src="javascripts/all.js"></script><link href="https://use.typekit.net/slm5iks.css" rel="stylesheet">)

    assert_equal %w[stylesheets/screen.css javascripts/all.js], SiteChecks.unfingerprinted_assets(html)
  end
end
