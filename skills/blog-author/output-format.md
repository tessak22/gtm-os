# Output format

Part of the `blog-author` skill. Open when saving the draft.

## Where the draft goes

**Files mode:** `outputs/drafts/YYYY-MM-DD-<slug>.md`. **Hosted Quiver mode:** `save_content` on the product's workspace (status draft), with the front matter fields mapped to the content fields. Front matter:

```yaml
---
title: "Draft title"
slug: draft-slug
product: my-product
voice: example-author
audience: <short slug for the segment targeted>
publish_date: null
insight_prompt: most-get-wrong
content_format: myth-buster
headline_formula: contrarian-claim
messaging_framework: paradox
story_shape: contrast
quality_scores:
  ai_red_flags: 8
  voice_consistency: 9
  structure_integrity: 9
  hook_effectiveness: 8
  story_integration: 8
  formatting_rules: 10
  completeness: 9
  authenticity: 9
  technical_accuracy: 10
personal_element: null
created: 2026-11-29T15:30:00Z
---
```

`publish_date` stays null until the person schedules the piece; `content-publish` reads it.
