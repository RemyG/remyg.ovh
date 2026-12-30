---
layout: rg-page
title: Posts
permalink: "/blog/"
redirect_from:
  - /archive/
sitemap:
  lastmod: 2018-09-19
  changefreq: monthly
---

{% assign years = site.posts | group_by_exp: "post", "post.date | date: '%Y'" %}
{% for year in years %}
  <h2>{{ year.name }}</h2>
  <ul class="year-posts">
    {% for post in year.items %}
    <li>
      <a href="{{ post.url | relative_url }}">{{ post.title }}</a>
      <time datetime="{{ post.date | date_to_xmlschema }}">{{ post.date | date: "%b %d" }}</time>
    </li>
    {% endfor %}
  </ul>
{% endfor %}