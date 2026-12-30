Quiz 6 – One-Sample, Paired, and Independent Tests
=========================

This quiz focuses on the Week 6 lab material. Use the [old_forest_soil_pH.csv](https://bradduthie.github.io/stats_teaching/Quiz6/old_forest_soil_pH.csv) dataset, which contains soil pH estimates from 16 old-growth forest locations in Scotland in 2010 and 2020. There is one missing 2020 value at location 8.

Question 1
---------------------------

Suppose that you want to test whether the mean pH from 2010 is less than 4.8. Based on a Shapiro–Wilk test of normality and a Q–Q plot, what would be the most appropriate statistical test to use?

Answer 1
--------------------------

- [X] One sample t-test
- [ ] Independent samples t-test
- [ ] Paired samples t-test
- [ ] Wilcoxon test
- [ ] Mann–Whitney U test

[Correct answer: One sample t-test -- Explanation: The question compares one sample with the specific value 4.8, so only a one-sample t-test or one-sample Wilcoxon test is relevant. In Jamovi, put `pH_2010` in a One Sample T-Test and request the normality test and Q–Q plot. The Shapiro–Wilk p-value is 0.690 and the Q–Q plot is approximately diagonal, so there is no reason to reject normality. Use the one-sample Student's t-test.]

Question 2
---------------------------

Now run the appropriate test from Question 1. What is the test statistic? Report your answer to **2 decimal places**.

Answer 2
--------------------------

{-3.28, margin=0}

[Correct answer: -3.28 -- Explanation: In Jamovi's One Sample T-Test, put `pH_2010` in Dependent Variables, select Student's, set the test value to 4.8, and choose the less-than alternative. The test statistic is −3.284, which rounds to −3.28.]

Question 3
---------------------------

From the test run in Questions 1 and 2, what can you conclude?

Answer 3
--------------------------

- [ ] Fail to reject the null hypothesis that the mean pH in 2010 was 4.8 because P > 0.05
- [ ] Fail to reject the null hypothesis that the mean pH in 2010 was 4.8 because P < 0.05
- [ ] Reject the null hypothesis that the mean pH in 2010 was 4.8 because P > 0.05
- [X] Reject the null hypothesis that the mean pH in 2010 was 4.8 because P < 0.05
- [ ] The test results are inconclusive

[Correct answer: Reject the null hypothesis that the mean pH in 2010 was 4.8 because P < 0.05 -- Explanation: The one-sided test compares the null hypothesis that the mean is 4.8 with the alternative that it is below 4.8. Its p-value is less than 0.05, so reject the null hypothesis. The negative t statistic is consistent with the sample mean being below 4.8.]

Question 4
---------------------------

Suppose that you want to test the null hypothesis that the mean pH from 2020 is 4.8 against the alternative that it is less than 4.8. Find the appropriate statistical test and run it in Jamovi. What is the correct test statistic, p-value, and conclusion?

Answer 4
--------------------------

- [ ] t = 1.357, P = 0.902; do not reject null hypothesis
- [ ] t = 1.357, P = 0.902; reject null hypothesis
- [X] W = 73.00, p = 0.909; do not reject null hypothesis
- [ ] W = 73.00, p = 0.909; reject null hypothesis
- [ ] None of the above

[Correct answer: W = 73.00, p = 0.909; do not reject null hypothesis -- Explanation: For `pH_2020`, the Shapiro–Wilk test gives P = 0.018, so normality is rejected and a one-sample Wilcoxon test is appropriate. Set the test value to 4.8 and choose the less-than alternative. Jamovi reports W = 73.00 and p = 0.909. Because p > 0.05, do not reject the null hypothesis. Other software may report a different, but equivalent, Wilcoxon statistic.]

Question 5
---------------------------

If we somehow knew that the true mean pH in 2020 was actually less than 4.8, what could we conclude about the statistical analysis from Question 4?

Answer 5
--------------------------

- [ ] The analysis was correct
- [ ] There was a Type I error
- [X] There was a Type II error
- [ ] There was a Type III error
- [ ] There was either a Type I or Type II error, but we cannot know which one

[Correct answer: There was a Type II error -- Explanation: Question 4 fails to reject the null hypothesis. If the true mean really is below 4.8, that null hypothesis is false. Failing to reject a false null hypothesis is a Type II error. A Type I error would instead be rejecting a true null hypothesis.]

Question 6
---------------------------

Suppose that you now want to test the hypothesis that soil pH increased from 2010 to 2020 (that is, the soil became less acidic). What would be the most appropriate statistical test?

Answer 6
--------------------------

- [ ] One sample t-test
- [ ] Independent samples t-test
- [X] Paired samples t-test
- [ ] Wilcoxon test
- [ ] Mann–Whitney U test

[Correct answer: Paired samples t-test -- Explanation: Measurements in 2010 and 2020 are paired by location. Test the within-location differences, not two independent groups. In Jamovi's Paired Samples T-Test, enter `pH_2010` and `pH_2020` and check the normality of their differences. The Shapiro–Wilk p-value is 0.475, so there is no reason to reject normality and the paired Student's t-test is appropriate.]

Question 7
---------------------------

Run the most appropriate test identified in Question 6. If the null hypothesis is true and pH has not increased from 2010 to 2020, what is the probability of getting a test statistic as low as the one calculated from the test? Report your answer to **3 decimal places**.

Answer 7
--------------------------

{0.003, margin=0}

[Correct answer: 0.003 -- Explanation: In Jamovi, enter `pH_2010` as Measure 1 and `pH_2020` as Measure 2, then select 'Measure 1 < Measure 2' to test for an increase. The output gives t = −3.234 and a one-sided p-value of 0.003. Thus the data support an increase in pH. The Canvas PDF called this acidification, but that reverses the direction: testing for acidification would use the opposite alternative and give p = 0.997.]

Question 8
---------------------------

Now suppose that you want to test the null hypothesis that average 2020 soil pH is the same in North and South areas. Based on this dataset, which test should you run?

Answer 8
--------------------------

- [X] Student's independent samples t-test
- [ ] Welch's independent samples t-test
- [ ] Mann–Whitney U test
- [ ] Wilcoxon test
- [ ] Paired samples t-test

[Correct answer: Student's independent samples t-test -- Explanation: North and South are independent groups. The normality check gives P = 0.179, so there is no reason to choose Mann–Whitney on normality grounds. Levene's test gives P = 0.085, so equal variances are not rejected and Student's independent-samples t-test is appropriate rather than Welch's test.]

Question 9
---------------------------

How many degrees of freedom are there in the test identified in Question 8? Report your answer as an **integer**.

Answer 9
--------------------------

{13, margin=0}

[Correct answer: 13 -- Explanation: Run Student's independent-samples t-test for `pH_2020` by area and read the df column. Jamovi displays 13.00, which should be entered as the integer 13. The missing 2020 observation reduces the usable sample size.]

Question 10
---------------------------

To what null distribution is the test statistic compared in the test run in Question 8?

Answer 10
--------------------------

- [ ] Normal distribution
- [ ] Binomial distribution
- [ ] Poisson distribution
- [ ] Uniform distribution
- [X] t-distribution
- [ ] F distribution

[Correct answer: t-distribution -- Explanation: The independent-samples t statistic (2.096) is compared with a t-distribution with 13 degrees of freedom. The corresponding two-sided p-value is 0.056 when the null hypothesis of equal group means is true.]
