Quiz 9 – Simple and Multiple Linear Regression
=========================

**Before you start**

This practice quiz covers simple and multiple linear regression. See [Chapter 32: Simple linear regression](https://bradduthie.github.io/stats/Chapter_32.html), [Chapter 33: Multiple regression](https://bradduthie.github.io/stats/Chapter_33.html), and [Chapter 34: Using regression](https://bradduthie.github.io/stats/Chapter_34.html) in the stats book.

The genus Sedum (family Crassulaceae) includes over 600 species of flowering plants. Download the **[Sedum_traits.csv](https://bradduthie.github.io/stats_teaching/Quiz9/Sedum_traits.csv)** dataset, which contains trait measurements from *S. acre*, *S. album*, and *S. sexangulare* in the UK. There is no time limit, and you can revise and resubmit your answers.

The dataset columns are:

1. `Plant`
2. `Species`
3. `Habitat`
4. `Leaf_Area` (mm²)
5. `Leaf_Thickness` (cm)
6. `Seed_dry_mass` (μg)
7. `Root_radius` (mm)
8. `Leaf_Carbon` (%)
9. `Leaf_Nitrogen` (%)
10. `Leaf_Phosphorus` (%)
11. `Plant_height` (cm)
12. `Leaf_dry_matter` (leaf dry mass per unit leaf fresh mass)
13. `Altitude` (m)
14. `Latitude`

Question 1
---------------------------

Assume that `Plant_height` is normally distributed. Run a linear regression to predict change in `Plant_height` given a change in `Altitude`. What percentage of variation in the dependent variable is explained by the model? Report your answer to **2 or more decimal places**.

Answer 1
--------------------------

{9.65, margin=0.02}

[Correct answer: 9.65, with an absolute margin of 0.02 -- Explanation: To run the linear regression in jamovi, go to the **Analyses** tab and choose **Regression → Linear Regression**. Put `Plant_height` in the **Dependent Variable** box and `Altitude` in the **Covariates** box. Under **Model Fit**, make sure that **R²** is selected. The **Model Fit Measures** table in the results panel is:

| Model | R | R² |
|:---|---:|---:|
| 1 | 0.31065 | 0.09650 |

The R² value of 0.09650 is the *proportion* of the variation in `Plant_height` explained by the regression model. The question asks for a percentage, so multiply this proportion by 100: $0.09650 \times 100 = 9.65\%$. Thus, the model containing `Altitude` explains 9.65% of the observed variation in `Plant_height`. The accepted absolute margin is 0.02 around 9.65.]

Question 2
---------------------------

Using the same linear model predicting `Plant_height` from `Altitude`, what is the slope of the regression line? Report your answer to **3 or more decimal places**.

Answer 2
--------------------------

{-0.0417, margin=0.002}

[Correct answer: -0.0417, with an absolute margin of 0.002 -- Explanation: Use the same regression as in Question 1: in jamovi, choose **Analyses → Regression → Linear Regression**, put `Plant_height` in **Dependent Variable**, and put `Altitude` in **Covariates**. In the results panel, find the **Model Coefficients - Plant_height** table. The slope is the value in the **Estimate** column and the **Altitude** row.

**Model Coefficients - Plant_height**

| Predictor | Estimate | SE | t | p |
|:---|---:|---:|---:|---:|
| Intercept | 18.84517 | 2.26807 | 8.30891 | &lt; .00001 |
| Altitude | -0.04168 | 0.00906 | -4.59870 | &lt; .00001 |

The `Altitude` estimate is **-0.04168**, which is -0.0417 when reported to four decimal places. This is the slope of the fitted line: for each one-metre increase in altitude, predicted `Plant_height` decreases by approximately 0.04168 cm, holding the model unchanged. The accepted absolute margin is 0.002 around -0.0417.]

Question 3
---------------------------

Now run a linear regression with `Latitude` as the independent variable and `Root_radius` as the dependent variable. What can you conclude about the model coefficients?

Answer 3
--------------------------

- [ ] Both the intercept and the slope are significantly different from zero
- [X] The intercept is significantly different from zero, but the slope is not significantly different from zero
- [ ] The intercept is not significantly different from zero, but the slope is significantly different from zero
- [ ] Neither the slope nor the intercept is significantly different from zero

[Correct answer: The intercept is significantly different from zero, but the slope is not significantly different from zero -- Explanation: In jamovi, go to **Analyses → Regression → Linear Regression**. Put `Root_radius` in the **Dependent Variable** box and `Latitude` in the **Covariates** box. The results panel then shows the **Model Coefficients - Root_radius** table:

| Predictor | Estimate | SE | t | p |
|:---|---:|---:|---:|---:|
| Intercept | 0.49498 | 0.03333 | 14.85161 | &lt; .00001 |
| Latitude | 0.00079 | 0.00062 | 1.28691 | 0.19963 |

The p-values in the final column test the null hypothesis that each corresponding coefficient equals zero. For the intercept, p < 0.00001, so p < 0.05 and we reject the null hypothesis that the intercept is zero. For the `Latitude` slope, p = 0.19963, so p > 0.05 and we do **not** reject the null hypothesis that the slope is zero. Therefore, the intercept is significantly different from zero, but the slope is not significantly different from zero. In this simple regression, there is not statistically significant evidence at the 0.05 level that `Root_radius` changes linearly with `Latitude`.]

Question 4
---------------------------

Use the same regression as in Questions 1 and 2, with `Altitude` as the independent variable and `Plant_height` as the dependent variable. Predict `Plant_height` at an altitude of 260 metres. Report your answer to **2 or more decimal places**.

Answer 4
--------------------------

{8.0084, margin=0.02}

[Correct answer: 8.0084, with an absolute margin of 0.02 -- Explanation: Fit the same model in jamovi by selecting **Analyses → Regression → Linear Regression**, putting `Plant_height` in **Dependent Variable**, and putting `Altitude` in **Covariates**. Use the estimates in the **Model Coefficients - Plant_height** table:

| Predictor | Estimate | SE | t | p |
|:---|---:|---:|---:|---:|
| Intercept | 18.84517 | 2.26807 | 8.30891 | &lt; .00001 |
| Altitude | -0.04168 | 0.00906 | -4.59870 | &lt; .00001 |

The table gives the rounded intercept $b_0 = 18.84517$ and slope $b_1 = -0.04168$. The fitted simple-regression equation is $\widehat{Plant\_height} = b_0 + b_1(Altitude)$. Substituting an altitude of $x = 260$ metres gives $\widehat{Plant\_height} = 18.84517 + (-0.04168 \times 260) = 18.84517 - 10.8368 = 8.00837$ cm. This is **8.0084** when rounded to four decimal places. If jamovi or another program calculates directly from the full-precision fitted coefficients rather than the five-decimal table values, the prediction is 8.008837..., or **8.0088** to four decimal places. Both results are within the accepted absolute margin of 0.02 around 8.0084; the small difference comes only from rounding the coefficients before substitution.]

Question 5
---------------------------

Again using the regression of `Plant_height` on `Altitude`, suppose that you hike 10 metres higher. How much change in `Plant_height` would you predict? Report your answer to **2 or more decimal places**.

Answer 5
--------------------------

{-0.4168, margin=0.02}

[Correct answer: -0.4168, with an absolute margin of 0.02 -- Explanation: From the Model Coefficients table in Question 2, the estimated slope for `Altitude` is -0.04168. A regression slope is the predicted change in the dependent variable for a one-unit increase in the independent variable. Here, increasing `Altitude` by 1 metre is associated with a predicted change of -0.04168 cm in `Plant_height`.

For a 10-metre increase, multiply the slope by 10: $\Delta \widehat{Plant\_height} = -0.04168 \times 10 = -0.4168$ cm. The intercept is not needed for a change in prediction because it cancels when the two predicted values are subtracted. The negative sign means that predicted plant height **decreases** by 0.4168 cm at the end of the hike. The accepted absolute margin is 0.02 around -0.4168.]

Question 6
---------------------------

Plot a fitted regression line with `Altitude` as the independent variable and `Leaf_Area` as the dependent variable. For which altitude would you be most uncertain about predicting `Leaf_Area`, and why?

Answer 6
--------------------------

- [ ] 240 m because this would be extrapolating outside the measurement range of the data
- [ ] 250 m because this would be extrapolating outside the measurement range of the data
- [ ] 260 m because this would be extrapolating outside the measurement range of the data
- [X] 280 m because this would be extrapolating outside the measurement range of the data
- [ ] 240 m because this would be interpolating too much within the measurement range of the data
- [ ] 250 m because this would be interpolating too much within the measurement range of the data
- [ ] 260 m because this would be interpolating too much within the measurement range of the data
- [ ] 280 m because this would be interpolating too much within the measurement range of the data

[Correct answer: 280 m because this would be extrapolating outside the measurement range of the data -- Explanation: To inspect the fitted relationship, use a scatterplot with `Altitude` on the x-axis and `Leaf_Area` on the y-axis, and add the linear regression fit. In jamovi, this can be done through **Exploration → Scatterplot** by assigning `Altitude` to **X-Axis**, `Leaf_Area` to **Y-Axis**, and selecting the linear regression line.

The plotted altitudes extend only over roughly 230–270 metres; more exactly, the dataset ranges from 237.805 to 262.475 metres. A prediction at **280 metres** lies above every observed altitude, so it requires **extrapolation** beyond the measurement range of the data. We do not have observations at 280 metres to verify that the fitted linear relationship continues that far, making this the most uncertain prediction among the choices. By contrast, 240, 250, and 260 metres all lie within the observed range, so those predictions are **interpolation**, not extrapolation. Interpolation within the data range is not, by itself, a reason to prefer the options claiming that it creates 'too much' uncertainty.]

Question 7
---------------------------

Now suppose that you want to run a simple linear regression to predict `Leaf_dry_matter` from `Latitude`. Which of the following assumptions would you be violating? **Check all that apply.**

Answer 7
--------------------------

- [ ] The relationship between the independent and dependent variables is linear
- [X] For all values of the independent variable, the variance of the residuals is identical
- [ ] The adjusted coefficient of determination (adjusted R-squared) does not exceed the unadjusted coefficient of determination
- [X] The residuals are normally distributed around the regression line
- [ ] None, because regression assumptions only apply to multiple linear regression, not simple linear regression

[Correct answers: identical residual variance and normally distributed residuals -- Explanation: The regression assumptions to consider include accurate measurement of the independent variable, a linear relationship, constant residual variance (homoscedasticity), and residuals that are normally distributed around the regression line. Accurate measurement cannot be checked from these output tables and must be assumed from the data-collection process. The remaining assumptions can be examined with the fitted model and plots.

First check **residual normality**. In jamovi, go to **Analyses → Regression → Linear Regression**, put `Leaf_dry_matter` in **Dependent Variable** and `Latitude` in **Covariates**, then select **Normality test** under **Assumption Checks**. The output is:

**Normality Test (Shapiro-Wilk)**

| Statistic | p |
|---:|---:|
| 0.97506 | 0.00125 |

The Shapiro–Wilk p-value is 0.00125. Because p < 0.05, reject the null hypothesis of normally distributed residuals. Thus, running this regression would violate the assumption that **the residuals** are normally distributed around the regression line. This assumption concerns the residuals, not a requirement that `Latitude` itself be normally distributed.

Next, use **Exploration → Scatterplot** with `Latitude` on the x-axis and `Leaf_dry_matter` on the y-axis to inspect linearity and the spread around the fitted line. The relationship appears approximately linear, so the linearity assumption is not the problem here. However, the spread of the observations and residuals around the line increases as `Latitude` increases. Therefore, residual variance is not identical for all values of the independent variable: the model violates **homoscedasticity**. Select both constant residual variance and normally distributed residuals as the violated assumptions.

The statement comparing adjusted and unadjusted R² is not a regression assumption, so it should not be selected. Regression assumptions also apply to **simple** linear regression, not only to multiple linear regression, so the final 'None' option is incorrect.]

Question 8
---------------------------

Run a multiple linear regression with `Root_radius` as the dependent variable and `Leaf_Carbon`, `Leaf_Nitrogen`, and `Leaf_Phosphorus` as independent variables. Report the **percentage** of variation in `Root_radius` explained by the model, adjusted for the number of independent variables. Report your answer to **at least 1 decimal place**.

Answer 8
--------------------------

{65.37, margin=0.1}

[Correct answer: 65.37, with an absolute margin of 0.1 -- Explanation: To run the multiple linear regression in jamovi, go to **Analyses → Regression → Linear Regression**. Put `Root_radius` in **Dependent Variable**, and put `Leaf_Carbon`, `Leaf_Nitrogen`, and `Leaf_Phosphorus` together in **Covariates**. Under **Model Fit**, select **Adjusted R²**. The **Model Fit Measures** table is:

| Model | R | R² | Adjusted R² |
|:---|---:|---:|---:|
| 1 | 0.81174 | 0.65893 | 0.65370 |

Adjusted R² modifies the ordinary R² to account for the number of independent variables, avoiding the spurious improvement in model fit that can occur simply by adding predictors. The requested adjusted proportion is therefore **0.65370**, not the unadjusted R² of 0.65893. Convert it to a percentage by multiplying by 100: $0.65370 \times 100 = 65.37\%$. Thus, after adjustment for the number of predictors, the model explains 65.37% of the variation in `Root_radius`. The accepted absolute margin is 0.1 around 65.37.]

Question 9
---------------------------

Using the same multiple regression as in Question 8, which coefficients are significant? **Check all that apply.**

Answer 9
--------------------------

- [X] The intercept
- [X] Leaf_Carbon
- [X] Leaf_Nitrogen
- [X] Leaf_Phosphorus
- [ ] None of the above coefficients are significant

[Correct answers: The intercept, Leaf_Carbon, Leaf_Nitrogen, and Leaf_Phosphorus -- Explanation: Keep the same multiple regression from Question 8 in jamovi, with `Root_radius` as the dependent variable and `Leaf_Carbon`, `Leaf_Nitrogen`, and `Leaf_Phosphorus` as covariates. Examine the p-values in the **Model Coefficients - Root_radius** table:

| Predictor | Estimate | SE | t | p |
|:---|---:|---:|---:|---:|
| Intercept | 0.29303 | 0.01712 | 17.12132 | &lt; .00001 |
| Leaf_Carbon | 0.00608 | 0.00038 | 16.04773 | &lt; .00001 |
| Leaf_Nitrogen | -0.00723 | 0.00129 | -5.62095 | &lt; .00001 |
| Leaf_Phosphorus | -0.01811 | 0.00179 | -10.14467 | &lt; .00001 |

Each p-value tests the null hypothesis that its corresponding coefficient equals zero, conditional on the other terms in this multiple-regression model. Every p-value is less than 0.05, so we reject the null hypothesis for the intercept and for all three predictor coefficients. In other words, the intercept, `Leaf_Carbon`, `Leaf_Nitrogen`, and `Leaf_Phosphorus` coefficients are all statistically significant. Select **all four** of those boxes and do not select 'None of the above coefficients are significant'.]

Question 10
---------------------------

Again using the multiple regression from Question 8, predict `Root_radius` for a Sedum plant with `Leaf_Carbon` = 44%, `Leaf_Nitrogen` = 2%, and `Leaf_Phosphorus` = 1%. Report your answer to **3 or more decimal places**.

Answer 10
--------------------------

{0.528, margin=0.001}

[Correct answer: 0.528, with an absolute margin of 0.001 -- Explanation: Use the estimates from the multiple-regression **Model Coefficients - Root_radius** table. Rounded as displayed in the output, these are an intercept of 0.29303, a `Leaf_Carbon` coefficient of 0.00608, a `Leaf_Nitrogen` coefficient of -0.00723, and a `Leaf_Phosphorus` coefficient of -0.01811. The fitted prediction equation is therefore:

$\widehat{Root\_radius} = 0.29303 + (0.00608 \times Leaf\_Carbon) + (-0.00723 \times Leaf\_Nitrogen) + (-0.01811 \times Leaf\_Phosphorus)$.

Substitute the three values from the question, using 44, 2, and 1 because the predictor measurements are expressed in percentage units:

$\widehat{Root\_radius} = 0.29303 + (0.00608 \times 44) + (-0.00723 \times 2) + (-0.01811 \times 1)$.

Apply the order of operations by multiplying each predictor by its coefficient before adding: $\widehat{Root\_radius} = 0.29303 + 0.26752 - 0.01446 - 0.01811 = 0.52798$ mm. Rounded to three decimal places, this is **0.528**.

Using the full-precision coefficients instead of the rounded table values gives 0.528016..., which also rounds to **0.528**. The tiny difference between 0.52798 and 0.528016 is caused by coefficient rounding. The accepted absolute margin is 0.001 around 0.528.]
