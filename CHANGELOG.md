# Changelog

## To do:
- 

## 2026-12-29
- Add MeBoot for maximum entropy bootstrap samples of a time series.

## 2026-10-10
- Add a mean absolute deviation function. 

## 2026-09-27
- Improved the calculation of quantiles for the Gaussian and Lognormal 
  distribution to use exact formula and not bisection.

## 2026-09-26
- Add a quadraticSolution() function 
- Start a GammaDistribution implementation.  Not finished. 

## Release 2026-09-13
- Fix bug in lognormal_distribution MLE for sigma.  Wow. 
- Add LinearInterpolator.fromSlope constructor. 

## Release 2026-09-12
- Add a multivariate gaussian distribution implementation
- A few small fixes

## Release 2026-09-06
- Remove dependency on package tuple

## Release 2024-09-30
- Clean some lints

## Release 2024-03-08
- Add an assert in bisectionSolver to check that the function changes signs at the range end

## Release 2023-11-17
- Add a cumProd function

## Release 2023-11-13
- Fix multi-linear interpolator bug

## Release 2023-11-12
- Bump up dependencies, fixed some lints

## Release 2023-09-15
- Get rid of all the warnings
- Separate some of the code from LinearModelSummary to be available outside the toString() method

## Release 2023-06-14
- Added indexOfMin, indexOfMax to Iterable<num> extensions.  

## Release 2023-05-29
- Bump the sdk upper limit to 4.0.0

## Release 2023-05-10
- Implement moving mean and variance in one pass. 

## Release 2022-11-07
- Restrict Interval class to be only extending numerical values.  Add a 
fromJson static method and a toJson method.
- Modify MultiLinearInterpolator to work with +/-Infinity on the x axis.
Show and example of discontinuous function. 

## Release 2022-09-14
- Provide MultiLinearInterpolator and deprecate LinearInterpolator.

## 2.0.2 (released on 2021-12-26)
- Require Dart 2.14, add lints, remove more hash dependency

## 2.0.1 (released on 2021-03-07)
- Null safety version, with package table

## 2.0.0 (released on 2021-03-06)
- Null safety version, without package table 

## 1.1.0 (released on 2021-03-05)
- Last version before null safety 


## 1.0.1 (released on 2018-09-01)

- Added loess and quadratic interpolators.  

## 1.0.0 (released on 2018-08-30)

- Make the package Dart 2 compatible