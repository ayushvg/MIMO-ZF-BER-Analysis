
% ==============================================================
% BER Performance Analysis of Zero-Forcing (ZF) Receiver
% 2x2 Spatial Multiplexing MIMO with BPSK
% Channel: Rayleigh Fading + AWGN
% Toolbox-independent MATLAB implementation
% ==============================================================

clear;
clc;
close all;

rng(1);  % Reproducible random results

%% 1. Simulation Parameters

Nt = 2;                  % Number of transmit antennas
Nr = 2;                  % Number of receive antennas

numSymbols = 2e5;        % Symbols sent by EACH transmit antenna

EbN0dB = 0:5:30;         % Eb/N0 values in dB
numSNR = length(EbN0dB);

BER_ZF = zeros(1, numSNR);

totalBits = Nt * numSymbols;

fprintf('2x2 MIMO Zero-Forcing BER Simulation\n');
fprintf('Total bits per SNR point: %d\n\n', totalBits);

%% 2. Generate Random Bits

% Each row represents one transmit antenna.
% Bit 0 is mapped to +1 and bit 1 is mapped to -1.

bits = randi([0 1], Nt, numSymbols);

%% 3. BPSK Modulation

x = 1 - 2 * bits;

% x(1,:) : symbols transmitted by antenna 1
% x(2,:) : symbols transmitted by antenna 2

%% 4. Generate Rayleigh Fading Channel

% Independent complex Gaussian channel coefficients.
% Each coefficient has E[abs(h)^2] = 1.

h11 = (randn(1,numSymbols) + 1i*randn(1,numSymbols)) / sqrt(2);
h12 = (randn(1,numSymbols) + 1i*randn(1,numSymbols)) / sqrt(2);

h21 = (randn(1,numSymbols) + 1i*randn(1,numSymbols)) / sqrt(2);
h22 = (randn(1,numSymbols) + 1i*randn(1,numSymbols)) / sqrt(2);

% For each symbol interval, the channel matrix is:
%
% H = [h11  h12;
%      h21  h22];

% Determinant of each 2x2 channel matrix
detH = h11 .* h22 - h12 .* h21;

%% 5. Simulate Each Eb/N0 Value

for k = 1:numSNR

    % Convert Eb/N0 from dB to linear scale
    gamma = 10^(EbN0dB(k)/10);

    % Unit bit energy, so N0 = Eb/gamma = 1/gamma
    N0 = 1/gamma;

    %% 5a. Generate Complex AWGN

    % Each complex noise sample has E[abs(n)^2] = N0.
    % Its real and imaginary components each have variance N0/2.

    n1 = sqrt(N0/2) * ...
        (randn(1,numSymbols) + 1i*randn(1,numSymbols));

    n2 = sqrt(N0/2) * ...
        (randn(1,numSymbols) + 1i*randn(1,numSymbols));

    %% 5b. MIMO Channel Transmission

    % y = H*x + n

    y1 = h11 .* x(1,:) + h12 .* x(2,:) + n1;
    y2 = h21 .* x(1,:) + h22 .* x(2,:) + n2;

    %% 5c. Zero-Forcing Detection

    % For a nonsingular 2x2 channel:
    % x_hat = inv(H)*y
    %
    % We implement the 2x2 inverse explicitly to process
    % all symbol intervals simultaneously.

    xHat1 = (h22 .* y1 - h12 .* y2) ./ detH;

    xHat2 = (-h21 .* y1 + h11 .* y2) ./ detH;

    %% 5d. BPSK Demodulation

    % Positive real part -> bit 0
    % Negative real part -> bit 1

    bitsHat = false(Nt, numSymbols);

    bitsHat(1,:) = real(xHat1) < 0;
    bitsHat(2,:) = real(xHat2) < 0;

    % Save the signal-processing data at 10 dB for visualization
    if EbN0dB(k) == 10
        y1_10dB = y1;
        y2_10dB = y2;

        xHat1_10dB = xHat1;
        xHat2_10dB = xHat2;

        bitsHat_10dB = bitsHat;
    end

    %% 5e. Calculate Bit Error Rate

    numErrors = sum(bitsHat(:) ~= bits(:));

    BER_ZF(k) = numErrors / totalBits;

    fprintf('Eb/N0 = %2d dB | Errors = %6d | BER = %.6e\n', ...
        EbN0dB(k), numErrors, BER_ZF(k));

end

%% 6. Theoretical Reference Curve

% For this 2x2 i.i.d. Rayleigh fading model with BPSK and
% ideal ZF detection, the theoretical average BER is:
%
% BER = 0.5 * (1 - sqrt(gamma/(1+gamma)))

gammaVec = 10.^(EbN0dB/10);

BER_theory = 0.5 * ...
    (1 - sqrt(gammaVec ./ (1 + gammaVec)));

%% 7. Plot BER vs Eb/N0

figure;

semilogy(EbN0dB, BER_ZF, 'bo-', ...
    'LineWidth', 1.5, 'MarkerSize', 7);

hold on;

semilogy(EbN0dB, BER_theory, 'r--', ...
    'LineWidth', 1.5);

grid on;

xlabel('E_b/N_0 (dB)');
ylabel('Bit Error Rate (BER)');

title('BER Performance of 2x2 MIMO with ZF Receiver');

legend('Simulated ZF BER', 'Theoretical ZF BER', ...
    'Location', 'southwest');

% Save the plot for the project report
saveas(gcf, 'mimo_zf_ber.png');

%% 8. Display Results Table

Results = table(EbN0dB(:), BER_ZF(:), BER_theory(:), ...
    'VariableNames', {'EbN0_dB', 'Simulated_BER', 'Theoretical_BER'});

disp(Results);



%% 9. Window 1: Transmitted Bits and BPSK

Nshow = 20;
t = 1:Nshow;

figure('Name', 'TX Bits and BPSK', ...
    'Color', 'w', ...
    'Position', [150 150 1000 600]);

% TX1 bits
subplot(4,1,1);
stairs(t, bits(1,t), 'b', 'LineWidth', 2);
ylabel('TX1 Bits');
ylim([-0.2 1.2]);
yticks([0 1]);
title('Transmitted Bits and BPSK Symbols');
grid on;

% TX1 BPSK symbols
subplot(4,1,2);
stairs(t, x(1,t), 'b', 'LineWidth', 2);
ylabel('TX1 BPSK');
ylim([-1.3 1.3]);
yticks([-1 1]);
grid on;

% TX2 bits
subplot(4,1,3);
stairs(t, bits(2,t), 'r', 'LineWidth', 2);
ylabel('TX2 Bits');
ylim([-0.2 1.2]);
yticks([0 1]);
grid on;

% TX2 BPSK symbols
subplot(4,1,4);
stairs(t, x(2,t), 'r', 'LineWidth', 2);
ylabel('TX2 BPSK');
ylim([-1.3 1.3]);
yticks([-1 1]);
xlabel('Symbol Interval');
grid on;

sgtitle('Window 1: Transmitter');

%% 10. Window 2: Received Signals and ZF Output

figure('Name', 'Receiver and ZF', ...
    'Color', 'w', ...
    'Position', [180 100 1000 750]);

% RX1: received mixture
subplot(4,1,1);
plot(t, real(y1_10dB(t)), 'b-o', 'LineWidth', 1.3);
ylabel('RX1');
title('Received Signals and Zero-Forcing Output');
grid on;

% RX2: received mixture
subplot(4,1,2);
plot(t, real(y2_10dB(t)), 'r-o', 'LineWidth', 1.3);
ylabel('RX2');
grid on;

% ZF1: estimated symbols for TX1
subplot(4,1,3);
stairs(t, real(xHat1_10dB(t)), 'b', 'LineWidth', 1.5);
hold on;
yline(0, 'k--');
ylabel('ZF1');
legend('Estimated TX1', 'Decision threshold', ...
    'Location', 'best');
grid on;

% ZF2: estimated symbols for TX2
subplot(4,1,4);
stairs(t, real(xHat2_10dB(t)), 'r', 'LineWidth', 1.5);
hold on;
yline(0, 'k--');
ylabel('ZF2');
xlabel('Symbol Interval');
legend('Estimated TX2', 'Decision threshold', ...
    'Location', 'best');
grid on;

sgtitle('Window 2: Receiver');
