---
title: "{{ replace .Name "-" " " | title }}"
date: {{ .Date }}
lastmod: {{ .Date }}
slug: "{{ .Name }}"
draft: true
description: ""
summary: ""
tags: []
categories: []
# series: []
# series_order: 1
showHero: true
heroStyle: "thumbAndBackground" # valid options: basic, big, background, thumbAndBackground
layoutBackgroundBlur: true
# showTableOfContents: true
# showDate: true
# showDateUpdated: true
# showAuthor: true
# showReadingTime: true
# showWordCount: true
# showComments: false
# Featured image: place featured.jpg or featured.png inside this post bundle folder
---

<!--
Quick Blowfish media shortcode snippets (uncomment and adapt as needed):

Lead opener:
{{ "{{< lead >}}" }}
Opening takeaway paragraph.
{{ "{{< /lead >}}" }}

Callout alert:
{{ "{{< alert \"circle-info\" >}}" }}
Context or living-document note.
{{ "{{< /alert >}}" }}

Single photo with caption (bundled in this folder):
{{ "{{< figure src=\"photo.jpg\" alt=\"Descriptive alt text\" caption=\"Photo caption\" >}}" }}

Photo gallery grid:
{{ "{{< gallery >}}" }}
  <img src="photo-1.jpg" class="grid-w50" alt="First photo" />
  <img src="photo-2.jpg" class="grid-w50" alt="Second photo" />
{{ "{{< /gallery >}}" }}

Image carousel (glob from bundle):
{{ "{{< carousel images=\"slides/*\" aspectRatio=\"16-9\" >}}" }}

YouTube video embed (fast facade; optional start timestamp in seconds):
{{ "{{< youtubeLite id=\"VIDEO_ID\" label=\"Video title\" params=\"start=0\" >}}" }}

Mermaid diagram:
{{ "{{< mermaid >}}" }}
flowchart TD
    A["Input"] --> B["Outcome"]
{{ "{{< /mermaid >}}" }}

Chart.js data chart:
{{ "{{< chart >}}" }}
type: 'bar',
data: {
  labels: ['A', 'B'],
  datasets: [{
    label: 'Metric',
    data: [10, 20]
  }]
}
{{ "{{< /chart >}}" }}
-->
