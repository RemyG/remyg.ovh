---
layout: rg-default
class: default home
title: Home
sitemap:
  lastmod: 2019-05-13
  changefreq: monthly
pagination:
    enabled: true
---

<div class="home">
  <header class="home-intro">
    <h1>Hi, I’m Rémy.</h1>
    <p>I’m a software engineer near Clermont-Ferrand. I write down what I learn while tinkering with self-hosting, Linux and containers. Away from the keyboard, I’m usually on my bike.</p>
    <p><a href="{{ '/about/' | relative_url }}">More about me</a></p>
  </header>
 
  <section aria-labelledby="latest">
    <h2 id="latest">Latest posts</h2>
    <ul class="home-posts">
      {% for post in site.posts limit: 5 %}
      <li>
        <time datetime="{{ post.date | date_to_xmlschema }}">{{ post.date | date: "%d %b %Y" }}</time>
        <div>
          <a href="{{ post.url | relative_url }}">{{ post.title }}</a>
          <p>{{ post.description | default: post.excerpt | strip_html | truncatewords: 20 }}</p>
        </div>
      </li>
      {% endfor %}
    </ul>
    <p><a href="{{ '/blog/' | relative_url }}">All posts</a></p>
  </section>
 
  <section aria-labelledby="elsewhere">
    <h2 id="elsewhere">Elsewhere</h2>
    <p>My technical notes live in <a href="https://wiki.remyg.fr/" target="_blank">the wiki</a>. You can also follow the <a href="{{ '/feed.xml' | relative_url }}">RSS feed</a> or <a href="mailto:contact@remyg.fr">send me an email</a>.</p>
  </section>
</div>