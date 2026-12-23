# Zero-forcing receivers in spatial multiplexing MIMO

How much does a second pair of receive antennas help when two independent BPSK streams share a Rayleigh fading channel? At 10 dB, the [WMC report](WMC_Report.pdf) records a BER of 0.0232 for 2×2 and 0.000127 for 2×4. That is about **183 times fewer bit errors** at the same number of transmitted bits.

![Simulated and theoretical BER for two and four receive antennas](report_mimo_zf_comparison.png)

## Run in MATLAB

Download and extract the repository. Open the extracted folder as the MATLAB Current Folder. Save any open figures and workspace variables first. Each script clears the workspace, closes figures and sets the random seed to 1. Run these commands separately in the Command Window.

| Command | Experiment | Saved output |
| --- | --- | --- |
| [mimo_zf_ber](mimo_zf_ber.m) | 2×2 baseline, 400,000 bits per point, 0 to 30 dB in 5 dB steps | mimo_zf_ber.png |
| [mimo_zf_comparison](mimo_zf_comparison.m) | 2×2 versus 2×4, one million bits per point, 0 to 12 dB in 2 dB steps | mimo_zf_comparison.png, mimo_zf_comparison_results.csv and mimo_zf_improvement_results.csv |

The first script also displays the signal stages for 20 symbol intervals at 10 dB. Keep 10 dB in its sweep if you edit the parameters. The second script includes local functions. Run the entire file. Repeated runs overwrite the generated outputs.

## Reproduce the report

The two MATLAB files are the original EX_1 and EX_2 scripts renamed to match the report. The [LaTeX source](WMC_Report.tex) uses the scripts and four PNGs extracted from the supplied PDF. Keep them together and compile twice with pdfLaTeX in a separate working copy. The report_ prefix protects the reference plots when MATLAB saves new results.

## Project team

Assir Thota, Ayush Vaibhav Gond, Shreya Mohanty and Srijan Gupta  
Wireless and Mobile Communication, Gati Shakti Vishwavidyalaya  
Faculty guide — Dr. Kiran Gunde
