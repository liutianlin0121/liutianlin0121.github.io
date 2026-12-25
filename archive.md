---
layout: page
title: Blog
show_title: false
permalink: /blog
---

<div class="archive-header">
  <h1 class="archive-section-title">Posts</h1>
  <span class="archive-count">{{ site.posts.size }} posts</span>
</div>

<ul class="blog-list">
  {% for post in site.posts %}
    <li class="blog-card">
      <h2 class="blog-title-heading">
        <a href="{{ post.url | relative_url }}" class="blog-title-link">{{ post.title }}</a>
      </h2>
      <div class="blog-date">{{ post.date | date: "%d %B %Y" | upcase }}</div>
      <p class="blog-summary">{{ post.description | default: post.excerpt | strip_html | truncatewords: 40 }}</p>
    </li>
  {% endfor %}
</ul>
