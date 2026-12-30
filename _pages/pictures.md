---
layout: rg-page
title: Pictures
sidebar_link: false
permalink: "/pictures/"
---

<div class="gallery">
{% for picture in site.data.pictures %}

<a href="{{ picture.url }}" target="_blank">
<div class="picture">
<img src="{{ picture.src }}" alt="{{ picture.title }}" loading="lazy" decoding="async">
<div class="title">{{ picture.title }}</div>
</div>
</a>
{% endfor %}
</div>
