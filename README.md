# How receive diversity changes MIMO error rates

`MATLAB` · `Wireless communication` · `BPSK` · `Rayleigh fading`

Two antennas transmit independent bit streams at the same time. Can a zero-forcing receiver separate them more reliably with four receive antennas instead of two?

At **10 dB**, the four-antenna receiver recorded **127 errors in one million bits**. The two-antenna receiver had a bit error rate of 0.0232 in the same comparison. The reported BER ratio was **182.6×**.

![Simulated and theoretical bit error rates for two and four receive antennas](report_mimo_zf_comparison.png)

[Project report](WMC_Report.pdf) · [Baseline curve](report_mimo_zf_ber.png) · [Channel diagram](report_mimo_channel_matrix.png) · [Signal timeline](report_mimo_signal_timeline.png)

## Read the results

| Eb/N₀ | Simulated BER, 2×2 | Simulated BER, 2×4 | Errors in 2×4 | BER ratio |
| ---: | ---: | ---: | ---: | ---: |
| 0 dB | 0.1464 | 0.02511 | 25,109 | 5.8× |
| 6 dB | 0.0526 | 0.001384 | 1,384 | 38.0× |
| 10 dB | 0.0232 | 0.000127 | 127 | 182.6× |
| 12 dB | 0.0151 | 0.000034 | 34 | 445.1× |

Source — Table 7.2 of the report. The table retains the reported ratios and display rounding. At 12 dB only 34 errors contribute to the four-antenna estimate, so that point is more sensitive to random variation.

## Receiver model

For received samples $y=Hx+n$, the zero-forcing estimate for a full-column-rank channel is

$$
\hat{x}=(H^{H}H)^{-1}H^{H}y.
$$

The receiver decides each BPSK bit from the sign of the real part of the estimate. When the channel columns are nearly aligned, the inverse can amplify noise. Independent receive paths help separate the streams. Under the independent Rayleigh model the diversity order $N_r-N_t+1$ rises from 1 to 3.

## Reproduce in MATLAB

Extract the repository and open its root as the MATLAB Current Folder. Save your work first. Both scripts clear variables, close figures and set random seed 1. Run one complete script at a time in the Command Window.

| Command and source | Experiment | Files written |
| --- | --- | --- |
| [mimo_zf_comparison](mimo_zf_comparison.m) | 2×2 and 2×4, 0–12 dB in 2 dB steps, one million bits per point | `mimo_zf_comparison.png`, `mimo_zf_comparison_results.csv`, `mimo_zf_improvement_results.csv` |
| [mimo_zf_ber](mimo_zf_ber.m) | 2×2, 0–30 dB in 5 dB steps, 400,000 bits per point | `mimo_zf_ber.png` and transmitter and receiver figures |

Use desktop MATLAB with support for local script functions, `sgtitle` and `yline`. The scripts use base MATLAB. Keep 10 dB in the baseline sweep for the 20-symbol snapshot. Repeated runs overwrite generated files.

## Scope and next experiment

The model assumes channel knowledge at the receiver. The plots describe simulated links. A useful next experiment would compare zero-forcing and MMSE detection under channel estimation error.

## Report and credits

[LaTeX source](WMC_Report.tex) uses the two scripts and four `report_*.png` figures in this folder. Compile twice with pdfLaTeX in a working copy. The prefix keeps original figures separate from generated plots. The scripts correspond to EX_1 and EX_2.

Assir Thota, Ayush Vaibhav Gond, Shreya Mohanty and Srijan Gupta  
Wireless and Mobile Communication · Gati Shakti Vishwavidyalaya · Dr. Kiran Gunde
