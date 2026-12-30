Quiz 5 – Confidence Intervals and the Central Limit Theorem
=========================

**Before you start**

This practice quiz covers probability models and their interpretation, the [Central Limit Theorem (Chapter 16)](https://bradduthie.github.io/stats/Chapter_16.html), [confidence intervals (Chapter 18)](https://bradduthie.github.io/stats/Chapter_18.html), and [t-intervals (Chapter 19)](https://bradduthie.github.io/stats/Chapter_19.html).

To answer the questions, download the **[power_up.csv](https://bradduthie.github.io/stats/data/power_up.csv)** dataset introduced in [Chapter 17: Probability and simulation](https://bradduthie.github.io/stats/Chapter_17.html). It contains observations from players of the video game Power Up!, which explores environmental justice and hydropower.

Each player has an ID (`Player_ID`), operating system (`OS`), dam-size choice (`Dam_size`), biodiversity investment (`Biodiversity`), community investment (`Community`), energy investment (`Energy`), and final score (`Score`). There is no time limit, and you can revise and resubmit your answers.

Question 1
---------------------------

What is the standard error of player score across all players? Report your answer to **2 significant figures**, and do not include units.

Answer 1
--------------------------

{2.6, margin=0}

[Correct answer: 2.6 -- Explanation: To find the standard error, navigate to 'Exploration', then 'Descriptives' in the jamovi toolbar. Next, move the variable `Score` to the Variables box. Scroll down to the 'Statistics' drop-down menu and make sure that 'Std error of Mean' is checked. The Descriptives table that appears to the right will include a row for the standard error. The value will be 2.59, which is 2.6 when rounded to 2 significant figures.]

Question 2
---------------------------

What is the standard error of player scores for players who choose a large dam? Report your answer to **2 decimal places**, and do not include units.

Answer 2
--------------------------

{3.81, margin=0}

[Correct answer: 3.81 -- Explanation: To find the standard error, navigate to 'Exploration', then 'Descriptives' in the jamovi toolbar. Next, move the variable `Score` to the Variables box, then the variable `Dam_size` to the 'Split by' box. Scroll down to the 'Statistics' drop-down menu and make sure that 'Std error of Mean' is checked. The Descriptives table that appears to the right will include a row for the standard error for each dam size. For players who chose a large dam, the value will be 3.808, which is 3.81 when rounded to 2 decimal places.]

Question 3
---------------------------

What are the 95% confidence intervals around mean player score? Report both answers to **1 decimal place**.

Answer 3
--------------------------

Lower 95% CI: {90.8, margin=0}

Upper 95% CI: {101.1, margin=0}

[Correct answer: Lower 95% CI = 90.8; Upper 95% CI = 101.1 -- Explanation: To find the 95% confidence intervals, navigate to 'Exploration', then 'Descriptives' in the jamovi toolbar. Next, move the variable `Score` to the Variables box. Scroll down to the 'Statistics' drop-down menu and make sure that 'Confidence interval for the Mean' is checked, with 95 in the confidence-level box. The Descriptives table that appears to the right will include rows for '95% CI mean lower bound' and '95% CI mean upper bound'. The values will be 90.76 for the lower CI and 101.1 for the upper CI. When rounded to 1 decimal place, the answer is therefore Lower 95% CI = 90.8 and Upper 95% CI = 101.1.]

Question 4
---------------------------

In Question 3, what distribution did jamovi use to calculate the 95% confidence intervals?

Answer 4
--------------------------

- [ ] Poisson distribution
- [X] t-distribution
- [ ] normal distribution
- [ ] binomial distribution
- [ ] uniform distribution
- [ ] None of the above

[Correct answer: t-distribution -- Explanation: jamovi uses a t-distribution to calculate confidence intervals in the Descriptives menu. This is mentioned in [Chapter 18](https://bradduthie.github.io/stats/Chapter_18.html) of the stats book and in [Section 20.1, Confidence intervals with distrACTION](https://bradduthie.github.io/stats/Chapter_20.html#confidence-intervals-with-distraction). Another sensible answer would be 'normal distribution', which could be used to calculate CIs (especially for large sample sizes), but statistical software such as jamovi and R will use the t-distribution here to correct for finite sample size.]

Question 5
---------------------------

What are the 95% confidence intervals around the proportion of players who choose a medium dam size? Report both answers to **2 decimal places**.

Answer 5
--------------------------

Lower 95% CI: {0.09, margin=0}

Upper 95% CI: {0.26, margin=0}

[Correct answer: Lower 95% CI = 0.09; Upper 95% CI = 0.26 -- Explanation: To do this, first navigate to 'Exploration', then 'Descriptives' in the jamovi toolbar. Next, move the variable `Dam_size` to the Variables box, then check the 'Frequency tables' box below. A table of frequencies will appear on the panel to the right with counts for large (40), medium (13), and small (21) dam sizes. To get the proportion of people who chose a medium dam size, divide 13 by the total 40 + 13 + 21 dams: $13/74 = 0.1756757$. Next, use the formula introduced in [Section 18.2](https://bradduthie.github.io/stats/Chapter_18.html#binomial-distribution-cis) to find the standard error of the proportion ($p$):<br>$SE(p) = \sqrt{\frac{p(1-p)}{N}}$.<br><br>The calculation is therefore:<br>$SE(p) = \sqrt{\frac{0.1756757(1-0.1756757)}{74}} = 0.04423734$.<br><br>With this calculation made, we can use the general formulae for lower and upper confidence intervals:<br>$LCI = \bar{x} - (z \times SE)$,<br>$UCI = \bar{x} + (z \times SE)$.<br><br>The z-score associated with 95% confidence intervals is 1.96. This was also mentioned in [Section 18.1](https://bradduthie.github.io/stats/Chapter_18.html#normal-distribution-cis) of the stats book; you can use the [interactive application](https://bradduthie.github.io/stats/app/zandp/) to visualise it more clearly. If we put our values into the above equations, we get:<br>$LCI = 0.1756757 - (1.96 \times 0.04423734) = 0.08897051$,<br>$UCI = 0.1756757 + (1.96 \times 0.04423734) = 0.2623809$.<br><br>When rounding these results to 2 decimal places, we get the final answer of LCI = 0.09 and UCI = 0.26.]

Question 6
---------------------------

What are the 99% confidence intervals around mean player score for players who use an iPhone? Report both answers to **1 decimal place**.

Answer 6
--------------------------

Lower 99% CI: {67.3, margin=0}

Upper 99% CI: {103.1, margin=0}

[Correct answer: Lower 99% CI = 67.3; Upper 99% CI = 103.1 -- Explanation: To find the 99% confidence intervals, navigate to 'Exploration', then 'Descriptives' in the jamovi toolbar. Next, move the variable `Score` to the Variables box and put `OS` in the 'Split by' box. Scroll down to the 'Statistics' drop-down menu and make sure that 'Confidence interval for the Mean' is checked and '99' is in the box next to it. The Descriptives table that appears to the right will include rows for '99% CI mean lower bound' and '99% CI mean upper bound', split by OS. For players who use an iPhone, the values will be 67.32 for the lower CI and 103.1 for the upper CI. When rounded to 1 decimal place, the answer is therefore Lower 99% CI = 67.3 and Upper 99% CI = 103.1.]

Question 7
---------------------------

What would the 95% confidence intervals around mean player score for players who use an iPhone be if they were calculated with a **normal distribution**, rather than a t-distribution? Report both answers to **1 decimal place**.

Answer 7
--------------------------

Lower 95% CI: {73.1, margin=0}

Upper 95% CI: {97.3, margin=0}

[Correct answer: Lower 95% CI = 73.1; Upper 95% CI = 97.3 -- Explanation: To answer this question, you first needed to find the mean and standard error of scores for players who use an iPhone. You can do this in the Descriptives menu of jamovi by moving `Score` to Variables, splitting scores by `OS`, and selecting 'Mean' and 'Std error of Mean' under 'Statistics'. For iPhone users, the output gives:<br><br>Mean = 85.23<br>Standard error = 6.179<br><br>Next, use the formula for calculating confidence intervals, first introduced in [Section 18.1](https://bradduthie.github.io/stats/Chapter_18.html#normal-distribution-cis):<br>$LCI = \bar{x} - (z \times SE)$,<br>$UCI = \bar{x} + (z \times SE)$.<br><br>The z-scores associated with 95% of the probability density in a standard normal distribution (a distribution with mean 0 and standard deviation 1) are -1.96 and 1.96, so 1.96 is the value we need to use in the formulae above; that is, we multiply the SE by 1.96. Substituting the iPhone mean and standard error gives:<br>$LCI = 85.23 - (1.96 \times 6.179) = 73.11916$,<br>$UCI = 85.23 + (1.96 \times 6.179) = 97.34084$.<br><br>When rounded to 1 decimal place, the correct answer is therefore LCI = 73.1 and UCI = 97.3. To get the correct z-score, in addition to consulting [Section 18.1](https://bradduthie.github.io/stats/Chapter_18.html#normal-distribution-cis), you could have used the distrACTION module or the [interactive application](https://bradduthie.github.io/stats/app/zandp/) from that chapter.]

Question 8
---------------------------

What would the 95% confidence intervals around mean player score for players who use an iPhone be if they were calculated with a **t-distribution**, rather than a normal distribution? Report both answers to **1 decimal place**.

Answer 8
--------------------------

Lower 95% CI: {72.2, margin=0}

Upper 95% CI: {98.3, margin=0}

[Correct answer: Lower 95% CI = 72.2; Upper 95% CI = 98.3 -- Explanation: To find the 95% confidence intervals, navigate to 'Exploration', then 'Descriptives' in the jamovi toolbar. Next, move the variable `Score` to the Variables box, and put `OS` in the 'Split by' box. Scroll down to the 'Statistics' drop-down menu and make sure that 'Confidence interval for the Mean' is checked, with 95 in the confidence-level box. The Descriptives table that appears to the right will include rows for '95% CI mean lower bound' and '95% CI mean upper bound', split by OS. For players who use an iPhone, the values will be 72.19 for the lower CI and 98.27 for the upper CI. When rounded to 1 decimal place, the answer is therefore Lower 95% CI = 72.2 and Upper 95% CI = 98.3. These differ from the normal-distribution limits because jamovi uses a t multiplier, rather than z = 1.96, to account for finite sample size.]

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

[Correct answer: normal distribution because the confidence intervals are narrower -- Explanation: The normal distribution appears to express more confidence because its confidence interval (the difference between the LCI and UCI) is smaller when using z-scores rather than the t-scores calculated in jamovi. The normal 95% multiplier is 1.96, whereas the corresponding t multiplier is larger for a finite sample, so the normal calculation produces the narrower interval and appears more precise. The t interval nevertheless appropriately accounts for estimating the population standard deviation from a finite sample.]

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

[Correct answer: Confidence intervals calculated from the normal distribution, but not the t-distribution, assume a very large sample size -- Explanation: The normal distribution assumes a very large (technically infinite) sample size, and this causes our confidence in the mean to be over-estimated for a finite sample. To correct for a small sample size, we need to use the t-distribution, which is what jamovi does automatically. Both approaches assume independent observations; the difference is not that either approach pools the standard error across the entire dataset. See [Chapter 19](https://bradduthie.github.io/stats/Chapter_19.html) of the stats book for more details.]
