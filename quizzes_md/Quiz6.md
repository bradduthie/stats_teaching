Quiz 6 – One-Sample, Paired, and Independent Tests
=========================

**Before you start**

This practice quiz covers one-sample, paired, and independent-samples tests. See [Chapter 22: The t-test](https://bradduthie.github.io/stats/Chapter_22.html) and [Chapter 23: Hypothesis testing and t-tests](https://bradduthie.github.io/stats/Chapter_23.html) in the stats book.

Download the **[old_forest_soil_pH.csv](https://bradduthie.github.io/stats_teaching/Quiz6/old_forest_soil_pH.csv)** dataset. It contains estimates of soil pH from 16 locations in old-growth forest in Scotland in 2010 and 2020. There is one missing 2020 value at location 8. There is no time limit, and you can revise and resubmit your answers.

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

[Correct answer: One sample t-test -- Explanation: Because we want to test if the mean of a sample is different from a specific value (4.8), we need to use either a one-sample t-test or a one-sample Wilcoxon test. We can eliminate the independent-samples t-test, paired-samples t-test, and Mann–Whitney U test because these compare two sets of measurements rather than comparing one sample with a fixed value. We should use a one-sample t-test if the data are normally distributed and a Wilcoxon test if they are not. To check normality, use the Assumption Checks option in jamovi. From the jamovi toolbar, navigate to 'T-Tests', then select 'One Sample T-Test' from the pull-down menu. Put `pH_2010` into the Dependent Variables box, then check the boxes for 'Normality test' and 'Q-Q plot'. Since the data appear roughly along the diagonal line of the Q–Q plot, and we do not reject the null hypothesis of the Shapiro–Wilk normality test (P = 0.690), there is no evidence of departure from normality. We can therefore use the one-sample Student's t-test.]

Question 2
---------------------------

Now run the appropriate test from Question 1. What is the test statistic? Report your answer to **2 decimal places**.

Answer 2
--------------------------

{-3.28, margin=0}

[Correct answer: -3.28 -- Explanation: From the jamovi toolbar, navigate to 'T-Tests', then select 'One Sample T-Test' from the pull-down menu. Put `pH_2010` into the Dependent Variables box and check the box for 'Student's' under the Tests options. Under Hypothesis, set the Test value to 4.8, then choose '< Test value' (the third radio button down). This tests the null hypothesis that the mean pH in 2010 is 4.8 against the one-sided alternative that it is less than 4.8. From the table to the right titled 'One Sample T-Test', the Student's row gives the test statistic t = −3.284, which rounds to −3.28 at 2 decimal places.]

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

[Correct answer: Reject the null hypothesis that the mean pH in 2010 was 4.8 because P < 0.05 -- Explanation: The test compares the null hypothesis that the mean pH in 2010 is 4.8 with the alternative that it is less than 4.8. In the same One Sample T-Test output used for Question 2, the Student's row reports t = −3.284 with 15 degrees of freedom and a one-sided p-value of 0.003 (0.002509 before rounding). Because P < 0.05, we reject the null hypothesis and conclude that there is evidence that mean pH in 2010 was less than 4.8. The negative test statistic is consistent with the observed sample mean of 4.4 being below the test value of 4.8.]

Question 4
---------------------------

Suppose that you want to test the null hypothesis that the mean pH from 2020 is 4.8 against the alternative that it is less than 4.8. Find the appropriate statistical test and run it in jamovi. What is the correct test statistic, p-value, and conclusion?

Answer 4
--------------------------

- [ ] t = 1.357, P = 0.902; do not reject null hypothesis
- [ ] t = 1.357, P = 0.902; reject null hypothesis
- [X] W = 73.00, p = 0.909; do not reject null hypothesis
- [ ] W = 73.00, p = 0.909; reject null hypothesis
- [ ] None of the above

[Correct answer: W = 73.00, p = 0.909; do not reject null hypothesis -- Explanation: From the jamovi toolbar, navigate to 'T-Tests', then select 'One Sample T-Test' from the pull-down menu. Put `pH_2020` into the Dependent Variables box. Under Assumption Checks, request the normality test and Q–Q plot. The Shapiro–Wilk test rejects the null hypothesis that the data are normally distributed (P = 0.018), so it is necessary to use a Wilcoxon rank test instead of a Student's t-test. Check the box for 'Wilcoxon rank' under the Tests options. Under Hypothesis, set the Test value to 4.8, then choose '< Test value' (the third radio button down), which tests the null hypothesis of no difference from 4.8 against the alternative that 2020 pH is lower. In the Wilcoxon W output, the test statistic is W = 73.00 and the one-sided p-value is 0.909. Because P > 0.05, we do not reject the null hypothesis. Other software may report a different but equivalent form of the Wilcoxon statistic.]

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

[Correct answer: There was a Type II error -- Explanation: In Question 4, we failed to reject the null hypothesis. A Type I error occurs when we reject the null hypothesis but it is actually true. A Type II error occurs when we fail to reject the null hypothesis but it is actually false. A Type III error is not something that we have learned; it is sometimes defined as a situation in which the null hypothesis is correctly rejected, but for the wrong reason. If the true mean pH in 2020 was less than 4.8, then the null hypothesis that the mean was 4.8 was false. Because we failed to reject that false null hypothesis, the analysis resulted in a Type II error, not a Type I error.]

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

[Correct answer: Paired samples t-test -- Explanation: The data for this test are naturally paired by location: each 2010 measurement is paired with the 2020 measurement at the same location. We therefore want to know whether the within-location change in pH between 2010 and 2020 is positive on average, rather than compare two independent groups. From the jamovi toolbar, navigate to 'T-Tests', then select 'Paired Samples T-Test' from the pull-down menu. Put `pH_2010`, then `pH_2020`, into the Paired Variables box so that they are Measure 1 and Measure 2, respectively. With this ordering, an increase in pH corresponds to Measure 1 < Measure 2 and a negative Measure 1 − Measure 2 difference. Do not forget the Assumption Checks: request the normality test (and Q–Q plot) to assess whether the paired differences between years are normally distributed. The Shapiro–Wilk test gives P = 0.475, so there is no reason to reject the null hypothesis that the differences are normally distributed. We can therefore use the paired Student's t-test instead of the nonparametric Wilcoxon test.]

Question 7
---------------------------

Run the most appropriate test identified in Question 6. If the null hypothesis is true and pH has not increased from 2010 to 2020, what is the probability of getting a test statistic as low as the one calculated from the test? Report your answer to **3 decimal places**.

Answer 7
--------------------------

{0.003, margin=0}

[Correct answer: 0.003 -- Explanation: From the jamovi toolbar, navigate to 'T-Tests', then select 'Paired Samples T-Test' from the pull-down menu. Put `pH_2010`, then `pH_2020`, into the Paired Variables box, making `pH_2010` Measure 1 and `pH_2020` Measure 2, and check 'Student's' under the Tests options. Under Hypothesis, choose 'Measure 1 < Measure 2' (the third radio button down). This is the direction that tests for an increase in pH: 2010 pH is lower than 2020 pH, so the paired Measure 1 − Measure 2 difference is negative. In the table titled 'Paired Samples T-Test', the Student's row gives t = −3.234 with 14 degrees of freedom and the corresponding one-sided p-value of 0.003. The p-value is the probability of getting a result as extreme or more extreme in the specified direction than the one observed, assuming that the null hypothesis of no increase is true, so the answer to report is 0.003. Because P < 0.05, the data support an increase in pH (soil becoming less acidic). Choosing 'Measure 1 > Measure 2' would instead test for a decrease in pH (acidification); given the observed negative difference, that opposite alternative gives p = 0.997, not 0.003.]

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

[Correct answer: Student's independent samples t-test -- Explanation: Here we need to test whether there is a difference between two independent groups, North and South, so we can eliminate the one-sample Wilcoxon test and paired-samples t-test, which do not test for differences between independent groups. From the jamovi toolbar, navigate to 'T-Tests', then select 'Independent Samples T-Test'. Put `pH_2020` in Dependent Variables and `Area` in Grouping Variable. The choice between Student's t-test, Welch's t-test, and the Mann–Whitney U test comes down to the Assumption Checks. Request the normality test and Q–Q plot: if we reject the null hypothesis that the data are normally distributed, we should use the Mann–Whitney U test. There is no reason to reject normality here (Shapiro–Wilk P = 0.179), so we do not use Mann–Whitney. Next, request the homogeneity-of-variance test. If Levene's test rejects the null hypothesis that the groups have equal variances, we need Welch's t-test. There is no reason to reject equal variances (P = 0.085), so we can continue with Student's independent-samples t-test, selected under Tests. The default two-sided alternative tests whether the North and South means differ, against the null hypothesis that they are the same.]

Question 9
---------------------------

How many degrees of freedom are there in the test identified in Question 8? Report your answer as an **integer**.

Answer 9
--------------------------

{13, margin=0}

[Correct answer: 13 -- Explanation: Run Student's independent-samples t-test with `pH_2020` as the dependent variable and `Area` as the grouping variable, as in Question 8. In the Independent Samples T-Test table, find the value under 'df' in the Student's t row. The value given is 13.00, which is reported as the integer 13. This also follows from the sample sizes: location 8 has a missing 2020 value, leaving 7 North and 8 South observations, so Student's independent-samples test has $n_{North} + n_{South} - 2 = 7 + 8 - 2 = 13$ degrees of freedom.]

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

[Correct answer: t-distribution -- Explanation: The independent-samples t-test compares the test statistic t = 2.096 with a t-distribution with 13 degrees of freedom. It then finds the probability of obtaining a result as extreme or more extreme than the observed statistic, assuming that the statistic was calculated from data for which the North and South groups have the same true mean pH. For the two-sided test in Question 8, this probability is P = 0.056. Thus the appropriate null distribution is the t-distribution, not the normal, binomial, Poisson, uniform, or F distribution; because 0.056 > 0.05, the result does not reject equal group means at the 0.05 level.]
