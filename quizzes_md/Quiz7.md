Quiz 7 – ANOVA and Associated Tests
=========================

**Before you start**

This practice quiz covers ANOVA and associated tests. See [Chapter 24: Analysis of variance](https://bradduthie.github.io/stats/Chapter_24.html), [Chapter 27: Two-way ANOVA](https://bradduthie.github.io/stats/Chapter_27.html), and [Chapter 28: ANOVA and associated tests](https://bradduthie.github.io/stats/Chapter_28.html) in the stats book.

For Questions 1–7, download the **[power_up.csv](https://bradduthie.github.io/stats/data/power_up.csv)** dataset introduced in [Chapter 17: Probability and simulation](https://bradduthie.github.io/stats/Chapter_17.html). Its categorical variables, including mobile-app operating system and dam type, are used to practise ANOVA and associated tests. Questions 8–10 use the new-player data shown below. There is no time limit, and you can revise and resubmit your answers.

Question 1
---------------------------

Assume that you want to run an ANOVA to test the null hypothesis that mean player score is not different for different dam sizes. Before running the ANOVA, use Levene's test to test the null hypothesis that group variances are the same. What should you conclude?

Answer 1
--------------------------

- [ ] Do not reject the null hypothesis of equal variances because F > 0.05
- [ ] Reject the null hypothesis of equal variances because F < 0.05
- [X] Do not reject the null hypothesis because P > 0.05
- [ ] Reject the null hypothesis because P < 0.05
- [ ] None of the above

[Correct answer: Do not reject the null hypothesis because P > 0.05 -- Explanation: A Levene's homogeneity of variance test can be used by going to the Analysis tab of the jamovi toolbar and selecting ANOVA, then 'One-Way ANOVA' from the pull-down menu. Place `Score` into the Dependent Variables box and `Dam_size` into the Grouping Variables box. Next, check the 'Homogeneity test' box under 'Assumption Checks'. The Homogeneity of Variances table will appear in the right panel of jamovi. Levene's test gives p = 0.514. Because p > 0.05, do not reject the null hypothesis that the group variances are equal. The decision is based on the p-value, not on whether F is above or below 0.05.]

Question 2
---------------------------

Run the most appropriate test of the null hypothesis that mean player score does not differ among dam sizes. What is the test statistic? Report your answer to **2 or more decimal places**.

Answer 2
--------------------------

{0.7768, accepted range = 0.77 to 0.78}

[Correct answer: Any value between 0.77 and 0.78; the unrounded statistic is F = 0.77680 -- Explanation: The Levene's test from Question 1 confirms that we can run a one-way ANOVA instead of the non-parametric equivalent. Go to the Analysis tab of the jamovi toolbar and select ANOVA, then 'One-Way ANOVA' from the pull-down menu. Place `Score` into the Dependent Variables box and `Dam_size` into the Grouping Variables box. Next, make sure that 'Assume equal (Fisher's)' is checked under Variances. An ANOVA output table will appear in the right panel with a test statistic of F = 0.77680. Therefore, any value between 0.77 and 0.78 is within the accepted answer range.]

Question 3
---------------------------

Based on the output of the test in Question 2, what conclusion should you make?

Answer 3
--------------------------

- [ ] Reject the null hypothesis that dam sizes have the same mean score
- [X] Do not reject the null hypothesis that dam sizes have the same mean score
- [ ] Accept the null hypothesis that dam sizes have the same mean score
- [ ] Reject the null hypothesis that dam sizes have different mean scores
- [ ] None of the above

[Correct answer: Do not reject the null hypothesis that dam sizes have the same mean score -- Explanation: The output table of the one-way ANOVA has a p-value of p = 0.464. Because this value is greater than 0.05, we do not reject the null hypothesis that group means are equal; that is, we do not reject the null hypothesis that dam sizes have the same mean player score. Note that we should never accept a null hypothesis. Failing to reject it does not prove that the means are identical, so 'accept the null hypothesis' is not the appropriate wording.]

Question 4
---------------------------

Run a two-way ANOVA to test whether `OS`, `Dam_size`, and their interaction have a significant effect on player score. Which null hypothesis should be rejected?

Answer 4
--------------------------

- [X] Mean player score does not differ by OS
- [ ] Mean player score does not differ by dam size
- [ ] There is no interaction between OS and dam size
- [ ] We should reject more than one null hypothesis
- [ ] None of the above

[Correct answer: Mean player score does not differ by OS -- Explanation: From the Analyses tab in jamovi, navigate to ANOVA, then choose 'ANOVA' again from the pull-down menu. Put `OS` and `Dam_size` into the Fixed Factors box, then put `Score` into the Dependent Variable box so that the two-way ANOVA tests OS, Dam_size, and their interaction. From the ANOVA output table, the only p-value less than 0.05 is from the test of the effect of OS on player score (p = 0.022). The remaining p-values, for Dam_size and the OS-by-Dam_size interaction, are greater than 0.05. Therefore, the only null hypothesis that we should reject is that mean player score does not differ among operating system types.]

Question 5
---------------------------

Using the same two-way ANOVA as in Question 4, what is the sum of squares for the unexplained variation? Report your answer to **1 or more decimal places**.

Answer 5
--------------------------

{32666.6428, margin=2}

[Correct answer: 32666.6428, with an absolute margin of 2 -- Explanation: From the Analyses tab in jamovi, navigate to ANOVA, then choose 'ANOVA' again from the pull-down menu. Put `OS` and `Dam_size` into the Fixed Factors box, then put `Score` into the Dependent Variable box to run the same two-way ANOVA as in Question 4, including the OS-by-Dam_size interaction. The sum of squares for the unexplained variation is the residual sum of squares from the ANOVA output table. This has a value of 32666.64278, so the reported answer is 32666.6428, with an accepted absolute margin of 2.]

Question 6
---------------------------

Now suppose that you want to test the null hypothesis that mean Biodiversity investment does not differ with dam size. Test the assumptions of ANOVA. Based on these assumptions, what kind of test should you use?

Answer 6
--------------------------

- [ ] One-way ANOVA
- [ ] Two-way ANOVA
- [ ] ANCOVA
- [ ] Wilcoxon signed-rank test
- [X] Kruskal–Wallis test

[Correct answer: Kruskal–Wallis test -- Explanation: A Shapiro–Wilk test of normality and Levene's homogeneity of variance test can be used by going to the Analysis tab of the jamovi toolbar and selecting ANOVA, then 'One-Way ANOVA' from the pull-down menu. Place `Biodiversity` into the Dependent Variables box and `Dam_size` into the Grouping Variables box. Next, check the 'Homogeneity test' and 'Normality test' boxes under 'Assumption Checks'. If we check the assumptions of ANOVA, the Shapiro–Wilk test of normality shows that we should reject the null hypothesis that Biodiversity investment is normally distributed (p < 0.001). Biodiversity investment is also an integer, which should make us suspicious of the assumption of normality. While ANOVA is robust to deviations from normality, here we should use the non-parametric Kruskal–Wallis test instead for the three independent dam-size groups.]

Question 7
---------------------------

Run the appropriate test of the null hypothesis that Biodiversity investment does not differ with dam size. Based on the output, what is the most accurate conclusion?

Answer 7
--------------------------

- [ ] The probability that the null hypothesis is true is P = 0.021
- [ ] The probability that the null hypothesis is false is P = 0.021
- [X] If the null hypothesis is true, the probability of getting our Chi-square value or higher is P = 0.021
- [ ] If the null hypothesis is true, the probability of getting our Chi-square value or lower is P = 0.021
- [ ] The probability that the null hypothesis is true is P = 0.082
- [ ] The probability that the null hypothesis is false is P = 0.082
- [ ] If the null hypothesis is true, the probability of getting our F value or higher is P = 0.082
- [ ] If the null hypothesis is true, the probability of getting our F value or lower is P = 0.082

[Correct answer: If the null hypothesis is true, the probability of getting our Chi-square value or higher is P = 0.021 -- Explanation: The correct test to run here is the Kruskal–Wallis test. Go to the Analysis tab of the jamovi toolbar and select ANOVA, then 'One-Way ANOVA: Kruskal–Wallis' from the pull-down menu (the second-to-last option). Place `Biodiversity` into the Dependent Variables box and `Dam_size` into the Grouping Variables box. Remember that a p-value is the probability of getting a test statistic as extreme as, or more extreme than, the one we calculated, assuming that the null hypothesis is true. We cannot know the probability that the null hypothesis, or the alternative hypothesis, is true from this p-value. The p-value of the Kruskal–Wallis test, shown under p in the output table, is 0.021. Here, this is the probability of getting our Chi-square value or higher if the null hypothesis is true. Because p < 0.05, reject the null hypothesis; the p-value is not the probability that the null hypothesis is true or false.]

---

**New data for Questions 8–10**

A new sample contains 18 players, with six choosing each dam size. Enter the scores in a tidy format in jamovi.

| Small | Medium | Large |
|------:|-------:|------:|
| 113.1 | 101.7 | 127.0 |
| 96.4 | 86.3 | 125.1 |
| 95.7 | 87.3 | 103.8 |
| 110.2 | 69.2 | 100.4 |
| 86.8 | 77.9 | 110.9 |
| 123.0 | 107.1 | 128.6 |

Question 8
---------------------------

Suppose that you want to test the null hypothesis that players using small, medium, and large dams all have the same score. Based on your assumption checks, which type of test should you use?

Answer 8
--------------------------

- [X] One-way ANOVA
- [ ] Two-way ANOVA
- [ ] ANCOVA
- [ ] Wilcoxon signed-rank test
- [ ] Kruskal–Wallis test

[Correct answer: One-way ANOVA -- Explanation: A Shapiro–Wilk test of normality and Levene's homogeneity of variance test can be used by going to the Analysis tab of the jamovi toolbar and selecting ANOVA, then 'One-Way ANOVA' from the pull-down menu. After entering the new-player data in tidy format, place `Score` into the Dependent Variables box and `Dam_size` into the Grouping Variables box. Next, check the 'Homogeneity test' and 'Normality test' boxes under 'Assumption Checks'. If we check the assumptions of ANOVA, the Shapiro–Wilk test of normality gives p = 0.233, and Levene's test gives p = 0.990. Since both of these p-values exceed 0.05, we do not reject the null hypothesis that the data are normally distributed, or the null hypothesis that the group variances are equal. It is therefore safe to use the one-way ANOVA for the three independent dam-size groups.]

Question 9
---------------------------

Using the new-player data in Question 8, run the most appropriate test of the null hypothesis that small, medium, and large dam groups all have the same mean score. What is the p-value? Report your answer to **3 decimal places**.

Answer 9
--------------------------

{0.009, margin=0.001}

[Correct answer: 0.009, with an absolute margin of 0.001 -- Explanation: We can run a one-way ANOVA to test the null hypothesis that players using small, medium, and large dams all have the same mean score. Go to the Analysis tab of the jamovi toolbar and select ANOVA, then 'One-Way ANOVA' from the pull-down menu. Place `Score` into the Dependent Variables box and `Dam_size` into the Grouping Variables box. Check the box for 'Assume equal (Fisher's)' under the Variances options, as justified by the assumption checks in Question 8. From the one-way ANOVA output table, we can see that p = 0.009 for the 18 new-player scores. Because p < 0.05, reject the null hypothesis that all three dam-size groups have the same mean score. Report the p-value as 0.009 to three decimal places; the accepted absolute margin is 0.001.]

Question 10
---------------------------

Using the same new-player data, run Tukey's Honestly Significant Difference (HSD) test. Which two dam sizes have significantly different scores?

Answer 10
--------------------------

- [ ] small and medium
- [ ] small and large
- [X] medium and large
- [ ] all dam sizes are significantly different
- [ ] no dam sizes are significantly different

[Correct answer: medium and large -- Explanation: There are two ways to conduct Tukey's HSD. One is to use the same One-Way ANOVA input as in Question 9 and open the 'Post-Hoc Tests' pull-down underneath it. Check the radio button for 'Tukey (equal variances)'. A table will appear in the right panel with comparisons between all combinations of small, medium, and large dams. The directly calculated Tukey-adjusted p-values from the 18 supplied scores are p = 0.00724189 for medium-large, p = 0.132099 for medium-small, and p = 0.309844 for large-small. Only the medium-large p-value is less than 0.05, so the medium and large dam groups have significantly different scores; the medium-small and large-small comparisons are not significant. Another approach is to set up an ANOVA by going to the ANOVA button in the jamovi toolbar and choosing 'ANOVA' from the pull-down menu. Put `Dam_size` into Fixed Factors and `Score` into Dependent Variable, then scroll down to the 'Post Hoc Tests' pull-down menu. Select 'Tukey' from the available checkboxes and put `Dam_size` into the box to the right. A table of comparisons will appear with p_tukey as the last column, leading to the same conclusion. This significant pairwise difference agrees with the significant omnibus ANOVA in Question 9.]
