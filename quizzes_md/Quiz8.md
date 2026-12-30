Quiz 8 – Chi-Square Tests and Correlation (Week 9 Material)
=========================

This quiz focuses on the Week 9 lab material. Download [dive_data.csv](https://bradduthie.github.io/stats_teaching/Quiz8/dive_data.csv) for Questions 1–4 and [Angola_soils.csv](https://bradduthie.github.io/stats_teaching/Quiz8/Angola_soils.csv) for Questions 8–10. Questions 6–7 use the colleague observations shown below.

**Diving data for Questions 1–4:** You recorded the diving behaviour of grey seals, California sea lions, and Southern sea lions during the day and night.

Question 1
---------------------------

If pinnipeds are equally likely to dive during the day and night, what should be the expected count of day dives for this dataset? Write your answer as an **integer**.

Answer 1
--------------------------

{61, margin=0}

[Correct answer: 61 -- Explanation: There are 122 observations and two possible dive times. If day and night dives are equally likely, the expected count for each is 122/2 = 61.]

Question 2
---------------------------

Test the null hypothesis that there is no difference between expected and observed dive-time counts, assuming equal expected counts of day and night dives. From the Chi-square goodness-of-fit test in Jamovi, what should you conclude?

Answer 2
--------------------------

- [ ] Reject the null hypothesis because the Chi-square test statistic is greater than 0.05
- [ ] Do not reject the null hypothesis because the Chi-square test statistic is greater than 0.05
- [ ] Reject the null hypothesis because the p-value is greater than 0.05
- [X] Do not reject the null hypothesis because the p-value is greater than 0.05
- [ ] Reject the null hypothesis because the Chi-square test statistic is greater than the p-value
- [ ] Do not reject the null hypothesis because the Chi-square test statistic is greater than the p-value

[Correct answer: Do not reject the null hypothesis because the p-value is greater than 0.05 -- Explanation: In Frequencies → N Outcomes: Chi-Square Goodness of Fit, put `Dive_time` in the variable box. The statistic is 0.52459 and p = 0.46889. Since p > 0.05, do not reject the null hypothesis of equal day and night frequencies. The decision is based on the p-value, not on comparing the test statistic itself with 0.05.]

Question 3
---------------------------

Use a Chi-square goodness-of-fit test to see whether observations are equally frequent for all three pinniped species. What is the p-value? Report your answer to **4 decimal places**.

Answer 3
--------------------------

{0.0119, margin=0}

[Correct answer: 0.0119 -- Explanation: Run the goodness-of-fit test with `Species` as the variable. The Chi-square statistic is 8.86885 and the unrounded p-value is 0.01186, which is 0.0119 to four decimal places. Since p < 0.05, reject equal frequencies across the three species; the expected count for each is 40.666.]

Question 4
---------------------------

Now test the null hypothesis that there is no association between species and dive time. What is the Chi-square test statistic? Report your answer to **2 or more decimal places**.

Answer 4
--------------------------

{2.3348, margin=0.02}

[Correct answer: 2.3348, with an absolute margin of 0.02 -- Explanation: Use Frequencies → Independent Samples: Chi-Square Test of Association, with `Species` in Rows and `Dive_time` in Columns (or vice versa). The Chi-square statistic is 2.33476 and p = 0.31118.]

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

[Correct answer: Do not reject the null hypothesis because the p-value is greater than 0.05 -- Explanation: The association test gives Chi-square = 2.33476 and p = 0.31118. Because p > 0.05, do not reject the null hypothesis of no association between species and dive time.]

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

[Correct answer: 4.6207, with an absolute margin of 0.02 -- Explanation: Create two columns, `Species` and `Counts`, and enter the three species and their counts. In the goodness-of-fit test, put `Species` in the variable box and `Counts` in 'Counts (optional)'. The expected count is 29/3 for each species, giving Chi-square = 4.62069 and p = 0.09923.]

Question 7
---------------------------

Based on the colleague-observation goodness-of-fit test in Question 6, what should you tell your colleague?

Answer 7
--------------------------

- [X] There is no evidence that there is a difference in dive frequency among the three species
- [ ] There is strong evidence that there is a difference in dive frequency among the three species
- [ ] California sea lions clearly dive more frequently than the other two species
- [ ] A Chi-square goodness-of-fit test is not possible with these data

[Correct answer: There is no evidence that there is a difference in dive frequency among the three species -- Explanation: The test gives Chi-square = 4.62069 and p = 0.09923. Since p > 0.05, do not reject equal expected and observed frequencies. There is no statistically significant evidence of different frequencies among the three species; this does not prove that their frequencies are identical.]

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

[Correct answer: Nitrogen and Phosphorus -- Explanation: Shapiro–Wilk tests do not reject normality for Nitrogen or Phosphorus (both p > 0.05), so a Pearson correlation is appropriate for that pair. Potassium is clearly non-normal (p < 0.05), so pairs containing Potassium should use Spearman's rank correlation instead.]

Question 9
---------------------------

Run the most appropriate test of the null hypothesis that Nitrogen and Potassium concentrations are not correlated. What is the p-value? Report your answer to **2 or more decimal places**.

Answer 9
--------------------------

{0.9402, margin=0.02}

[Correct answer: 0.9402, with an absolute margin of 0.02 -- Explanation: Because Potassium is non-normal, use Spearman's rank correlation. In Regression → Correlation Matrix, select Nitrogen and Potassium and choose only Spearman. The p-value is approximately 0.94024, so do not reject the null hypothesis of no correlation.]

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

[Correct answer: There is no evidence that Nitrogen and Phosphorus concentrations are correlated -- Explanation: Both variables pass the intended normality check, so use Pearson's product-moment correlation. The correlation is r = 0.01253 with p = 0.93188. Because p > 0.05, do not reject the null hypothesis of no correlation; there is no evidence of a positive or negative linear association.]
