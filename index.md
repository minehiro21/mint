---
layout: default
title: OSS Blog
---

{% assign articles = site.pages | where_exp: "item", "item.date" | sort: "date" | reverse %}
{% assign latest = articles | first %}

<div class="mint-home">
  <header class="mint-header">
    <a href="{{ '/' | relative_url }}" aria-label="OSS Blog home" class="mint-brand"><span class="mint-wordmark">OSS Blog<span>.</span></span></a>
    <nav class="mint-nav" aria-label="Main navigation"><a href="#articles">Articles</a><a href="#about">About</a></nav>
  </header>


  <section class="mint-profile" aria-label="About the author">
    <a class="mint-profile-avatar-link" href="https://x.com/minehiro_dev" target="_blank" rel="noopener noreferrer" aria-label="Visit minehiro_dev on X">
      <img class="mint-profile-avatar" src="{{ '/assets/images/profile/avatar.jpg' | relative_url }}" alt="minehiro_dev profile image">
    </a>
    <div class="mint-profile-copy">
      <p class="mint-profile-name">Hi, I'm <a href="https://x.com/minehiro_dev" target="_blank" rel="noopener noreferrer">minehiro_dev</a>.</p>
      <p class="mint-profile-description">An engineer exploring Open Source, Linux, Cloud Native, Robotics, and Hardware.</p>
      <a class="mint-profile-social" href="https://x.com/minehiro_dev" target="_blank" rel="noopener noreferrer">Follow me on X <span aria-hidden="true">↗</span></a>
    </div>
  </section>

  <section class="mint-intro" aria-labelledby="oss-title">
    <p class="mint-eyebrow">OPEN SOURCE · TECHNOLOGY · COMMUNITY</p>
    <h1 id="oss-title">Experiences, discoveries,<br>and technical notes.</h1>
    <p class="mint-description">技術、オープンソース、コミュニティでの経験や考えたことを、自分の言葉で記録する。</p>
  </section>

  {% if latest %}
  <section class="mint-section" aria-labelledby="latest-title">
    <div class="mint-section-heading"><span class="mint-section-number">01</span><h2 id="latest-title">Latest Article</h2></div>
    <article class="mint-featured">
      <p class="mint-meta">{{ latest.category | default: "技術記事" }} · {{ latest.date | date: "%Y.%m.%d" }}</p>
      <h3><a href="{{ latest.url | relative_url }}">{{ latest.title }}</a></h3>
      {% if latest.description %}<p class="mint-card-description">{{ latest.description }}</p>{% endif %}
      <a class="mint-read-more" href="{{ latest.url | relative_url }}">Read article <span aria-hidden="true">→</span></a>
    </article>
  </section>
  {% endif %}

  <section class="mint-section" id="articles" aria-labelledby="articles-title">
    <div class="mint-section-heading"><span class="mint-section-number">02</span><h2 id="articles-title">Articles</h2></div>
    <div class="mint-filter" role="group" aria-label="記事カテゴリで絞り込む">
      <button class="mint-filter-button is-active" type="button" data-filter="all" aria-pressed="true">すべて</button>
      <button class="mint-filter-button" type="button" data-filter="experience" aria-pressed="false">体験記</button>
      <button class="mint-filter-button" type="button" data-filter="technology" aria-pressed="false">技術記事</button>
      <button class="mint-filter-button" type="button" data-filter="development" aria-pressed="false">開発記録</button>
      <button class="mint-filter-button" type="button" data-filter="event" aria-pressed="false">イベント</button>
    </div>

    <div class="mint-article-grid" id="article-grid">
      <article class="mint-article-card" data-category="experience">
        <div class="mint-card-topline"><span class="mint-category-badge is-experience">体験記</span><time>2026.12</time></div>
        <h3>OSSJ 2026 Volunteer Experience</h3>
        <p>オープンソースカンファレンスでのボランティア活動記録。</p>
        <div class="mint-card-tags"><span>OSSJ 2026</span><span>Open Source</span><span>Volunteer</span></div>
        <span class="mint-card-status">記事作成中</span>
      </article>
      <article class="mint-article-card" data-category="experience">
        <div class="mint-card-topline"><span class="mint-category-badge is-experience">体験記</span><time>2026.09</time></div>
        <h3>Platform Engineering Kaigi 2026</h3>
        <p>Platform Engineering Kaigiでのボランティア参加記録。</p>
        <div class="mint-card-tags"><span>Platform Engineering</span><span>PEK 2026</span><span>Volunteer</span></div>
        <span class="mint-card-status">記事作成中</span>
      </article>
      <article class="mint-article-card" data-category="experience">
        <div class="mint-card-topline"><span class="mint-category-badge is-experience">体験記</span><time>2026.08</time></div>
        <h3>KernelVM Tokyo 2026</h3>
        <p>カーネル技術コミュニティへの参加記録。</p>
        <div class="mint-card-tags"><span>KernelVM Tokyo</span><span>Linux Kernel</span><span>Community</span></div>
        <span class="mint-card-status">記事作成中</span>
      </article>
      {% for article in articles %}
      {% assign cat = article.card_category | default: "technology" %}
      <article class="mint-article-card" data-category="{{ cat }}">
        <div class="mint-card-topline">
          {% if cat == "experience" %}
            <span class="mint-category-badge is-experience">体験記</span>
          {% elsif cat == "development" %}
            <span class="mint-category-badge is-development">開発記録</span>
          {% elsif cat == "event" %}
            <span class="mint-category-badge is-event">イベント</span>
          {% else %}
            <span class="mint-category-badge is-technology">技術記事</span>
          {% endif %}
          <time datetime="{{ article.date | date_to_xmlschema }}">{{ article.date | date: "%Y.%m.%d" }}</time>
        </div>
        <h3><a href="{{ article.url | relative_url }}">{{ article.title }}</a></h3>
        {% if article.description %}<p>{{ article.description }}</p>{% endif %}
        {% if article.tags %}<div class="mint-card-tags">{% for tag in article.tags limit: 4 %}<span>{{ tag }}</span>{% endfor %}</div>{% endif %}
        <a class="mint-card-link" href="{{ article.url | relative_url }}" aria-label="{{ article.title }}を読む">記事を読む <span aria-hidden="true">→</span></a>
      </article>
      {% endfor %}
    </div>
    <p class="mint-filter-empty" hidden>該当する記事はありません。</p>
  </section>

  <section class="mint-section mint-about" id="about" aria-labelledby="about-title">
    <div class="mint-section-heading"><span class="mint-section-number">03</span><h2 id="about-title">About OSS Blog</h2></div>
    <p>OSS Blog is a personal collection of experiences, discoveries, and notes from the open-source community. 技術的な学びやコミュニティでの経験を、自分の言葉で残していく個人ノートです。</p>
  </section>
  <footer class="mint-footer"><span>OSS Blog · Open Source, Technology &amp; Community</span></footer>
</div>

<script>
document.addEventListener("DOMContentLoaded", function () {
  const buttons = document.querySelectorAll(".mint-filter-button");
  const cards = document.querySelectorAll(".mint-article-card");
  const empty = document.querySelector(".mint-filter-empty");
  buttons.forEach(function (button) {
    button.addEventListener("click", function () {
      const filter = button.dataset.filter;
      let visible = 0;
      buttons.forEach(function (item) {
        const active = item === button;
        item.classList.toggle("is-active", active);
        item.setAttribute("aria-pressed", active ? "true" : "false");
      });
      cards.forEach(function (card) {
        const categories = (card.dataset.category || "").split(/\s+/);
        const show = filter === "all" || categories.includes(filter);
        card.hidden = !show;
        if (show) visible += 1;
      });
      empty.hidden = visible !== 0;
    });
  });
});
</script>
