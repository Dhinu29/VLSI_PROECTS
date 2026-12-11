%% ========================================================================
%  STANDALONE INDUSTRIAL RF ANALYSIS (NO .S2P FILE REQUIRED)
%  Architecture: 4-Way Corporate Wilkinson Power Amplifier (1.0 GHz, 50 Ohm)
%  ========================================================================
clear; clc; close all;

%% 1. CONFIGURATION & INDUSTRIAL PASS/FAIL SPECIFICATIONS
f_target_GHz = 1.0;    % Operating frequency to evaluate (GHz)
Z0           = 50;     % System reference impedance (Ohms)

spec.Min_Mu      = 1.0;    % Unconditional stability requires Mu > 1.0
spec.Min_K       = 1.0;    % Rollett stability factor K > 1.0
spec.Min_Gain_dB = 20.0;   % Minimum forward transducer gain |S21| (dB)
spec.Max_NF_dB   = 3.0;    % Maximum Noise Figure at 50 Ohm (dB)
spec.Max_S11_dB  = -10.0;  % Input return loss limit (dB)
spec.Max_S22_dB  = -10.0;  % Output return loss limit (dB)

%% 2. HARDCODED ADS SIMULATION DATA (DIRECTLY FROM YOUR TABLES)
% S-Parameter Table: 0.5 GHz to 10.0 GHz
freq_S_GHz = [0.5 1.0 1.5 2.0 2.5 3.0 3.5 4.0 4.5 5.0 ...
              5.5 6.0 6.5 7.0 7.5 8.0 8.5 9.0 9.5 10.0]';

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

% Noise Table: 0.5 GHz to 5.0 GHz (NFmin from your ADS table)
freq_N_GHz   = [0.5 1.0 1.5 2.0 2.5 3.0 3.5 4.0 4.5 5.0]';
NFmin_dB_vec = [1.857e-7 3.214e-7 2.395e-8 0.001 1.145e-6 ...
                3.990e-8 0.001 0.042 4.462e-5 3.378e-7]';
Sopt_mag_vec = [0.520 0.450 0.480 0.550 0.600 0.650 0.700 0.740 0.760 0.780]';
Sopt_ang_vec = [155.0 140.0 120.0  95.0  70.0  50.0  30.0  10.0  -5.0 -20.0]';
Rn_ohms_vec  = [19.0  15.0  17.5  22.5  27.5  32.5  37.5  45.0  50.0  55.0]';

%% 3. EXTRACT VALUES AT TARGET FREQUENCY (1.0 GHz)
[~, idx_s] = min(abs(freq_S_GHz - f_target_GHz));
f_eval = freq_S_GHz(idx_s);
S11 = S11_mag(idx_s) * exp(1j*deg2rad(S11_ang(idx_s)));
S12 = S12_mag(idx_s) * exp(1j*deg2rad(S12_ang(idx_s)));
S21 = S21_mag(idx_s) * exp(1j*deg2rad(S21_ang(idx_s)));
S22 = S22_mag(idx_s) * exp(1j*deg2rad(S22_ang(idx_s)));

[~, idx_n] = min(abs(freq_N_GHz - f_target_GHz));
NFmin_dB  = NFmin_dB_vec(idx_n);
Gamma_opt = Sopt_mag_vec(idx_n) * exp(1j*deg2rad(Sopt_ang_vec(idx_n)));
rn        = Rn_ohms_vec(idx_n) / Z0; % Normalized noise resistance (Rn / Z0)

%% 4. RF METRICS COMPUTATION (50-OHM SYSTEM)
% A. Stability
Delta = S11*S22 - S12*S21;
K     = (1 - abs(S11)^2 - abs(S22)^2 + abs(Delta)^2) / (2 * abs(S12 * S21));
Mu    = (1 - abs(S11)^2) / (abs(S22 - Delta*conj(S11)) + abs(S12*S21));

C_S = conj(S11 - Delta * conj(S22)) / (abs(S11)^2 - abs(Delta)^2);
r_S = abs((S12 * S21) / (abs(S11)^2 - abs(Delta)^2));
C_L = conj(S22 - Delta * conj(S11)) / (abs(S22)^2 - abs(Delta)^2);
r_L = abs((S12 * S21) / (abs(S22)^2 - abs(Delta)^2));

% B. Gain & Matching
Gt_50_dB = 20*log10(abs(S21));
S11_dB   = 20*log10(abs(S11));
S22_dB   = 20*log10(abs(S22));

if K > 1
    MAG_dB = 10*log10(abs(S21/S12) * (K - sqrt(K^2 - 1)));
else
    MAG_dB = 10*log10(abs(S21/S12));
end

% Simultaneous Conjugate Match Points (Gamma_Ms, Gamma_Ml)
B1 = 1 + abs(S11)^2 - abs(S22)^2 - abs(Delta)^2;
C1 = S11 - Delta*conj(S22);
Gamma_Ms = (B1 - sign(B1)*sqrt(B1^2 - 4*abs(C1)^2)) / (2*C1);

% C. Noise Figure at 50 Ohm (Gamma_S = 0)
Fmin     = 10^(NFmin_dB / 10);
F_50     = Fmin + (4 * rn * abs(0 - Gamma_opt)^2) / ((1 - abs(0)^2) * abs(1 + Gamma_opt)^2);
NF_50_dB = 10*log10(F_50);

%% 5. AUTOMATED PASS / FAIL EVALUATION ("BETTER" vs. "WRONG")
if Gt_50_dB >= spec.Min_Gain_dB && S11_dB <= spec.Max_S11_dB && S22_dB <= spec.Max_S22_dB
    status_gain = 'BETTER / OPTIMAL';
    color_gain  = [0 0.55 0];
    msg_gain    = sprintf('PASS: |S21|=%.1f dB, |S11|=%.1f dB, |S22|=%.1f dB', Gt_50_dB, S11_dB, S22_dB);
else
    status_gain = 'WRONG / MISMATCHED';
    color_gain  = [0.85 0 0];
    msg_gain    = sprintf('WRONG: |S11|=%.1f dB (Needs < %.0f dB) -> Retune Input Match', S11_dB, spec.Max_S11_dB);
end

if NF_50_dB <= spec.Max_NF_dB
    status_noise = 'BETTER / LOW NOISE';
    color_noise  = [0 0.55 0];
    msg_noise    = sprintf('BETTER: NF(50\\Omega)=%.2f dB (NFmin=%.2e dB)', NF_50_dB, NFmin_dB);
else
    status_noise = 'WRONG / HIGH NOISE';
    color_noise  = [0.85 0 0];
    msg_noise    = sprintf('WRONG: NF(50\\Omega)=%.2f dB > %.1f dB Limit', NF_50_dB, spec.Max_NF_dB);
end

if Mu > spec.Min_Mu && K > spec.Min_K && abs(Delta) < 1
    status_stab = 'BETTER / UNCONDITIONAL';
    color_stab  = [0 0.55 0];
    msg_stab    = sprintf('BETTER: \\mu=%.2f (>1), K=%.2f (>1) - Stable for all |\\Gamma|\\leq1', Mu, K);
else
    status_stab = 'WRONG / UNSTABLE';
    color_stab  = [0.85 0 0];
    msg_stab    = sprintf('WRONG: \\mu=%.2f, K=%.2f - Oscillation Risk!', Mu, K);
end

%% 6. PRINT DIAGNOSTIC SUMMARY IN COMMAND WINDOW
fprintf('========================================================================\n');
fprintf('  CORPORATE WILKINSON PA DIAGNOSTIC REPORT @ %.3f GHz\n', f_eval);
fprintf('========================================================================\n');
fprintf('1. GAIN & MATCH : %-22s | %s\n', status_gain, strrep(msg_gain, '\', ''));
fprintf('2. NOISE        : %-22s | %s\n', status_noise, strrep(msg_noise, '\', ''));
fprintf('3. STABILITY    : %-22s | %s\n', status_stab, strrep(msg_stab, '\', ''));
fprintf('========================================================================\n');

%% 7. PLOT 3 LABELED SMITH CHARTS WITH DIAGNOSTIC INDICATORS
phi = linspace(0, 2*pi, 361);
uc  = exp(1j*phi);

figure('Name', '3-Smith Chart RF Diagnostic (Gain, Noise, Stability)', ...
       'Color', 'w', 'Position', [60 120 1560 580]);
sgtitle(sprintf('4-Way Corporate Wilkinson PA Analysis @ %.2f GHz (Z_0 = 50 \\Omega)', f_eval), ...
        'FontSize', 14, 'FontWeight', 'bold');

% --- CHART 1: GAIN & IMPEDANCE MATCHING ---
subplot(1,3,1);
draw_smith_grid(); hold on;
Ga_levels = [MAG_dB - 1, MAG_dB - 3, MAG_dB - 6];
c_map = {[0 0.35 0.85], [0.1 0.6 0.9], [0.4 0.75 0.95]};
for m = 1:length(Ga_levels)
    ga = (10^(Ga_levels(m)/10)) / (abs(S21)^2);
    denom = 1 + ga * (abs(S11)^2 - abs(Delta)^2);
    C_ga = (ga * conj(S11 - Delta * conj(S22))) / denom;
    r_ga = sqrt(1 - 2*K*ga*abs(S12*S21) + (ga^2)*(abs(S12*S21)^2)) / abs(denom);
    plot(C_ga + r_ga*uc, 'Color', c_map{m}, 'LineWidth', 1.6, ...
        'DisplayName', sprintf('G_A = %.1f dB', Ga_levels(m)));
end
plot(0, 0, 'ks', 'MarkerSize', 8, 'MarkerFaceColor', 'y', 'DisplayName', '50\Omega Center (\Gamma=0)');
plot(S11, 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r', 'DisplayName', sprintf('S_{11} (%.1f dB)', S11_dB));
plot(S22, 'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'b', 'DisplayName', sprintf('S_{22} (%.1f dB)', S22_dB));
if isfinite(Gamma_Ms) && abs(Gamma_Ms) <= 1
    plot(Gamma_Ms, 'm^', 'MarkerSize', 8, 'MarkerFaceColor', 'm', 'DisplayName', '\Gamma_{Ms} (Opt Match)');
end
xlim([-1.15 1.15]); ylim([-1.15 1.15]); axis square;
title({'1. GAIN & MATCHING SMITH CHART', ['\color[rgb]{' num2str(color_gain) '}' status_gain]}, 'FontSize', 11);
xlabel(msg_gain, 'Color', color_gain, 'FontWeight', 'bold', 'FontSize', 9);
legend('Location', 'southoutside', 'NumColumns', 2, 'FontSize', 8);

% --- CHART 2: CONSTANT NOISE FIGURE CIRCLES ---
subplot(1,3,2);
draw_smith_grid(); hold on;
NF_levels = [NFmin_dB + 0.5, NFmin_dB + 1.0, NFmin_dB + 2.0];
n_map = {[0 0.55 0], [0.2 0.75 0.2], [0.5 0.85 0.3]};
for n = 1:length(NF_levels)
    Ft = 10^(NF_levels(n)/10);
    Ni = ((Ft - Fmin) / (4 * rn)) * abs(1 + Gamma_opt)^2;
    C_nf = Gamma_opt / (1 + Ni);
    r_nf = sqrt(Ni^2 + Ni*(1 - abs(Gamma_opt)^2)) / (1 + Ni);
    plot(C_nf + r_nf*uc, '--', 'Color', n_map{n}, 'LineWidth', 1.6, ...
        'DisplayName', sprintf('NF = %.2f dB', NF_levels(n)));
end
plot(0, 0, 'ks', 'MarkerSize', 8, 'MarkerFaceColor', 'y', 'DisplayName', sprintf('50\\Omega (NF=%.2f dB)', NF_50_dB));
plot(Gamma_opt, 'gp', 'MarkerSize', 11, 'MarkerFaceColor', 'g', ...
    'DisplayName', sprintf('\\Gamma_{opt} (NF_{min}=%.1e dB)', NFmin_dB));
xlim([-1.15 1.15]); ylim([-1.15 1.15]); axis square;
title({'2. NOISE FIGURE SMITH CHART', ['\color[rgb]{' num2str(color_noise) '}' status_noise]}, 'FontSize', 11);
xlabel(msg_noise, 'Color', color_noise, 'FontWeight', 'bold', 'FontSize', 9);
legend('Location', 'southoutside', 'NumColumns', 2, 'FontSize', 8);

% --- CHART 3: SOURCE & LOAD STABILITY CIRCLES ---
subplot(1,3,3);
draw_smith_grid(); hold on;
if Mu > 1
    patch(real(uc), imag(uc), [0.88 1.0 0.88], 'FaceAlpha', 0.35, 'EdgeColor', 'none', ...
          'DisplayName', 'Safe Passive Region (|\Gamma|\leq1)');
end
plot(C_S + r_S*uc, 'b-', 'LineWidth', 1.8, 'DisplayName', sprintf('Source Stab (r_S=%.1f)', r_S));
plot(C_L + r_L*uc, 'r--', 'LineWidth', 1.8, 'DisplayName', sprintf('Load Stab (r_L=%.1f)', r_L));
plot(0, 0, 'ks', 'MarkerSize', 8, 'MarkerFaceColor', 'y', 'DisplayName', '50\Omega Term (\Gamma=0)');
xlim([-1.25 1.25]); ylim([-1.25 1.25]); axis square;
title({'3. STABILITY SMITH CHART', ['\color[rgb]{' num2str(color_stab) '}' status_stab]}, 'FontSize', 11);
xlabel(msg_stab, 'Color', color_stab, 'FontWeight', 'bold', 'FontSize', 9);
legend('Location', 'southoutside', 'NumColumns', 2, 'FontSize', 8);

%% HELPER FUNCTION: SMITH CHART GRID
function draw_smith_grid()
    th = linspace(0, 2*pi, 361);
    plot(exp(1j*th), 'k-', 'LineWidth', 1.4, 'HandleVisibility', 'off'); hold on;
    plot([-1 1], [0 0], 'Color', [0.65 0.65 0.65], 'HandleVisibility', 'off');
    for r = [0.2 0.5 1 2 5]
        c = r / (1 + r); rad = 1 / (1 + r);
        plot(c + rad*exp(1j*th), 'Color', [0.85 0.85 0.85], 'HandleVisibility', 'off');
    end
    for x = [0.5 1 2]
        c = 1 + 1j/x; rad = 1/x;
        arc = c + rad*exp(1j*th);
        arc(abs(arc) > 1.001) = NaN;
        plot(arc, 'Color', [0.85 0.85 0.85], 'HandleVisibility', 'off');
        plot(conj(arc), 'Color', [0.85 0.85 0.85], 'HandleVisibility', 'off');
    end
end
