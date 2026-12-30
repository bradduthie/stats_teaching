Quiz 5 – Confidence Intervals and the Central Limit Theorem
=========================

This practice quiz covers probability models, their interpretation, and the central limit theorem from the Week 5 module. There is no time limit, and you can revise and resubmit your answers.

To answer the questions, use the [power_up.csv](https://bradduthie.github.io/stats_teaching/Quiz5/power_up.csv) dataset from the Week 4 lab. The data are described in [Chapter 16](https://bradduthie.github.io/SCIU4T4/Chapter_16.html) of the lab workbook. Each row is one player, with player ID (`Player_ID`), operating system (`OS`), dam-size choice (`Dam_size`), biodiversity investment (`Biodiversity`), community investment (`Community`), energy investment (`Energy`), and final score (`Score`).

Question 1
---------------------------

What is the standard error of player score across all players? Report your answer to **2 significant figures**, and do not include units.

Answer 1
--------------------------

{2.6, margin=0}

[Correct answer: 2.6 -- Explanation: In Jamovi, go to Exploration → Descriptives, put `Score` in Variables, and select 'Std error of Mean'. The standard error is 2.59, which is 2.6 to two significant figures.]

Question 2
---------------------------

What is the standard error of player scores for players who choose a large dam? Report your answer to **2 decimal places**, and do not include units.

Answer 2
--------------------------

{3.81, margin=0}

[Correct answer: 3.81 -- Explanation: In Exploration → Descriptives, put `Score` in Variables and `Dam_size` in 'Split by', then select 'Std error of Mean'. For the large-dam group, the standard error is 3.808, which rounds to 3.81.]

Question 3
---------------------------

What are the 95% confidence intervals around mean player score? Report both answers to **1 decimal place**.

Answer 3
--------------------------

Lower 95% CI: {90.8, margin=0}

Upper 95% CI: {101.1, margin=0}

[Correct answer: Lower 95% CI = 90.8; Upper 95% CI = 101.1 -- Explanation: In Exploration → Descriptives, put `Score` in Variables and select 'Confidence interval for the Mean'. Jamovi gives a lower bound of 90.76 and an upper bound of 101.1. To one decimal place, these are 90.8 and 101.1.]

Question 4
---------------------------

In Question 3, what distribution did Jamovi use to calculate the 95% confidence intervals?

Answer 4
--------------------------

- [ ] Poisson distribution
- [X] t-distribution
- [ ] normal distribution
- [ ] binomial distribution
- [ ] uniform distribution
- [ ] None of the above

[Correct answer: t-distribution -- Explanation: Jamovi uses a t-distribution for confidence intervals in the Descriptives menu. A normal distribution can approximate such intervals for large samples, but statistical software such as Jamovi and R uses the t-distribution to correct for finite sample size. See Chapter 18 and the Week 5 practical.]

Question 5
---------------------------

What are the 95% confidence intervals around the proportion of players who choose a medium dam size? Report both answers to **2 decimal places**.

Answer 5
--------------------------

Lower 95% CI: {0.09, margin=0}

Upper 95% CI: {0.26, margin=0}

[Correct answer: Lower 95% CI = 0.09; Upper 95% CI = 0.26 -- Explanation: The frequency table gives 40 large, 13 medium, and 21 small dams, so $\hat{p} = 13/74 = 0.1756757$. For a proportion, $SE = \sqrt{\hat{p}(1-\hat{p})/n}$. Using $\hat{p} \pm 1.96SE$ gives lower and upper limits of approximately 0.09 and 0.26 after rounding to two decimal places.]

Question 6
---------------------------

What are the 99% confidence intervals around mean player score for players who use an iPhone? Report both answers to **1 decimal place**.

Answer 6
--------------------------

Lower 99% CI: {67.3, margin=0}

Upper 99% CI: {103.1, margin=0}

[Correct answer: Lower 99% CI = 67.3; Upper 99% CI = 103.1 -- Explanation: In Exploration → Descriptives, put `Score` in Variables and `OS` in 'Split by'. Select 'Confidence interval for the Mean' and set the confidence level to 99%. For iPhone users, the limits are 67.32 and 103.1, which become 67.3 and 103.1 to one decimal place.]

Question 7
---------------------------

What would the 95% confidence intervals around mean player score for players who use an iPhone be if they were calculated with a **normal distribution**, rather than a t-distribution? Report both answers to **1 decimal place**.

Answer 7
--------------------------

Lower 95% CI: {73.1, margin=0}

Upper 95% CI: {97.3, margin=0}

[Correct answer: Lower 95% CI = 73.1; Upper 95% CI = 97.3 -- Explanation: For iPhone users, the mean is 85.23 and the standard error is 6.179. Using the normal 95% multiplier, $85.23 \pm 1.96(6.179)$, gives approximately 73.1 and 97.3 to one decimal place.]

Question 8
---------------------------

What would the 95% confidence intervals around mean player score for players who use an iPhone be if they were calculated with a **t-distribution**, rather than a normal distribution? Report both answers to **1 decimal place**.

Answer 8
--------------------------

Lower 95% CI: {72.2, margin=0}

Upper 95% CI: {98.3, margin=0}

[Correct answer: Lower 95% CI = 72.2; Upper 95% CI = 98.3 -- Explanation: Using Exploration → Descriptives with `Score` split by `OS` and a 95% confidence interval gives limits of 72.19 and 98.27 for iPhone users. These round to 72.2 and 98.3. The t multiplier is slightly larger than 1.96 because it accounts for finite sample size.]

Question 9
---------------------------

Given the answers to Questions 7 and 8, which distribution produces the narrower nominal 95% confidence interval?

Answer 9
--------------------------

- [X] normal distribution because the confidence intervals are narrower
- [ ] normal distribution because the confidence intervals are wider
- [ ] t distribution because the confidence intervals are narrower
- [ ] t distribution because the confidence intervals are wider
- [ ] It is impossible to determine this

[Correct answer: normal distribution because the confidence intervals are narrower -- Explanation: The normal-distribution interval is narrower: its z multiplier is 1.96, whereas the corresponding t multiplier is larger for a finite sample. Thus the normal calculation appears to express greater precision, although the t interval appropriately accounts for estimating the population standard deviation from a finite sample.]

Question 10
---------------------------

Which of the following is the best explanation for why the confidence intervals from Questions 7 and 8 differ?

Answer 10
--------------------------

- [ ] Confidence intervals calculated from the t-distribution, but not the normal distribution, assume a very large sample size
- [X] Confidence intervals calculated from the normal distribution, but not the t-distribution, assume a very large sample size
- [ ] Confidence intervals calculated from the t-distribution, but not the normal distribution, assume independence among player scores
- [ ] Confidence intervals calculated from the normal distribution, but not the t-distribution, assume independence among player scores
- [ ] Confidence intervals calculated from the t-distribution, but not the normal distribution, pool the standard error across the entire dataset
- [ ] Confidence intervals calculated from the normal distribution, but not the t-distribution, pool the standard error across the entire dataset

[Correct answer: Confidence intervals calculated from the normal distribution, but not the t-distribution, assume a very large sample size -- Explanation: The normal calculation effectively relies on a very large (technically infinite) sample size and therefore gives an over-precise interval for a finite sample. The t-distribution corrects for finite sample size, which is why Jamovi uses it automatically. Both approaches assume independent observations; neither explanation concerns pooling standard error across the whole dataset. See Chapter 18.]
