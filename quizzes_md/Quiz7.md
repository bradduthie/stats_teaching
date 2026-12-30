Quiz 7 – ANOVA and Associated Tests (Week 8 Material)
=========================

This quiz focuses on the Week 8 lab material (Week 7 was skipped). Use the [power_up.csv](https://bradduthie.github.io/stats_teaching/Quiz7/power_up.csv) dataset from Week 4 for Questions 1–7. Its categorical variables, including operating system and dam size, are used here to practise ANOVA and associated tests. Questions 8–10 use the new data shown below.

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

[Correct answer: Do not reject the null hypothesis because P > 0.05 -- Explanation: In Jamovi's One-Way ANOVA, put `Score` in Dependent Variables and `Dam_size` in Grouping Variables, then select Homogeneity test under Assumption Checks. Levene's test gives p = 0.514. Because p > 0.05, do not reject the null hypothesis of equal variances. The decision is based on the p-value, not on whether F is above or below 0.05.]

Question 2
---------------------------

Run the most appropriate test of the null hypothesis that mean player score does not differ among dam sizes. What is the test statistic? Report your answer to **2 or more decimal places**.

Answer 2
--------------------------

{0.7768, accepted range = 0.77 to 0.78}

[Correct answer: Any value between 0.77 and 0.78; the unrounded statistic is F = 0.77680 -- Explanation: Because Levene's test does not reject equal variances, run a one-way Fisher ANOVA with `Score` as the dependent variable and `Dam_size` as the grouping variable. The ANOVA table gives F = 0.77680.]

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

[Correct answer: Do not reject the null hypothesis that dam sizes have the same mean score -- Explanation: The one-way ANOVA gives p = 0.464. Since p > 0.05, do not reject the null hypothesis that mean scores are equal across dam sizes. This is not proof that the means are identical, so 'accept the null hypothesis' is not the appropriate wording.]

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

[Correct answer: Mean player score does not differ by OS -- Explanation: In Jamovi's factorial ANOVA, put `OS` and `Dam_size` in Fixed Factors and `Score` in Dependent Variable, including their interaction. The only p-value below 0.05 is for `OS` (p = 0.022). Reject only the null hypothesis that mean player score does not differ by operating system.]

Question 5
---------------------------

Using the same two-way ANOVA as in Question 4, what is the sum of squares for the unexplained variation? Report your answer to **1 or more decimal places**.

Answer 5
--------------------------

{32666.6428, margin=2}

[Correct answer: 32666.6428, with an absolute margin of 2 -- Explanation: The unexplained variation is the residual sum of squares in the two-way ANOVA table. With `Score` as the dependent variable and `OS`, `Dam_size`, and their interaction in the model, the residual sum of squares is 32666.64278.]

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

[Correct answer: Kruskal–Wallis test -- Explanation: For `Biodiversity` by `Dam_size`, the Shapiro–Wilk test gives p < 0.001, rejecting normality; `Biodiversity` is also an integer variable. Although ANOVA can tolerate some departures from normality, the intended choice here is the nonparametric Kruskal–Wallis test for the three independent dam-size groups.]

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

[Correct answer: If the null hypothesis is true, the probability of getting our Chi-square value or higher is P = 0.021 -- Explanation: The Kruskal–Wallis output gives p = 0.021. This is the probability, assuming the null hypothesis is true, of obtaining a Chi-square statistic at least as large as the observed value. It is not the probability that the null hypothesis is true or false.]

---

**New data for Questions 8–10**

A new sample contains 18 players, with six choosing each dam size. Enter the scores in a tidy format in Jamovi.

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

[Correct answer: One-way ANOVA -- Explanation: For the new-player data, the Shapiro–Wilk test gives p = 0.233 and Levene's test gives p = 0.990. Both p-values exceed 0.05, so neither normality nor equal variances is rejected. A one-way ANOVA is therefore appropriate for the three independent dam-size groups.]

Question 9
---------------------------

Using the new-player data in Question 8, run the most appropriate test of the null hypothesis that small, medium, and large dam groups all have the same mean score. What is the p-value? Report your answer to **3 decimal places**.

Answer 9
--------------------------

{0.009, margin=0.001}

[Correct answer: 0.009, with an absolute margin of 0.001 -- Explanation: A one-way Fisher ANOVA on the 18 new-player scores gives p ≈ 0.009. Since p < 0.05, reject the null hypothesis that all three dam-size groups have the same mean score.]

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

[Correct answer: medium and large -- Explanation: The Tukey HSD comparison identifies a significant difference between the medium and large dam groups (p = 0.00724); the other pairwise comparisons are not significant (small–medium p = 0.1321; small–large p = 0.3098). This agrees with the significant omnibus ANOVA in Question 9. The Canvas PDF's comment claiming that no pairs differ lists p-values inconsistent with the supplied 18 scores, so the answer here is calculated directly from those data.]
