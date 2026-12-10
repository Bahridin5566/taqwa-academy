# Course template v1

Neutral scaffold for Taqwa Academy courses. Copy to `assets/content/{locale}/{resourceId}/` and fill in approved content only.

## Files

| File | Purpose |
|------|---------|
| `manifest.json` | Course metadata, module structure, publication status |
| `lessons.json` | Ordered lesson index (empty until lessons are ready) |
| `lessons/lesson_id.json` | Single lesson body with block array |
| `quiz/quiz_id.json` | Optional quiz index for a lesson or module |

## Rules

- Do not ship placeholder religious text, ayat, hadith, or fiqh explanations.
- Set `publicationStatus` to `preparing` until editorial and religious review complete.
- Keep `allowLocaleFallback: false` for multilingual courses.
- Add lesson entries to `lessons.json` only when corresponding JSON files exist in all required locales.

## Publication metadata

```json
{
  "authoringStatus": "draft",
  "contentReviewStatus": "notStarted",
  "religiousReviewStatus": "notStarted",
  "translationStatus": "notStarted",
  "publicationStatus": "preparing"
}
```
