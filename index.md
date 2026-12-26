---
layout: default
title: OSS Blog
---

{% assign articles = site.pages | where_exp: "item", "item.date" | sort: "date" | reverse %}
{% assign latest = articles | first %}

<div class="mint-home">
  <header class="mint-header">
    <a href="{{ '/' | relative_url }}" aria-label="OSS Blog home" class="mint-brand">
      <span class="mint-wordmark">OSS Blog<span>.</span></span>
    </a>
    <nav class="mint-nav" aria-label="Main navigation">
      <a href="#articles">Articles</a>
      <a href="#about">About</a>
    </nav>
  </header>

  <section class="mint-intro" aria-labelledby="oss-title">
    <p class="mint-eyebrow">OPEN SOURCE · TECHNOLOGY · COMMUNITY</p>
    <h1 id="oss-title">Experiences, discoveries,<br>and technical notes.</h1>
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
      <li class="mint-upcoming">
        <div>
          <span class="mint-list-category">COMMUNITY · Volunteer · 2026.12.07–09</span>
          <span class="mint-upcoming-title">OSSJ 2026 Volunteer Experience</span>
        </div>
        <span class="mint-status">In progress</span>
      </li>
      <li class="mint-upcoming">
        <div>
          <span class="mint-list-category">COMMUNITY · Volunteer · 2026.09.26</span>
          <span class="mint-upcoming-title">Platform Engineering Kaigi 2026 Volunteer Experience</span>
        </div>
        <span class="mint-status">In progress</span>
      </li>
      <li class="mint-upcoming">
        <div>
          <span class="mint-list-category">OPEN SOURCE · Participant · 2026.08.22</span>
          <span class="mint-upcoming-title">KernelVM Tokyo</span>
        </div>
        <span class="mint-status">In progress</span>
      </li>
      {% for article in articles %}
      <li>
        <div>
          <span class="mint-list-category">{{ article.category | default: "ARTICLE" }}{% if article.role %} · {{ article.role }}{% endif %}</span>
          <a href="{{ article.url | relative_url }}">{{ article.title }}</a>
        </div>
        {% assign shown = article.event_date | default: article.date %}
        <time datetime="{{ shown | date_to_xmlschema }}">{{ shown | date: "%Y.%m.%d" }}</time>
      </li>
      {% endfor %}
    </ul>
  </section>

  <section class="mint-section mint-about" id="about" aria-labelledby="about-title">
    <div class="mint-section-heading">
      <span class="mint-section-number">03</span>
      <h2 id="about-title">About OSS Blog</h2>
    </div>
    <p>
      OSS Blog is a personal collection of experiences, discoveries, and notes from the open-source community.
      技術的な学びやコミュニティでの経験を、自分の言葉で残していく個人ノートです。
    </p>
  </section>

  <footer class="mint-footer">
    <span>OSS Blog · Open Source, Technology &amp; Community</span>
  </footer>
</div>
