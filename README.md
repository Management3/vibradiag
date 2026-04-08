# VibraDiag

**A MATLAB toolbox for predictive maintenance via vibration analysis.**

VibraDiag detects and classifies bearing faults from vibration signals using
the same signal-processing pipeline that production condition monitoring
tools use. It generates realistic synthetic vibration data, extracts
diagnostic features in both the time and frequency domains, and classifies
the bearing condition using either an interpretable rule based diagnostic
or a k Nearest neighbours machine learning model.

It is intentionally self-contained — no proprietary toolboxes are required
beyond base MATLAB and Signal Processing Toolbox (`hilbert`, `fft`).

---

## Why this project

I previously worked as a SCADA Engineer at Adamus Resources Limited and as
an Automation Engineer at Golden Star Resources Ltd. Mining operations live
and die by the uptime of their rotating equipment — pumps, mills, conveyors.
Vibration-based predictive maintenance is the discipline that keeps that
equipment alive. VibraDiag is a compact, fully working implementation of
the textbook bearing diagnostics pipeline so I can reason about it
end-to-end and demonstrate the underlying signal processing.

---

## Features

- **Synthetic signal generator** — produces realistic vibration data for a
  healthy bearing and three distinct fault types (outer race, inner race,
  ball / rolling element). Each fault is modelled as an impulse train at
  the correct characteristic frequency, exciting a structural resonance
  with exponential decay, plus baseline noise and shaft tones.
- **Bearing fault frequency calculator** — computes BPFO, BPFI, BSF and FTF
  for any bearing geometry, defaulting to the SKF 6205 used in the
  Case Western Reserve University benchmark dataset.
- **Time-domain features** — RMS, peak, crest factor, kurtosis, skewness,
  shape factor, impulse factor. Implemented from scratch so the toolbox
  dependency is zero.
- **Envelope spectrum analysis** — bandpass filter around the structural
  resonance, Hilbert demodulation, FFT of the envelope. This is the
  textbook method for extracting fault frequencies buried inside a high
  frequency carrier.
- **Rule-based classifier** — compares envelope-spectrum peaks at the
  characteristic frequencies against a noise floor and labels the bearing
  as healthy, outer, inner, or ball.
- **k-NN classifier** — pure-MATLAB k-Nearest-Neighbours implementation
  trained on a 10-dimensional feature vector. Demo script generates a
  100-sample dataset and reports accuracy and a confusion matrix.
- **Diagnostic plot** — 4-panel figure showing time series, FFT, envelope
  spectrum (with characteristic frequencies marked), and feature bar chart.
- **Unit tests** — `matlab.unittest`-based test suite covering signal
  generation, features, envelope detection, and both classifiers.

---

## Quick start

```matlab
>> startup            % adds src/, tests/, scripts/ to the path
>> demo_compareSignals       % side-by-side healthy vs three fault types
>> demo_fullPipeline         % end-to-end diagnosis of one signal
>> demo_trainAndEvaluate     % train and evaluate the k-NN classifier
>> runTests                  % run the unit test suite
```

Tested on MATLAB R2022b and later. Signal Processing Toolbox is required
for `hilbert`. No other toolboxes are needed.

---

## Pipeline

```
   raw vibration signal
            |
            v
   +------------------+
   | timeDomainFeats  |--> RMS, kurtosis, crest factor, ...
   +------------------+
            |
            v
   +------------------+      bandpass 2-4 kHz
   | envelopeSpectrum |--->  Hilbert demodulation
   +------------------+      FFT of envelope
            |
            v
   +------------------+
   | extractFeatureVec|--> 10-dim feature vector
   +------------------+
            |
            +------> ruleBasedClassify  --> {healthy, outer, inner, ball}
            |
            +------> trainKNNClassifier --> {healthy, outer, inner, ball}
```

The signal-processing chain follows Randall & Antoni's tutorial paper
("Rolling element bearing diagnostics — A tutorial", *Mechanical Systems
and Signal Processing*, 25(2), 2011). See `docs/methodology.md` for the
mathematical detail.

---

## Project layout

```
vibradiag/
├── README.md
├── startup.m                    add paths
├── runTests.m                   run the test suite
├── src/
│   ├── bearingFrequencies.m     BPFO, BPFI, BSF, FTF
│   ├── generateHealthySignal.m  synthetic healthy bearing
│   ├── generateFaultSignal.m    synthetic faulty bearing
│   ├── timeDomainFeatures.m     statistical features
│   ├── envelopeSpectrum.m       Hilbert demod + FFT
│   ├── extractFeatureVector.m   10-dim feature vector
│   ├── ruleBasedClassify.m      expert-system diagnostic
│   ├── trainKNNClassifier.m     pure-MATLAB k-NN
│   └── plotDiagnostics.m        4-panel diagnostic figure
├── scripts/
│   ├── demo_compareSignals.m
│   ├── demo_fullPipeline.m
│   └── demo_trainAndEvaluate.m
├── tests/
│   ├── testSignalGeneration.m
│   ├── testFeatures.m
│   └── testClassifier.m
└── docs/
    ├── methodology.md
    └── references.md
```

---

## Using real CWRU data

The synthetic generator is calibrated against the **Case Western Reserve
University Bearing Data Center** benchmark. To run VibraDiag on real data,
download a `.mat` file from <https://engineering.case.edu/bearingdatacenter>,
load it, and call the same pipeline:

```matlab
data = load('97.mat');                  % a CWRU file
x  = data.X097_DE_time;                 % drive-end accelerometer
fs = 12000;                             % CWRU sample rate
rpm = 1772;                             % shaft speed for that file
result = ruleBasedClassify(x, fs, rpm);
plotDiagnostics(x, fs, rpm, 'CWRU file 97');
```

No code changes are needed.

---

## What I would add next

- **Order tracking** — resample the signal to a constant angle increment
  so the diagnosis is robust under variable shaft speed.
- **Spectral kurtosis / kurtogram** — automatically choose the optimal
  resonance band instead of hard-coding 2–4 kHz.
- **Convolutional neural network** — train on raw spectrograms rather than
  hand-crafted features, for comparison against the classical pipeline.
- **Real-time mode** — stream readings from VibraDiag's sister project
  PySCADA-Lite over HTTP and run the classifier on a sliding window.
- **Remaining-useful-life estimation** — fit a degradation model to a
  history of feature trends.

---

## Author

**Mensah Ishmael Epaha** — Software Development student at Saxion
University of Applied Sciences. Background in Computer Engineering and
industrial automation (SCADA / PLC, MATLAB-certified).
GitHub: <https://github.com/Management3>
