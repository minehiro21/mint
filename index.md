---
layout: default
title: Home
---

{% assign articles = site.pages | where_exp: "item", "item.date" | sort: "date" | reverse %}
{% assign latest = articles | first %}

<div class="mint-home">
  <header class="mint-header">
    <a href="{{ '/' | relative_url }}" aria-label="MINT home" style="text-decoration: none;">
      <span class="mint-wordmark">MINT<span>.</span></span>
    </a>
    <nav class="mint-nav" aria-label="Main navigation">
      <a href="#articles">Articles</a>
      <a href="#about">About</a>
    </nav>
  </header>

  <section class="mint-intro" aria-labelledby="mint-title">
    <p class="mint-eyebrow">Notes on technology & community</p>
    <h1 id="mint-title">MINT</h1>
    <p class="mint-expansion">My Ideas, Notes &amp; Technology</p>
    <p class="mint-description">
      技術、オープンソース、コミュニティについて、経験したことや考えたことを記録する個人ノート。
    </p>
  </section>

  {% if latest %}
  <section class="mint-section" aria-labelledby="latest-title">
    <h2 id="latest-title">Latest Article</h2>
    <article class="mint-featured">
      <p class="mint-meta">{{ latest.category | default: "Article" }} · {{ latest.date | date: "%Y.%m.%d" }}</p>
      <h3><a href="{{ latest.url | relative_url }}">{{ latest.title }}</a></h3>
      {% if latest.description %}
      <p>{{ latest.description }}</p>
      {% endif %}
    </article>
  </section>
  {% endif %}

  <section class="mint-section" id="articles" aria-labelledby="articles-title">
    <h2 id="articles-title">All Articles</h2>
    <ul class="mint-article-list">
      {% for article in articles %}
      <li>
        <a href="{{ article.url | relative_url }}">{{ article.title }}</a>
        <time datetime="{{ article.date | date_to_xmlschema }}">{{ article.date | date: "%Y.%m.%d" }}</time>
      </li>
      {% else %}
      <li>記事はまだありません。</li>
      {% endfor %}
    </ul>
  </section>

  <section class="mint-section" id="about" aria-labelledby="about-title">
    <h2 id="about-title">About MINT</h2>
    <p>
      MINT is a personal collection of ideas, notes, and experiences around technology and community.
    </p>
  </section>

  <footer class="mint-footer">
    MINT · My Ideas, Notes &amp; Technology
  </footer>
</div>
