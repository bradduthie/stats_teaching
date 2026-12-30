Quiz 10 – Randomisation, Bootstrapping, and Monte Carlo Methods (Week 11 Material)
=========================

This quiz focuses on the material from Week 11 in the lab workbook: randomisation, bootstrapping, and Monte Carlo methods. No data are needed to answer these questions. There is no time limit, and you can revise and resubmit your answers.

Question 1
---------------------------

Suppose that you wanted to use a randomisation approach to test whether fig wasp body volume differs between two species. What would be one potential advantage of this approach?

Answer 1
--------------------------

- [ ] Randomisation would be faster than a t-test
- [ ] The assumptions of randomisation can be more easily generalised to the whole population
- [ ] Only the randomisation approach can be used to calculate confidence intervals
- [X] The randomisation approach makes fewer assumptions about the data

[Correct answer: The randomisation approach makes fewer assumptions about the data -- Explanation: Randomisation approaches make fewer assumptions about the underlying data than traditional parametric approaches. They are not inherently faster, and they are not the only way to calculate confidence intervals. See Section 34.4 of the workbook.]

Question 2
---------------------------

Assume that you want to use a randomisation approach to test the null hypothesis that a fig wasp's ovipositor length does not differ between two species. You calculate the difference between mean species ovipositor length, then randomise group identity 999 times and recalculate the difference each time. The magnitude of the randomised difference exceeds that of the actual difference 57 times. What is the best unbiased estimate of your p-value? Report your answer to **3 or more decimal places**.

Answer 2
--------------------------

{0.058, margin=0}

[Correct answer: 0.058 -- Explanation: Add one for the observed result to both the numerator and denominator: $p = (57 + 1)/(999 + 1) = 58/1000 = 0.058$. The added observation prevents an estimated p-value of zero and gives the unbiased randomisation-test estimate. See Section 34.3 of the workbook.]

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

[Correct answers: Linear regression, Independent samples t-test, Randomisation test, and ANOVA -- Explanation: A linear regression with a binary group indicator, an independent samples t-test, a randomisation test, and a one-way ANOVA can all compare two group means. The Canvas comments list the latter three; linear regression is also valid for the question as worded. A Spearman correlation assesses monotonic association, while a Chi-square test is used here for counts rather than group means. See Chapters 21.2, 27.1, 31, and 34.2 of the workbook.]

Question 4
---------------------------

Suppose that you bootstrapped means 999 times for the following values: 10.3, 11.4, 9.4, 13.5, 16.4, 11.0, 10.2, 12.3, 14.5, 13.4, 11.9, and 12.6. What is the lowest possible mean value that you could get for any single bootstrap?

Answer 4
--------------------------

{9.4, margin=0}

[Correct answer: 9.4 -- Explanation: Bootstrap sampling is sampling with replacement. The lowest possible mean is therefore the smallest observed value, 9.4, obtained only if every resampled observation is 9.4. This is extremely unlikely, but it is possible.]

Question 5
---------------------------

Which of the following randomisation approaches does **not** derive the null distribution from existing data?

Answer 5
--------------------------

- [ ] Resampling
- [ ] Bootstrapping
- [X] Monte Carlo
- [ ] None of the above

[Correct answer: Monte Carlo -- Explanation: A Monte Carlo procedure generates data from a specified model rather than resampling the existing observations. Resampling and bootstrapping derive their distributions from the observed data. See Section 34.6 of the workbook.]
