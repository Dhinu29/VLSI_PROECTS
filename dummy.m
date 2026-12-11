%% Analysis 1: Small-Signal S-Parameters, Matching & Stability
clear; clc; close all;

% Option A: Load Touchstone .s2p exported from ADS (requires RF Toolbox)
% S_obj = sparameters('corporate_pa.s2p');
% freq = S_obj.Frequencies;
% S11 = squeeze(S_obj.Parameters(1,1,:)); S12 = squeeze(S_obj.Parameters(1,2,:));
% S21 = squeeze(S_obj.Parameters(2,1,:)); S22 = squeeze(S_obj.Parameters(2,2,:));

% Option B: Exact S-parameter table from your ADS simulation
freq = [0.5 1.0 1.5 2.0 2.5 3.0 3.5 4.0 4.5 5.0 ...
        5.5 6.0 6.5 7.0 7.5 8.0 8.5 9.0 9.5 10.0]' * 1e9;

S11_mag = [0.984 0.831 1.000 1.000 1.000 1.000 1.000 1.000 1.000 1.000 ...
           1.000 1.000 1.000 1.000 1.000 1.000 1.000 1.000 1.000 1.000]';
S11_ang = [101.950 -158.212 -15.450 -172.865 65.122 -161.496 -37.922 -176.522 58.919 -168.931 ...
           -42.762 -177.690 56.418 -172.099 -44.906 -178.270 55.062 -173.857 -46.117 -178.617]';

S12_mag = [5.114e-8 4.204e-6 3.302e-8 8.208e-10 4.071e-10 2.619e-10 1.098e-10 1.449e-11 1.856e-11 1.745e-11 ...
           9.226e-12 1.737e-12 2.930e-12 3.115e-12 1.805e-12 3.991e-13 7.706e-13 8.718e-13 5.310e-13 1.288e-13]';
S12_ang = [58.673 64.935 -64.399 105.285 -15.734 120.163 -118.629 95.926 -26.871 106.821 ...
           -128.603 92.774 -31.688 100.839 -133.188 90.902 -34.608 97.243 -136.024 89.526]';

S21_mag = [2.924 120.175 0.629 0.012 0.005 0.002 8.965e-4 1.035e-4 1.179e-4 9.976e-5 ...
           4.795e-5 8.275e-6 1.288e-5 1.272e-5 6.878e-6 1.426e-6 2.591e-6 2.769e-6 1.597e-6 3.681e-7]';
S21_ang = [-31.333 -25.076 -154.415 15.264 -105.760 30.131 151.333 5.883 -116.919 16.768 ...
           141.338 2.710 -121.760 10.765 136.730 0.818 -124.702 7.145 133.876 -0.582]';

S22_mag = [0.987 0.061 0.997 1.000 1.000 1.000 1.000 1.000 1.000 1.000 ...
           1.000 1.000 1.000 1.000 1.000 1.000 1.000 1.000 1.000 1.000]';
S22_ang = [-171.484 -147.612 53.406 -163.762 78.764 -141.250 -21.264 -172.642 67.090 -157.003 ...
           -33.414 -175.176 62.307 -163.623 -38.405 -176.402 59.674 -167.278 -41.131 -177.130]';

S11 = S11_mag .* exp(1j*deg2rad(S11_ang));
S12 = S12_mag .* exp(1j*deg2rad(S12_ang));
S21 = S21_mag .* exp(1j*deg2rad(S21_ang));
S22 = S22_mag .* exp(1j*deg2rad(S22_ang));

% Convert to dB
S11_dB = 20*log10(abs(S11));
S12_dB = 20*log10(abs(S12));
S21_dB = 20*log10(abs(S21));
S22_dB = 20*log10(abs(S22));

% Rollett Stability Factor (K) and Auxiliary Stability Factor (Delta)
Delta = S11.*S22 - S12.*S21;
K = (1 - abs(S11).^2 - abs(S22).^2 + abs(Delta).^2) ./ (2 * abs(S12 .* S21));

% Display 1.0 GHz metrics
idx_1GHz = find(freq == 1.0e9);
fprintf('=== Small-Signal Metrics at 1.0 GHz ===\n');
fprintf('|S11| = %.2f dB | |S22| = %.2f dB\n', S11_dB(idx_1GHz), S22_dB(idx_1GHz));
fprintf('|S21| = %.2f dB | |S12| = %.2f dB\n', S21_dB(idx_1GHz), S12_dB(idx_1GHz));
fprintf('Stability K = %.2f (Unconditionally stable if K > 1 and |Delta| < 1: |Delta| = %.4f)\n', ...
    K(idx_1GHz), abs(Delta(idx_1GHz)));

% Plot S-parameters and Stability
figure('Name', 'Analysis 1: Small-Signal & Stability');
subplot(3,1,1);
plot(freq/1e9, S21_dB, 'b-o', 'LineWidth', 1.5); grid on;
ylabel('|S_{21}| (dB)'); title('Forward Small-Signal Gain');

subplot(3,1,2);
plot(freq/1e9, S11_dB, 'r-s', 'LineWidth', 1.5); hold on;
plot(freq/1e9, S22_dB, 'k-^', 'LineWidth', 1.5); grid on;
ylabel('Magnitude (dB)'); legend('|S_{11}|', '|S_{22}|');
title('Input & Output Return Loss');

subplot(3,1,3);
semilogy(freq/1e9, K, 'm-d', 'LineWidth', 1.5); hold on;
yline(1, 'k--', 'K = 1 Stability Threshold'); grid on;
xlabel('Frequency (GHz)'); ylabel('Rollett K');
title('Rollett Stability Factor (K)');
