# Methodology

This document explains the signal processing and classification chain used
by VibraDiag, with the equations and the engineering reasoning behind each
step.

## 1. Bearing fault frequencies

A rolling-element bearing has four characteristic frequencies that depend
on the bearing geometry and the shaft rotational speed:

```
fr   = N / 60                                     (shaft frequency, Hz)
BPFO = (n / 2) * fr * (1 - (d/D) cos θ)           (outer race)
BPFI = (n / 2) * fr * (1 + (d/D) cos θ)           (inner race)
BSF  = (D / 2d) * fr * (1 - (d/D)^2 cos^2 θ)      (ball spin)
FTF  = (fr / 2) * (1 - (d/D) cos θ)               (cage / fundamental train)
```

where `n` is the number of rolling elements, `d` the ball diameter,
`D` the pitch diameter, and `θ` the contact angle. When a localised defect
on a race meets a rolling element, an impulse is produced. The repetition
rate of those impulses equals the corresponding characteristic frequency.

## 2. Why time-domain features alone are not enough

Classical scalar features such as RMS, peak, crest factor, and kurtosis
are sensitive to impulsive content and do rise as a fault grows. However:

- They tell you *that* there is a fault but not *which* component failed.
- Heavy background noise can mask early stage faults.
- Operating speed and load shift the values around.

So time-domain features are useful screening indicators but the diagnosis
itself needs frequency information.

## 3. Why a plain FFT is also not enough

The fault impulses are extremely short, so they have a wide bandwidth.
Most of their energy ends up at the *structural resonance* of the bearing
housing — typically 2–5 kHz — not at the fault frequency itself. A plain
FFT of the raw signal shows a big bump at the resonance and very little at
BPFO/BPFI/BSF.

## 4. Envelope analysis (the textbook trick)

Bearing impulses *modulate* the high-frequency carrier. We undo the
modulation in three steps:

1. **Bandpass filter** the signal around the resonance band (2–4 kHz in
   VibraDiag) to throw away everything except the fault-induced ringing.
2. **Hilbert transform** — compute the analytic signal
   `xa(t) = x(t) + j H{x(t)}` and take its absolute value to obtain the
   envelope `e(t) = |xa(t)|`.
3. **FFT of the envelope** — peaks of the envelope spectrum now appear at
   the fault frequencies (and their harmonics), because that is the rate
   at which the carrier was being modulated.

The peak at BPFO uniquely indicates an outer race fault, the peak at BPFI
indicates an inner race fault, and the peak at 2·BSF indicates a ball
fault. This is the standard method described in Randall & Antoni (2011).

## 5. Rule-based decision

VibraDiag's rule-based classifier:

1. Computes the envelope spectrum.
2. For each candidate fault, finds the peak amplitude within ±5% of the
   characteristic frequency.
3. Divides that peak by the median of the spectrum (the noise floor) to
   obtain a dimensionless **diagnostic ratio**.
4. If the largest ratio exceeds a threshold (default 200), labels the
   bearing with the corresponding fault. Otherwise the bearing is reported
   as healthy.

The threshold value is calibrated against the synthetic dataset and is the
single most important hyper-parameter. Tighter thresholds increase
specificity (fewer false alarms) at the cost of sensitivity (missing
incipient faults).

## 6. Machine-learning alternative

The same envelope-spectrum peaks plus the time-domain features are
combined into a 10-dimensional vector and used to train a k-NN classifier.
The two approaches are complementary:

| Aspect              | Rule-based                | k-NN                  |
|---------------------|---------------------------|-----------------------|
| Interpretability    | High — each step is named | Low — black box       |
| Needs training data | No                        | Yes                   |
| Generalises across speeds | Yes (frequencies tracked)   | Only if trained for it |
| Handles unknown fault types | No  | Sometimes |
| Detection of incipient faults | Threshold-limited | Often better |

In practice, production systems run *both* and raise an alert when they
disagree.

## 7. Validation

The unit tests verify:

- A healthy synthetic signal is approximately Gaussian (kurtosis < 4).
- A faulty synthetic signal is impulsive (kurtosis > 4).
- The envelope spectrum of a 200 Hz carrier modulated at 30 Hz peaks at
  30 Hz (sanity check on the Hilbert transform pipeline).
- The rule-based classifier returns the correct label for healthy, outer
  and inner-race signals.
- The k-NN classifier separates two well-defined Gaussian clusters.

The integration test is `demo_trainAndEvaluate.m`, which generates 100
samples (25 per class) and reports a confusion matrix.
