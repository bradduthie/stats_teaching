Quiz 10 – Randomisation, Bootstrapping, and Monte Carlo Methods
=========================

**Before you start**

This practice quiz covers randomisation, bootstrapping, and Monte Carlo methods. See [Chapter 35: Randomisation](https://bradduthie.github.io/stats/Chapter_35.html) in the stats book, including the sections on randomisation approaches, hypothesis testing, assumptions, and bootstrapping.

No datasets are needed to answer these questions. There is no time limit, and you can revise and resubmit your answers.

Question 1
---------------------------

Suppose that you wanted to use a randomisation approach to test whether fig wasp body volume differs between two species. What would be one potential advantage of this approach?

Answer 1
--------------------------

- [ ] Randomisation would be faster than a t-test
- [ ] The assumptions of randomisation can be more easily generalised to the whole population
- [ ] Only the randomisation approach can be used to calculate confidence intervals
- [X] The randomisation approach makes fewer assumptions about the data

[Correct answer: The randomisation approach makes fewer assumptions about the data -- Explanation: Randomisation approaches can make **fewer assumptions about the underlying data** than traditional parametric approaches. For a two-species comparison, the observed species labels can be permuted under the null hypothesis to build a reference distribution without requiring the same distributional assumptions as a standard parametric t-test. This is the potential advantage identified in [Section 35.4 of the stats book](https://bradduthie.github.io/stats/Chapter_35.html#randomisation-assumptions).

Randomisation does not eliminate every assumption: the validity of permuting labels still depends on the study design and exchangeability under the null hypothesis. It is also not inherently faster than a t-test; repeatedly recalculating a test statistic can be computationally more expensive. Randomisation by itself does not make a sample more representative or make generalisation to the whole population easier, because population generalisation depends primarily on how observations were sampled. Finally, randomisation is not the only approach that can produce confidence intervals; parametric methods and bootstrapping can also be used.]

Question 2
---------------------------

Assume that you want to use a randomisation approach to test the null hypothesis that a fig wasp's ovipositor length does not differ between two species. You calculate the difference between mean species ovipositor length, then randomise group identity 999 times and recalculate the difference each time. The magnitude of the randomised difference exceeds that of the actual difference 57 times. What is the best unbiased estimate of your p-value? Report your answer to **3 or more decimal places**.

Answer 2
--------------------------

{0.058, margin=0}

[Correct answer: 0.058 -- Explanation: The randomisation p-value is based on how many results are at least as extreme as the observed result. Here, the relevant statistic is the magnitude of the difference between the two species' mean ovipositor lengths. There are **57** randomised mean differences whose magnitudes exceed the magnitude of the actual difference. To obtain the recommended unbiased estimate, include the observed result by adding 1 to both the number of extreme results and the total number of results:

$p = \frac{57 + 1}{999 + 1} = \frac{58}{1000} = 0.058$.

The numerator is 57 randomised exceedances plus the one observed dataset, and the denominator is 999 randomisations plus that same observation. Adding the observation prevents an estimated p-value of zero and gives the standard unbiased randomisation-test estimate. The answer to three decimal places is therefore **0.058**, indicating that approximately 5.8% of the reference results are this extreme or more extreme under the randomisation null distribution. For further explanation, see [Section 35.3 of the stats book](https://bradduthie.github.io/stats/Chapter_35.html#randomisation-for-hypothesis-testing).]

Question 3
---------------------------

What kinds of statistical test could you use to determine whether two groups have the same mean? **Check all that apply.**

Answer 3
--------------------------

- [X] Linear regression
- [ ] Spearman rank correlation
- [X] Independent samples t-test
- [X] Randomisation test
- [X] ANOVA
- [ ] Chi-square test

[Correct answers: Linear regression, Independent samples t-test, Randomisation test, and ANOVA -- Explanation: Four of the listed approaches can test whether two groups have the same mean:

**Linear regression** is valid when the grouping variable is represented by a binary indicator (dummy variable). With one group coded 0 and the other coded 1, the intercept represents the reference group's mean and the slope represents the difference between the two group means. Testing whether that slope equals zero therefore tests the null hypothesis of equal group means. Regression is discussed in [Chapter 32 of the stats book](https://bradduthie.github.io/stats/Chapter_32.html).

An **independent samples t-test** directly tests the null hypothesis that two independent population means are equal, subject to its assumptions. See [Section 22.2](https://bradduthie.github.io/stats/Chapter_22.html#independent-samples-t-test).

A **randomisation test** can repeatedly reassign the two group labels under the null hypothesis, recalculate the difference in group means each time, and compare the observed difference with this randomisation distribution. See [Section 35.3](https://bradduthie.github.io/stats/Chapter_35.html#randomisation-for-hypothesis-testing).

A **one-way ANOVA** with a single categorical predictor containing two groups also tests equality of the group means. With exactly two groups, its F statistic is the square of the corresponding independent-samples t statistic and gives the same two-sided p-value under the usual model. See [Chapter 24](https://bradduthie.github.io/stats/Chapter_24.html).

**Spearman rank correlation** assesses monotonic association between two variables using ranks; it is not, as listed, a direct test that two group means are equal. A **Chi-square test** is used for frequencies or associations between categorical variables, not for comparing numerical group means in this setting. Therefore, select Linear regression, Independent samples t-test, Randomisation test, and ANOVA.]

Question 4
---------------------------

Suppose that you bootstrapped means 999 times for the following values: 10.3, 11.4, 9.4, 13.5, 16.4, 11.0, 10.2, 12.3, 14.5, 13.4, 11.9, and 12.6. What is the lowest possible mean value that you could get for any single bootstrap?

Answer 4
--------------------------

{9.4, margin=0}

[Correct answer: 9.4 -- Explanation: A bootstrap resample draws a new sample of the same size from the observed values **with replacement**. There are 12 observed values, so each bootstrap mean is calculated from 12 new draws, and any observed value can be selected once, more than once, or not at all.

The smallest observed value is **9.4**. No bootstrap mean can be below 9.4 because every value entering the calculation is at least 9.4. The minimum is theoretically attainable only in the unusual resample for which all 12 draws are 9.4. In that case, the bootstrap mean is $(12 \times 9.4)/12 = 9.4$.

On each independent draw, the probability of selecting 9.4 is $1/12$, so the probability that all 12 draws equal 9.4 is $P = (1/12)^{12} \approx 0.0000000000001122$. This is extremely unlikely, but it is possible. Repeating the bootstrap procedure 999 times does not change this theoretical minimum and does not guarantee that such an extreme resample will actually occur.]

Question 5
---------------------------

Which of the following randomisation approaches does **not** derive the null distribution from existing data?

Answer 5
--------------------------

- [ ] Resampling
- [ ] Bootstrapping
- [X] Monte Carlo
- [ ] None of the above

[Correct answer: Monte Carlo -- Explanation: **Monte Carlo** is the approach that does not need to derive its null distribution by resampling the existing observations. Instead, it generates new synthetic datasets from a fully specified model or distribution under the null hypothesis, then calculates the test statistic for each generated dataset to approximate the null distribution. For broader background on randomisation and bootstrapping, see [Chapter 35 of the stats book](https://bradduthie.github.io/stats/Chapter_35.html). The distinction here is that the Monte Carlo procedure generates a null distribution without resampling the existing data.

By contrast, resampling and bootstrapping construct samples from the observed data itself; bootstrapping specifically samples observations with replacement. Therefore, Resampling and Bootstrapping do derive their reference distributions from existing data, and 'None of the above' is not correct.]
