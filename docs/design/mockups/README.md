# Preview ownership

The [clickable preview](https://gerritst.github.io/StockMan/) is maintained on [gh-pages](https://github.com/GerritSt/StockMan/tree/gh-pages). It contains synthetic data. Keep that branch separate from the Flutter product and the development hub. Ignus is reviewing the flow. Record the revision shown and return findings through the [review sheet](../feedback/field-review.md). Do not silently update the version under review.

## Alpha study

Open [alpha-session.html](alpha-session.html) locally to try the [two-animal design](../brief.md) without signing in. Start new session walks through the camp, jobs and cattle. On a fresh Home screen choose **Try two open sessions** to compare Ridge and Valley. Resume Valley, pause and check the order. Simulate restart reloads the study. Use Reset study to start over. It has its own browser data and no link to a registered farm. It does not publish to the preview or create an Excel file.

### Try a custom inspection

1. Choose **Start new session**. Tap **Weigh** and **Vaccinate**, then type product Sample and batch 007 and choose a future expiry date.
2. Choose **Create custom activity**. Name it **Inspect hooves**. Add a required choice for Condition (OK, Recheck), an optional choice for Which hoof? and an optional note for Observation.
3. Select 0017 and 17. On 0017 save 348.5 kg, fill in the inspection below it and save the form once. Return Home. Expect 2/6 jobs and no finished animal.
4. Resume to check vaccination is still outstanding. Pause, start a new session and choose **Reuse activities**. Check the same activities appear with no cattle selected, no results and empty bottle details.

### Try what can go wrong

The bar below the phone has **Phone Back** and **Fail next save**. Save 9999 kg for 0017 and correct it to 348.5. Open **Edit** in the session, remove an activity that has a result and add another. Finish the session from Review, then try Print, Excel and Word. Or discard it. Start another session with last month as the expiry date to see the expired bottle warning.

For the original Alpha rehearsal select just Weigh and Vaccinate. See the [expected four rows](../brief.md#known-answers-for-one-rehearsal).

## Common farm jobs

Open [common-activities.html](common-activities.html) to try 17 jobs with invented cattle. Reloading starts over. The [draft design](../common-activities.md) explains the choices.
