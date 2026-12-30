require "jekyll"
require "minitest/autorun"
require "nokogiri"
require "time"
require "uri"

ROOT = File.expand_path("..", __dir__)
OUTPUT = File.expand_path(ARGV.first && !ARGV.first.start_with?("-") ? ARGV.shift : "_site", ROOT)

class SiteTest < Minitest::Test
  def setup
    @config = Jekyll.configuration("source" => ROOT, "quiet" => true)
  end

  def test_sitemap_has_valid_unique_urls_and_generated_archives
    urls = sitemap.xpath("//s:url/s:loc", "s" => sitemap_namespace).map(&:text)

    refute_empty urls
    assert_equal urls.uniq, urls
    assert_includes urls, absolute_url("/")
    assert_includes urls, absolute_url("/tags/")
    assert_includes urls, absolute_url("/category/self-hosting/")
    refute_includes urls, absolute_url("/404.html")
    refute_includes urls, absolute_url("/archive/")

    urls.each do |url|
      uri = URI.parse(url)
      assert_equal URI.parse(absolute_url("/")).host, uri.host
      assert_equal "https", uri.scheme
    end
    sitemap.xpath("//s:lastmod", "s" => sitemap_namespace).each do |date|
      Time.iso8601(date.text)
    end
  end

  def test_published_urls_and_updated_dates
    [
      "/blog/2017/07/23/training-program/",
      "/blog/2017/08/02/monitoring-a-cluster-of-raspberry-pi-with-nagios/"
    ].each do |url|
      assert File.file?(output_file("#{url}index.html")), "Missing published URL #{url}"
      assert sitemap_entry(url), "Missing sitemap URL #{url}"
    end

    {
      "/blog/2013/03/08/display-github-repositories-on-jekyll/" => "2017-09-14T18:00:00Z",
      "/blog/2015/12/28/update-your-nikon-dslr-firmware-on-ubuntu/" => "2019-03-01T20:00:00Z",
      "/blog/2022/11/17/using-multiple-ssh-keys-concurrently/" => "2023-08-22T12:00:00+02:00"
    }.each do |url, expected|
      entry = sitemap_entry(url)
      refute_nil entry, "Missing sitemap URL #{url}"
      date = entry.at_xpath("s:lastmod", "s" => sitemap_namespace)
      refute_nil date, "Missing update date for #{url}"
      assert_equal Time.iso8601(expected), Time.iso8601(date.text)
    end
  end

  def test_page_and_post_languages
    assert_equal "fr", html("/cv/index.html").at_css("html")["lang"]
    assert_equal "en-US", html("/resume/index.html").at_css("html")["lang"]
    assert_equal "en-US", html("/blog/2026/12/29/wiki/index.html").at_css("html")["lang"]
  end

  def test_related_posts_are_relevant_and_not_hidden_or_duplicated
    site = Jekyll::Site.new(@config)
    site.reset
    site.read
    posts = site.posts.docs
    by_url = posts.to_h { |post| [post.url, post] }

    posts.each do |post|
      document = html("#{post.url}index.html")
      links = document.css("nav.related a").map { |link| link["href"].delete_prefix(@config["baseurl"].to_s) }
      assert_operator links.size, :<=, 3, "Too many related posts for #{post.url}"
      assert_equal links.uniq, links, "Duplicate related post for #{post.url}"
      candidates = posts.reject { |other| other.url == post.url || other.data["hidden"] == true || !related?(post, other) }
      assert_equal [candidates.size, 3].min, links.size, "Wrong related post count for #{post.url}"

      category_seen = false
      links.each do |url|
        other = by_url[url]
        refute_nil other, "Unknown related URL #{url}"
        refute_equal post.url, other.url
        refute_equal true, other.data["hidden"]
        assert related?(post, other), "#{url} is unrelated to #{post.url}"
        shares_tag = !(Array(post.data["tags"]) & Array(other.data["tags"])).empty?
        refute shares_tag && category_seen, "Tag matches should precede category-only matches"
        category_seen ||= !shares_tag
      end
    end
  end

  def test_search_label_and_atom_feed
    search = html("/search/index.html")
    input = search.at_css("#search-bar")
    refute_nil input
    label = search.at_css('label[for="search-bar"]')
    assert !input["aria-label"].to_s.strip.empty? || (label && !label.text.strip.empty?), "Search input has no accessible label"

    feed_link = html("/index.html").at_css('link[rel="alternate"][type="application/atom+xml"]')
    refute_nil feed_link
    assert_equal "#{@config["baseurl"]}/feed.xml", feed_link["href"]
    feed = Nokogiri::XML(File.read(output_file("/feed.xml"))) { |parser| parser.strict.nonet }
    assert_equal "feed", feed.root.name
    assert_equal "http://www.w3.org/2005/Atom", feed.root.namespace.href
  end

  def test_embedded_resources_use_https_and_iframes_have_titles
    Dir.glob(File.join(OUTPUT, "**", "*.html")).each do |path|
      document = Nokogiri::HTML(File.read(path))
      document.css("iframe").each do |frame|
        refute_empty frame["title"].to_s.strip, "Untitled iframe in #{path}"
      end
      document.css("iframe[src], img[src], script[src]").each do |element|
        refute_match %r{\Ahttp:}i, element["src"].strip, "Insecure #{element.name} in #{path}"
      end
    end
  end

  def test_development_files_are_not_published
    %w[Dockerfile docker-compose.yml Makefile README.md test].each do |path|
      refute File.exist?(output_file(path)), "#{path} should not be published"
    end
  end

  private

  def output_file(path)
    File.join(OUTPUT, path.delete_prefix("/"))
  end

  def html(path)
    Nokogiri::HTML(File.read(output_file(path)))
  end

  def sitemap
    @sitemap ||= Nokogiri::XML(File.read(output_file("/sitemap.xml"))) { |parser| parser.strict.nonet }
  end

  def sitemap_namespace
    "http://www.sitemaps.org/schemas/sitemap/0.9"
  end

  def absolute_url(path)
    "#{@config["url"].sub(%r{/$}, "")}#{@config["baseurl"]}#{path}"
  end

  def sitemap_entry(path)
    sitemap.xpath("//s:url", "s" => sitemap_namespace).find do |entry|
      entry.at_xpath("s:loc", "s" => sitemap_namespace)&.text == absolute_url(path)
    end
  end

  def related?(post, other)
    tags = Array(post.data["tags"]) & Array(other.data["tags"])
    categories = (Array(post.data["categories"]) - ["blog"]) & (Array(other.data["categories"]) - ["blog"])
    !tags.empty? || !categories.empty?
  end
end
