# References

## Primary

1. **Randall, R. B., & Antoni, J.** (2011). Rolling element bearing
   diagnostics — A tutorial. *Mechanical Systems and Signal Processing*,
   25(2), 485–520.
   The canonical tutorial. Section 3 covers envelope analysis exactly as
   implemented in VibraDiag.

2. **Lei, Y., Li, N., Guo, L., Li, N., Yan, T., & Lin, J.** (2018).
   Machinery health prognostics: A systematic review from data acquisition
   to RUL prediction. *Mechanical Systems and Signal Processing*, 104,
   799–834.
   Covers the full pipeline including the time-domain features used here.

## Datasets

3. **Case Western Reserve University Bearing Data Center.**
   <https://engineering.case.edu/bearingdatacenter>
   The de-facto benchmark dataset for bearing fault detection. The default
   bearing geometry in `bearingFrequencies.m` is the SKF 6205 used by CWRU.

## Background

4. **Antoni, J.** (2007). Fast computation of the kurtogram for the
   detection of transient faults. *Mechanical Systems and Signal
   Processing*, 21(1), 108–124.
   The kurtogram is the standard way to choose the bandpass band
   automatically. VibraDiag hardcodes 2–4 kHz; adding the kurtogram is
   listed in "What I would add next".

5. **Smith, W. A., & Randall, R. B.** (2015). Rolling element bearing
   diagnostics using the Case Western Reserve University data: A
   benchmark study. *Mechanical Systems and Signal Processing*, 64–65,
   100–131.
   Critically evaluates the CWRU dataset and gives expected diagnostic
   ratios for the methods that VibraDiag implements.
