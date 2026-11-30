# weekly-report expectations

Do: report the last full Monday to Sunday against the week before, with a 4-week trend.
Do: read the weekly numbers file named in the job facts, and any connectors listed in `TOOLS_weekly_report`, reads only.
Do: show numerator, denominator, and window on every rate; percent change only when last week is 10 or more.
Do: raise the fill-in decision first when the weekly numbers file is empty for this week and no connector returned numbers.
Do: raise one decision per 15%+ drop on a base of 10 or more.
Expect: one saved report per week, titled `Weekly Marketing Report: <Mon date>`, with Headline, Scorecard, Shipped last week, Signals, This week, and Sources and gaps.
Expect: never silent; the report ships even when every source fails, and says which failed.
Never: show a missing number as zero.
Never: put recommendations in the report body; they go in Decisions.
Never: edit the weekly numbers file.
Never: name customers or users.
Never: use em dashes or the store's words to avoid.
Never: post, publish, send, or merge anything.
