Quiz 8 – Chi-Square Tests and Correlation
=========================

**Before you start**

This practice quiz covers Chi-square tests and correlation. See [Chapter 29: Frequency and count data](https://bradduthie.github.io/stats/Chapter_29.html), [Chapter 30: Correlation](https://bradduthie.github.io/stats/Chapter_30.html), and [Chapter 31: Analysis of counts and correlations](https://bradduthie.github.io/stats/Chapter_31.html) in the stats book.

For Questions 1–4, download the **[dive_data.csv](https://bradduthie.github.io/stats_teaching/Quiz8/dive_data.csv)** dataset. It contains day and night diving observations for grey seals, California sea lions, and Southern sea lions.

For Questions 8–10, download the **[Angola_soils.csv](https://bradduthie.github.io/stats/data/Angola_soils.csv)** dataset introduced in [Chapter 28: ANOVA and associated tests](https://bradduthie.github.io/stats/Chapter_28.html). Questions 6–7 use the colleague observations shown below. There is no time limit, and you can revise and resubmit your answers.

**Diving data for Questions 1–4:** You recorded the diving behaviour of grey seals, California sea lions, and Southern sea lions during the day and night.

Question 1
---------------------------

If pinnipeds are equally likely to dive during the day and night, what should be the expected count of day dives for this dataset? Write your answer as an **integer**.

Answer 1
--------------------------

{61, margin=0}

[Correct answer: 61 -- Explanation: There are 122 observations in this dataset, and dive time can be either day or night, giving two possible outcomes. If day and night dives are equally likely, the expected proportion for each outcome is 1/2 = 0.5. Consequently, the expected count of day dives is the total sample size multiplied by this proportion: 122 × 0.5 = 122/2 = 61. The expected count of night dives is also 61, but the question asks specifically for the expected count of day dives.]

Question 2
---------------------------

Test the null hypothesis that there is no difference between expected and observed dive-time counts, assuming equal expected counts of day and night dives. From the Chi-square goodness-of-fit test in jamovi, what should you conclude?

Answer 2
--------------------------

- [ ] Reject the null hypothesis because the Chi-square test statistic is greater than 0.05
- [ ] Do not reject the null hypothesis because the Chi-square test statistic is greater than 0.05
- [ ] Reject the null hypothesis because the p-value is greater than 0.05
- [X] Do not reject the null hypothesis because the p-value is greater than 0.05
- [ ] Reject the null hypothesis because the Chi-square test statistic is greater than the p-value
- [ ] Do not reject the null hypothesis because the Chi-square test statistic is greater than the p-value

[Correct answer: Do not reject the null hypothesis because the p-value is greater than 0.05 -- Explanation: To answer this question, navigate to the Analyses tab in jamovi and select 'Frequencies', then 'N Outcomes: Chi-Square Goodness of Fit' from the pull-down menu. In the panel that opens, put `Dive_time` into the variable box. The Chi-Square Goodness of Fit table will appear in the right panel. The Chi-square statistic is 0.52459, and the p-value is 0.46889. Because p > 0.05, do not reject the null hypothesis that the expected and observed dive-time counts are the same, with equal expected counts of day and night dives. As always, reject the null hypothesis if p < 0.05; the decision is based on the p-value, not on comparing the Chi-square statistic itself with 0.05 or with the p-value.]

Question 3
---------------------------

Use a Chi-square goodness-of-fit test to see whether observations are equally frequent for all three pinniped species. What is the p-value? Report your answer to **4 decimal places**.

Answer 3
--------------------------

{0.0119, margin=0}

[Correct answer: 0.0119 -- Explanation: To answer this question, navigate to the Analyses tab in jamovi and select 'Frequencies', then 'N Outcomes: Chi-Square Goodness of Fit' from the pull-down menu. In the panel that opens, put `Species` into the variable box. The Chi-Square Goodness of Fit table will appear in the right panel along with the p-value. The expected count is 40.666 for each of the three species. The Chi-square statistic is 8.86885, and the unrounded p-value is 0.01186, which is 0.0119 to four decimal places. Because p < 0.05, reject the null hypothesis that the expected dive frequencies are the same as the observed dive frequencies; the observations are not equally frequent across all three species.]

Question 4
---------------------------

Now test the null hypothesis that there is no association between species and dive time. What is the Chi-square test statistic? Report your answer to **2 or more decimal places**.

Answer 4
--------------------------

{2.3348, margin=0.02}

[Correct answer: 2.3348, with an absolute margin of 0.02 -- Explanation: To answer this question, navigate to the Analyses tab in jamovi and select 'Frequencies', then 'Independent Samples: Chi-Square Test of Association' from the pull-down menu. In the panel that opens, put `Species` into the Rows box and `Dive_time` into the Columns box; the order does not matter, so reversing these is fine. The contingency tables and test output will appear in the right panel. The Chi-square statistic is 2.33476, and the p-value is 0.31118. Because p > 0.05, do not reject the null hypothesis that there is no association between species and dive time. The accepted absolute margin is 0.02 around 2.3348.]

Question 5
---------------------------

Again, test the null hypothesis that there is no association between species and dive time. What is the most appropriate conclusion?

Answer 5
--------------------------

- [ ] Reject the null hypothesis because the Chi-square value is less than 0.05
- [ ] Do not reject the null hypothesis because the Chi-square value is greater than 0.05
- [ ] Reject the null hypothesis because the p-value is less than 0.05
- [ ] Do not reject the null hypothesis because the p-value is less than 0.05
- [ ] Reject the null hypothesis because the p-value is greater than 0.05
- [X] Do not reject the null hypothesis because the p-value is greater than 0.05

[Correct answer: Do not reject the null hypothesis because the p-value is greater than 0.05 -- Explanation: To answer this question, navigate to the Analyses tab in jamovi and select 'Frequencies', then 'Independent Samples: Chi-Square Test of Association' from the pull-down menu. In the panel that opens, put `Species` into the Rows box and `Dive_time` into the Columns box; the order does not matter, so reversing these is fine. The contingency tables and test output will appear in the right panel. The Chi-square statistic is 2.33476, and the p-value is 0.31118. Because p > 0.05, do not reject the null hypothesis that there is no association between species and dive time. The Chi-square statistic itself is not compared with 0.05; the conclusion follows from the p-value.]

---

**Colleague observations for Questions 6–7**

A colleague observed pinnipeds at a different location and reported these counts:

| Species | Count |
|:---|---:|
| California sea lion | 15 |
| Grey seal | 6 |
| Southern sea lion | 8 |

Question 6
---------------------------

Run a Chi-square goodness-of-fit test for equal species frequencies using the colleague observations. What is the test statistic? Report your answer to **2 or more decimal places**.

Answer 6
--------------------------

{4.6207, margin=0.02}

[Correct answer: 4.6207, with an absolute margin of 0.02 -- Explanation: First create a new dataset in jamovi with two columns, `Species` and `Counts`, and enter California sea lion with a count of 15, Grey seal with a count of 6, and Southern sea lion with a count of 8. With these data input, navigate to the Analyses tab and select 'Frequencies', then 'N Outcomes: Chi-Square Goodness of Fit' from the pull-down menu. In the panel that opens, put `Species` into the variable box, then put `Counts` into the 'Counts (optional)' box. The Chi-Square Goodness of Fit table will appear in the right panel along with the p-value. The total count is 15 + 6 + 8 = 29, so the expected count under equal frequencies is 29/3 = 9.667 for each species. The Chi-square statistic is 4.62069, and the p-value is 0.09923. Because p > 0.05, do not reject the null hypothesis that the expected dive frequencies are the same as the observed dive frequencies. In plain language, there is no evidence that dive frequencies differ among the three species. The accepted absolute margin is 0.02 around 4.6207.]

Question 7
---------------------------

Based on the colleague-observation goodness-of-fit test in Question 6, what should you tell your colleague?

Answer 7
--------------------------

- [X] There is no evidence that there is a difference in dive frequency among the three species
- [ ] There is strong evidence that there is a difference in dive frequency among the three species
- [ ] California sea lions clearly dive more frequently than the other two species
- [ ] A Chi-square goodness-of-fit test is not possible with these data

[Correct answer: There is no evidence that there is a difference in dive frequency among the three species -- Explanation: First create a new dataset in jamovi with two columns, `Species` and `Counts`, and enter California sea lion with a count of 15, Grey seal with a count of 6, and Southern sea lion with a count of 8. With these data input, navigate to the Analyses tab and select 'Frequencies', then 'N Outcomes: Chi-Square Goodness of Fit' from the pull-down menu. In the panel that opens, put `Species` into the variable box, then put `Counts` into the 'Counts (optional)' box. The Chi-Square Goodness of Fit table will appear in the right panel along with the p-value. The total count is 29, so the expected count under equal frequencies is 29/3 = 9.667 for each species. The Chi-square statistic is 4.62069, and the p-value is 0.09923. Because p > 0.05, do not reject the null hypothesis that the expected dive frequencies are the same as the observed dive frequencies. In plain language, there is no evidence that dive frequencies differ among the three species. This does not prove that their frequencies are identical, so we should not claim either strong evidence of a difference or that California sea lions clearly dive more frequently.]

---

**Angola soils for Questions 8–10:** Use the `Angola_soils.csv` dataset and the nutrient variables Nitrogen, Potassium, and Phosphorus.

Question 8
---------------------------

Suppose that you want to test whether different pairs of nutrient concentrations are significantly correlated. For which pair would a Pearson product-moment correlation test be appropriate?

Answer 8
--------------------------

- [ ] Nitrogen and Potassium
- [X] Nitrogen and Phosphorus
- [ ] Potassium and Phosphorus
- [ ] Any combination of nutrient variables would be appropriate
- [ ] No combination of nutrient variables would be appropriate

[Correct answer: Nitrogen and Phosphorus -- Explanation: To answer this question, we need to run a Shapiro–Wilk test of normality on each of the three nutrient variables. In jamovi, go to Exploration, then choose 'Descriptives' from the pull-down menu. Place all three nutrient variables, `Nitrogen`, `Potassium`, and `Phosphorus`, into the Variables box, then select the 'Shapiro–Wilk' test from the Statistics pull-down menu below. A table of Descriptives will appear and reveal that for Nitrogen and Phosphorus, p > 0.05, so we do not reject normality for either variable and a Pearson product-moment correlation is appropriate for these two variables. In contrast, the p-value for Potassium is much less than 0.05, meaning that we reject the null hypothesis that it is normally distributed. Consequently, a Spearman rank correlation coefficient would be more appropriate for pairs containing Potassium.]

Question 9
---------------------------

Run the most appropriate test of the null hypothesis that Nitrogen and Potassium concentrations are not correlated. What is the p-value? Report your answer to **2 or more decimal places**.

Answer 9
--------------------------

{0.9402, margin=0.02}

[Correct answer: 0.9402, with an absolute margin of 0.02 -- Explanation: Because the Shapiro–Wilk test in Question 8 shows that Potassium is not normally distributed, a Spearman rank correlation coefficient test is needed. To run this test, navigate to the Analyses tab in jamovi and choose 'Regression' from the toolbar, then select 'Correlation Matrix' from the pull-down menu. Place `Nitrogen` and `Potassium` into the box on the right. Make sure that only 'Spearman' is selected. From the output table, the p-value is 0.94024. Because p > 0.05, do not reject the null hypothesis that Nitrogen and Potassium concentrations are not correlated; there is no evidence of a correlation between them. The accepted absolute margin is 0.02 around 0.9402.]

Question 10
---------------------------

Run the most appropriate test of the null hypothesis that Nitrogen and Phosphorus concentrations are not correlated. What should you conclude, and why?

Answer 10
--------------------------

- [X] There is no evidence that Nitrogen and Phosphorus concentrations are correlated
- [ ] There is evidence that Nitrogen and Phosphorus concentrations are correlated
- [ ] There is evidence that Nitrogen and Phosphorus are not normally distributed
- [ ] There is evidence that Nitrogen and Phosphorus are negatively correlated
- [ ] None of the above choices are correct

[Correct answer: There is no evidence that Nitrogen and Phosphorus concentrations are correlated -- Explanation: Because the Shapiro–Wilk tests in Question 8 do not reject normality for Nitrogen or Phosphorus, a Pearson product-moment correlation is most appropriate to use. To run this test, navigate to the Analyses tab in jamovi and choose 'Regression' from the toolbar, then select 'Correlation Matrix' from the pull-down menu. Place `Nitrogen` and `Phosphorus` into the box on the right. Make sure that only 'Pearson' is selected. From the output table, the correlation coefficient is r = 0.01253, and the p-value is 0.93188. Because p > 0.05, do not reject the null hypothesis that Nitrogen and Phosphorus concentrations are not correlated. There is no evidence that Nitrogen and Phosphorus concentrations are correlated, either positively or negatively; the normality tests also provide no evidence that either variable is non-normal.]
