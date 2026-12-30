Quiz 9 – Simple and Multiple Linear Regression (Week 10 Material)
=========================

This quiz focuses on the Week 10 lab material. Use the [Sedum_traits.csv](https://bradduthie.github.io/stats_teaching/Quiz9/Sedum_traits.csv) dataset. It contains trait measurements from *S. acre*, *S. album*, and *S. sexangulare* in the UK.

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

[Correct answer: 9.65, with an absolute margin of 0.02 -- Explanation: In Jamovi's Linear Regression, put `Plant_height` in Dependent Variable and `Altitude` in Covariates, then request R² under Model Fit. The output gives R² = 0.09650. Convert this proportion to a percentage: $0.09650 \times 100 = 9.65\%$.]

Question 2
---------------------------

Using the same linear model predicting `Plant_height` from `Altitude`, what is the slope of the regression line? Report your answer to **3 or more decimal places**.

Answer 2
--------------------------

{-0.0417, margin=0.002}

[Correct answer: -0.0417, with an absolute margin of 0.002 -- Explanation: Read the `Altitude` row in the Model Coefficients table. The slope estimate is −0.04168, meaning that predicted `Plant_height` decreases by about 0.04168 cm for every one-metre increase in altitude.]

Question 3
---------------------------

Now run a linear regression with `Latitude` as the independent variable and `Root_radius` as the dependent variable. What can you conclude about the model coefficients?

Answer 3
--------------------------

- [ ] Both the intercept and the slope are significantly different from zero
- [X] The intercept is significantly different from zero, but the slope is not significantly different from zero
- [ ] The intercept is not significantly different from zero, but the slope is significantly different from zero
- [ ] Neither the slope nor the intercept is significantly different from zero

[Correct answer: The intercept is significantly different from zero, but the slope is not significantly different from zero -- Explanation: For `Root_radius` regressed on `Latitude`, the intercept is 0.49498 with p < 0.00001, while the `Latitude` slope is 0.00079 with p = 0.19963. Reject a zero intercept, but do not reject a zero slope because the slope's p-value exceeds 0.05.]

Question 4
---------------------------

Use the same regression as in Questions 1 and 2, with `Altitude` as the independent variable and `Plant_height` as the dependent variable. Predict `Plant_height` at an altitude of 260 metres. Report your answer to **2 or more decimal places**.

Answer 4
--------------------------

{8.0084, margin=0.02}

[Correct answer: 8.0084, with an absolute margin of 0.02 -- Explanation: Using the rounded coefficients from the Canvas output, $\widehat{Plant\_height} = 18.84517 - 0.04168(260) = 8.00837$, which rounds to 8.0084. A prediction from the full-precision fitted coefficients is 8.0088 and is also well within the accepted margin.]

Question 5
---------------------------

Again using the regression of `Plant_height` on `Altitude`, suppose that you hike 10 metres higher. How much change in `Plant_height` would you predict? Report your answer to **2 or more decimal places**.

Answer 5
--------------------------

{-0.4168, margin=0.02}

[Correct answer: -0.4168, with an absolute margin of 0.02 -- Explanation: The slope gives the predicted change for a one-metre increase. For ten metres, multiply it by ten: $-0.04168 \times 10 = -0.4168$ cm. The negative sign means that predicted plant height decreases.]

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

[Correct answer: 280 m because this would be extrapolating outside the measurement range of the data -- Explanation: The observed altitudes run from approximately 238 to 262 metres. Of the choices, 280 m is outside that measurement range, so prediction there requires extrapolation and is most uncertain. The other values lie within the observed range and involve interpolation.]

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

[Correct answers: identical residual variance and normally distributed residuals -- Explanation: The residual Shapiro–Wilk test gives p = 0.00125, so reject normally distributed residuals. A scatterplot also shows that residual variance increases with `Latitude`, violating homoscedasticity. The relationship appears approximately linear. The relationship between adjusted and unadjusted R² is not a regression assumption, and regression assumptions apply to simple as well as multiple regression. The fourth option corrects the Canvas PDF's erroneous reference to normality of the independent variable; the assumption concerns the residuals.]

Question 8
---------------------------

Run a multiple linear regression with `Root_radius` as the dependent variable and `Leaf_Carbon`, `Leaf_Nitrogen`, and `Leaf_Phosphorus` as independent variables. Report the **percentage** of variation in `Root_radius` explained by the model, adjusted for the number of independent variables. Report your answer to **at least 1 decimal place**.

Answer 8
--------------------------

{65.37, margin=0.1}

[Correct answer: 65.37, with an absolute margin of 0.1 -- Explanation: Request Adjusted R² under Model Fit. The model gives adjusted R² = 0.65370, so the adjusted percentage of variation explained is $0.65370 \times 100 = 65.37\%$. Do not use the unadjusted R² = 0.65893.]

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

[Correct answers: The intercept, Leaf_Carbon, Leaf_Nitrogen, and Leaf_Phosphorus -- Explanation: In the Model Coefficients table for `Root_radius`, every term has p < 0.05: the intercept, `Leaf_Carbon`, `Leaf_Nitrogen`, and `Leaf_Phosphorus`. Select all four coefficients and not 'None of the above'.]

Question 10
---------------------------

Again using the multiple regression from Question 8, predict `Root_radius` for a Sedum plant with `Leaf_Carbon` = 44%, `Leaf_Nitrogen` = 2%, and `Leaf_Phosphorus` = 1%. Report your answer to **3 or more decimal places**.

Answer 10
--------------------------

{0.528, margin=0.001}

[Correct answer: 0.528, with an absolute margin of 0.001 -- Explanation: Substitute `Leaf_Carbon` = 44, `Leaf_Nitrogen` = 2, and `Leaf_Phosphorus` = 1 into the fitted multiple-regression equation, multiplying each value by its coefficient before adding the intercept. The full-precision prediction is 0.528016, which rounds to 0.528.]
