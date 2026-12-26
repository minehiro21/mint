---
layout: default
title: Home
---

{% assign articles = site.pages | where_exp: "item", "item.date" | sort: "date" | reverse %}
{% assign latest = articles | first %}

<div class="mint-home">
  <header class="mint-header">
    <a href="{{ '/' | relative_url }}" aria-label="MINT home" class="mint-brand">
      <span class="mint-wordmark">MINT<span>.</span></span>
    </a>
    <nav class="mint-nav" aria-label="Main navigation">
      <a href="#articles">Articles</a>
      <a href="#about">About</a>
    </nav>
  </header>

  <section class="mint-intro" aria-labelledby="mint-title">
    <p class="mint-eyebrow">NOTES ON TECHNOLOGY &amp; COMMUNITY</p>
    <h1 id="mint-title">Ideas, experiences,<br>and technical notes.</h1>
    <p class="mint-expansion"><strong>MINT</strong> — My Ideas, Notes &amp; Technology</p>
    <p class="mint-description">
      技術、オープンソース、コミュニティでの経験や考えたことを、自分の言葉で記録する。
    </p>
  </section>

  {% if latest %}
  <section class="mint-section" aria-labelledby="latest-title">
    <div class="mint-section-heading">
      <span class="mint-section-number">01</span>
      <h2 id="latest-title">Latest Article</h2>
    </div>
    <article class="mint-featured">
      <p class="mint-meta">{{ latest.category | default: "Article" }} · {{ latest.date | date: "%Y.%m.%d" }}</p>
      <h3><a href="{{ latest.url | relative_url }}">{{ latest.title }}</a></h3>
      {% if latest.description %}
      <p class="mint-card-description">{{ latest.description }}</p>
      {% endif %}
      <a class="mint-read-more" href="{{ latest.url | relative_url }}">Read article <span aria-hidden="true">→</span></a>
    </article>
  </section>
  {% endif %}

  <section class="mint-section" id="articles" aria-labelledby="articles-title">
    <div class="mint-section-heading">
      <span class="mint-section-number">02</span>
      <h2 id="articles-title">Articles</h2>
    </div>
    <ul class="mint-article-list">
      {% for article in articles %}
      <li>
        <div>
          <span class="mint-list-category">{{ article.category | default: "ARTICLE" }}</span>
          <a href="{{ article.url | relative_url }}">{{ article.title }}</a>
        </div>
        <time datetime="{{ article.date | date_to_xmlschema }}">{{ article.date | date: "%Y.%m.%d" }}</time>
      </li>
      {% endfor %}
      <li class="mint-upcoming">
        <div>
          <span class="mint-list-category">COMMUNITY</span>
          <span class="mint-upcoming-title">OSSJ 2026</span>
        </div>
        <span class="mint-status">In progress</span>
      </li>
      <li class="mint-upcoming">
        <div>
          <span class="mint-list-category">COMMUNITY</span>
          <span class="mint-upcoming-title">Platform Engineering Kaigi 2026</span>
        </div>
        <span class="mint-status">In progress</span>
      </li>
      <li class="mint-upcoming">
        <div>
          <span class="mint-list-category">OPEN SOURCE</span>
          <span class="mint-upcoming-title">KernelVM Tokyo</span>
        </div>
        <span class="mint-status">In progress</span>
      </li>
    </ul>
  </section>

  <section class="mint-section mint-about" id="about" aria-labelledby="about-title">
    <div class="mint-section-heading">
      <span class="mint-section-number">03</span>
      <h2 id="about-title">About MINT</h2>
    </div>
    <p>
      MINT is a personal collection of ideas, notes, and experiences around technology and community.
      技術的な学びやコミュニティでの経験を、自分の言葉で残していく個人ノートです。
    </p>
  </section>

  <footer class="mint-footer">
    <span>MINT · My Ideas, Notes &amp; Technology</span>
  </footer>
</div>
