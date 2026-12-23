
% ==============================================================
% Experiment 2: ZF BER Performance Comparison
% 2x2 MIMO vs 2x4 MIMO
% BPSK + Rayleigh Fading + AWGN
% Toolbox-independent MATLAB implementation
% ==============================================================

clear;
clc;
close all;

rng(1);  % Reproducible simulation

%% 1. Simulation Parameters

Nt = 2;                 % Number of transmit antennas
numSymbols = 5e5;       % Symbols per transmit antenna

EbN0dB = 0:2:12;        % SNR range in dB
numSNR = length(EbN0dB);

% Generate two independent data streams
bits = randi([0 1], Nt, numSymbols);

% BPSK modulation: bit 0 -> +1, bit 1 -> -1
x = 1 - 2 * bits;

totalBits = Nt * numSymbols;

%% 2. Simulate the 2x2 MIMO System

fprintf('Running 2x2 MIMO ZF simulation...\n');

[BER22, errors22] = simulateZF(2, x, bits, EbN0dB);

%% 3. Simulate the 2x4 MIMO System

fprintf('\nRunning 2x4 MIMO ZF simulation...\n');

[BER24, errors24] = simulateZF(4, x, bits, EbN0dB);

%% 4. Calculate Theoretical BER

BERtheory22 = theoreticalZF_BPSK(2, Nt, EbN0dB);
BERtheory24 = theoreticalZF_BPSK(4, Nt, EbN0dB);

%% 5. Plot BER Comparison

figure('Color', 'w', ...
       'Name', 'ZF BER Comparison', ...
       'Position', [200 150 900 600]);

semilogy(EbN0dB, BER22, 'bo-', ...
    'LineWidth', 1.7, 'MarkerSize', 7);
hold on;

semilogy(EbN0dB, BERtheory22, 'b--', ...
    'LineWidth', 1.7);

semilogy(EbN0dB, BER24, 'rs-', ...
    'LineWidth', 1.7, 'MarkerSize', 7);

semilogy(EbN0dB, BERtheory24, 'r--', ...
    'LineWidth', 1.7);

grid on;
xlabel('E_b/N_0 per transmitted bit (dB)');
ylabel('Bit Error Rate (BER)');

title('ZF Receiver: 2x2 vs 2x4 Spatial Multiplexing MIMO');

legend('2x2 Simulated', ...
       '2x2 Theoretical', ...
       '2x4 Simulated', ...
       '2x4 Theoretical', ...
       'Location', 'southwest');

% Improve readability when exporting the graph
ax = gca;
ax.Color = 'w';
ax.XColor = 'k';
ax.YColor = 'k';
ax.GridColor = [0.7 0.7 0.7];

saveas(gcf, 'mimo_zf_comparison.png');

%% 6. Display BER Results

Results = table( ...
    EbN0dB(:), ...
    errors22(:), BER22(:), BERtheory22(:), ...
    errors24(:), BER24(:), BERtheory24(:), ...
    'VariableNames', { ...
    'EbN0_dB', ...
    'Errors_2x2', 'SimBER_2x2', 'TheoryBER_2x2', ...
    'Errors_2x4', 'SimBER_2x4', 'TheoryBER_2x4'});

disp(' ');
disp('BER Comparison Results:');
disp(Results);

fprintf('\nTotal bits per SNR point: %d\n', totalBits);

%% 7. Quantify the Improvement from Additional Receive Antennas

% Calculate the improvement when moving from 2x2 to 2x4 MIMO.

ImprovementFactor = BER22 ./ BER24;

PercentageReduction = 100 * (1 - BER24 ./ BER22);

TheoryImprovementFactor = BERtheory22 ./ BERtheory24;

ImprovementResults = table( ...
    EbN0dB(:), ...
    BER22(:), ...
    BER24(:), ...
    ImprovementFactor(:), ...
    PercentageReduction(:), ...
    TheoryImprovementFactor(:), ...
    'VariableNames', { ...
    'EbN0_dB', ...
    'BER_2x2', ...
    'BER_2x4', ...
    'Simulated_Improvement_Factor', ...
    'BER_Reduction_Percent', ...
    'Theoretical_Improvement_Factor'});

disp(' ');
disp('BER Improvement from 2x2 to 2x4 MIMO:');
disp(ImprovementResults);

% Save both result tables
writetable(Results, 'mimo_zf_comparison_results.csv');

writetable(ImprovementResults, ...
    'mimo_zf_improvement_results.csv');

fprintf('\nFiles saved successfully:\n');
fprintf('1. mimo_zf_comparison.png\n');
fprintf('2. mimo_zf_comparison_results.csv\n');
fprintf('3. mimo_zf_improvement_results.csv\n');


%% LOCAL FUNCTION 1: ZF SIMULATION
% Keep local functions at the end of the script.

function [BER, errorCounts] = simulateZF(Nr, x, bits, EbN0dB)

    Nt = size(x, 1);
    numSymbols = size(x, 2);
    numSNR = length(EbN0dB);

    BER = zeros(1, numSNR);
    errorCounts = zeros(1, numSNR);

    % Independent complex Rayleigh channel coefficients.
    % Each coefficient has unit average power.

    H1 = (randn(Nr, numSymbols) + ...
          1i * randn(Nr, numSymbols)) / sqrt(2);

    H2 = (randn(Nr, numSymbols) + ...
          1i * randn(Nr, numSymbols)) / sqrt(2);

    % Calculate elements of H' * H

    g11 = sum(abs(H1).^2, 1);
    g22 = sum(abs(H2).^2, 1);
    g12 = sum(conj(H1) .* H2, 1);

    % Determinant of H' * H

    detG = g11 .* g22 - abs(g12).^2;

    for k = 1:numSNR

        % Convert Eb/N0 from dB to linear scale

        gamma = 10^(EbN0dB(k)/10);

        % Unit-energy BPSK, with N0 = 1/gamma

        N0 = 1 / gamma;

        % Generate complex AWGN

        noise = sqrt(N0/2) * ...
            (randn(Nr, numSymbols) + ...
             1i * randn(Nr, numSymbols));

        % Received signals: Y = H*x + noise

        Y = bsxfun(@times, H1, x(1,:)) + ...
            bsxfun(@times, H2, x(2,:)) + noise;

        % Matched-filter outputs: H' * Y

        z1 = sum(conj(H1) .* Y, 1);
        z2 = sum(conj(H2) .* Y, 1);

        % Zero-Forcing estimation:
        % xHat = inv(H' * H) * H' * Y
        %
        % Explicit 2x2 matrix solution.

        xHat1 = (g22 .* z1 - g12 .* z2) ./ detG;

        xHat2 = (-conj(g12) .* z1 + ...
                  g11 .* z2) ./ detG;

        % BPSK detection

        bitsHat = false(Nt, numSymbols);

        bitsHat(1,:) = real(xHat1) < 0;
        bitsHat(2,:) = real(xHat2) < 0;

        % Count bit errors

        errorCounts(k) = sum(bitsHat(:) ~= bits(:));

        % Calculate BER

        BER(k) = errorCounts(k) / (Nt * numSymbols);

        fprintf('Nr = %d | Eb/N0 = %2d dB | Errors = %5d | BER = %.6e\n', ...
            Nr, EbN0dB(k), errorCounts(k), BER(k));

    end
end


%% LOCAL FUNCTION 2: THEORETICAL ZF BER

function BER = theoreticalZF_BPSK(Nr, Nt, EbN0dB)

    gammaVec = 10.^(EbN0dB/10);

    % ZF diversity order per stream

    m = Nr - Nt + 1;

    BER = zeros(size(gammaVec));

    for i = 1:length(gammaVec)

        gamma = gammaVec(i);

        mu = sqrt(gamma / (1 + gamma));

        q = 1 / (4 * (1 + gamma));

        sumTerm = 0;

        for k = 0:(m-1)

            sumTerm = sumTerm + ...
                nchoosek(2*k, k) * q^k;

        end

        BER(i) = 0.5 * (1 - mu * sumTerm);

    end
end
