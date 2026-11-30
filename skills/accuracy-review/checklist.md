# Accuracy checklist

What to check for each kind of claim, during step 4 of the review.

### Names and structure
- Method, function, class, endpoint, and command names exist exactly as written, with the right namespace or path.
- Import paths and package names are real and current.

### Parameters and types
- Parameter names, types, required versus optional, allowed values, and defaults match the source.
- Types used in examples are real exported types.

### Behavior
- Streaming versus non-streaming, sync versus async, pagination, and retries are described as they behave.
- Error codes and error types match the source.
- Limits (rate limits, size limits, timeouts, expiry) match the source and carry a date when they change often.
- Known limitations the source documents are not contradicted or hidden.

### Code examples
- No undefined variables, no missing imports, correct async handling.
- Error handling is present in examples longer than three lines.
- No credentials or personal data printed or logged.
- Output shown in the piece matches what the example actually returns.

### Figures and outside claims
- Benchmarks, prices, star counts, and funding figures link to a source that contains the number, with a date.
- Competitor claims are checked against the competitor's own current page.
