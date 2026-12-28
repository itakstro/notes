---
layout: default
title: Notes
---

# Alguns textos

{% assign tex_pages = site.data.tex_pages | sort: "title" %}
{% for page in tex_pages %}
- [{{ page.title | escape }}]({{ page.url | relative_url }})
{% endfor %}
