%% Gain, Stability, and Noise Circles on Smith Chart at 1.0 GHz
clear; clc; close all;

%% 1. Load S-Parameters at 1.0 GHz (from your .s2p file or direct values)
filename = 'corporate_wilkinson_pa.s2p';
if exist(filename, 'file') == 2
    raw = readmatrix(filename, 'FileType', 'text', 'CommentStyle', {'!', '#'});
    [~, idx] = min(abs(raw(:,1) - 1.0)); % Select 1.0 GHz row
    S11 = raw(idx,2) * exp(1j*deg2rad(raw(idx,3)));
    S21 = raw(idx,4) * exp(1j*deg2rad(raw(idx,5)));
    S12 = raw(idx,6) * exp(1j*deg2rad(raw(idx,7)));
    S22 = raw(idx,8) * exp(1j*deg2rad(raw(idx,9)));
else
    % Direct fallback from your ADS table at 1.000 GHz
    S11 = 0.831    * exp(1j*deg2rad(-158.212));
    S21 = 120.175  * exp(1j*deg2rad(-25.076));
    S12 = 4.204e-6 * exp(1j*deg2rad(64.935));
    S22 = 0.061    * exp(1j*deg2rad(-147.612));
end

Z0 = 50; % System reference impedance (Ohms)

%% 2. Noise Parameters at 1.0 GHz (Update with your ADS Noise Simulation values)
% In ADS: Enable "Calculate Noise" in S_Param controller to get NFmin, Sopt, Rn
NFmin_dB  = 1.8;                          % Minimum Noise Figure (dB)
Gamma_opt = 0.45 * exp(1j*deg2rad(140));  % Optimum source reflection coefficient
Rn        = 15;                           % Equivalent noise resistance (Ohms)

Fmin = 10^(NFmin_dB / 10);
rn   = Rn / Z0;                           % Normalized noise resistance

%% 3. Stability Calculations (Rollett K, Delta, Source & Load Stability Circles)
Delta = S11*S22 - S12*S21;
K = (1 - abs(S11)^2 - abs(S22)^2 + abs(Delta)^2) / (2 * abs(S12 * S21));

% Source Stability Circle (Gamma_S plane)
C_S = conj(S11 - Delta * conj(S22)) / (abs(S11)^2 - abs(Delta)^2);
r_S = abs((S12 * S21) / (abs(S11)^2 - abs(Delta)^2));

% Load Stability Circle (Gamma_L plane)
C_L = conj(S22 - Delta * conj(S11)) / (abs(S22)^2 - abs(Delta)^2);
r_L = abs((S12 * S21) / (abs(S22)^2 - abs(Delta)^2));

fprintf('=== Stability & Gain Summary at 1.0 GHz ===\n');
fprintf('Rollett K = %.2f | |Delta| = %.4f\n', K, abs(Delta));
if K > 1 && abs(Delta) < 1
    fprintf('Status: Unconditionally Stable (Stability circles lie completely outside |Gamma|=1)\n');
else
    fprintf('Status: Conditionally Stable (Check stability circle boundaries)\n');
end
fprintf('Source Stability Circle: Center = %.2f < %.1f deg, Radius = %.2f\n', abs(C_S), rad2deg(angle(C_S)), r_S);
fprintf('Load Stability Circle:   Center = %.2f < %.1f deg, Radius = %.2f\n', abs(C_L), rad2deg(angle(C_L)), r_L);

%% 4. Gain Circles (Available Gain Ga in Gamma_S plane & Operating Gain Gp in Gamma_L plane)
% Maximum Stable / Available Gain (MSG / MAG)
if K > 1
    MAG_dB = 10*log10(abs(S21/S12) * (K - sqrt(K^2 - 1)));
else
    MAG_dB = 10*log10(abs(S21/S12)); % MSG when K <= 1
end
fprintf('Max Available/Stable Gain (MAG/MSG) = %.2f dB\n', MAG_dB);

% Choose target gain levels (dB) below MAG to plot circles
Ga_targets_dB = [MAG_dB - 1, MAG_dB - 3, MAG_dB - 6]; % Available Gain (Gamma_S plane)
Gp_targets_dB = [MAG_dB - 1, MAG_dB - 3, MAG_dB - 6]; % Operating Gain (Gamma_L plane)

%% 5. Noise Circle Calculations (Gamma_S plane)
NF_targets_dB = [NFmin_dB + 0.2, NFmin_dB + 0.5, NFmin_dB + 1.0]; % Constant NF contours

%% 6. Plotting on Dual Smith Charts (Source Plane vs. Load Plane)
phi = linspace(0, 2*pi, 361);
unit_circle = exp(1j*phi);

figure('Name', 'Gain, Stability & Noise Circles (1.0 GHz)', 'Position', [100 100 1200 540]);

% --- LEFT SUBPLOT: SOURCE PLANE (Gamma_S) -> Ga Circles, Noise Circles & Source Stability ---
subplot(1,2,1);
draw_smith_grid(); hold on;

% Plot Available Gain (Ga) Circles
colors_g = {'b', 'c', [0 0.5 1]};
for m = 1:length(Ga_targets_dB)
    ga = (10^(Ga_targets_dB(m)/10)) / (abs(S21)^2);
    denom = 1 + ga * (abs(S11)^2 - abs(Delta)^2);
    C_ga = (ga * conj(S11 - Delta * conj(S22))) / denom;
    r_ga = sqrt(1 - 2*K*ga*abs(S12*S21) + (ga^2)*(abs(S12*S21)^2)) / abs(denom);
    plot(C_ga + r_ga*unit_circle, 'Color', colors_g{m}, 'LineWidth', 1.5, ...
        'DisplayName', sprintf('G_A = %.1f dB', Ga_targets_dB(m)));
end

% Plot Constant Noise Figure (NF) Circles
colors_n = {[0 0.6 0], [0.2 0.8 0.2], [0.5 0.9 0.2]};
plot(Gamma_opt, 'gp', 'MarkerSize', 10, 'MarkerFaceColor', 'g', ...
    'DisplayName', sprintf('\\Gamma_{opt} (NF_{min}=%.1f dB)', NFmin_dB));
for n = 1:length(NF_targets_dB)
    F_target = 10^(NF_targets_dB(n)/10);
    Ni = ((F_target - Fmin) / (4 * rn)) * abs(1 + Gamma_opt)^2;
    C_nf = Gamma_opt / (1 + Ni);
    r_nf = sqrt(Ni^2 + Ni*(1 - abs(Gamma_opt)^2)) / (1 + Ni);
    plot(C_nf + r_nf*unit_circle, '--', 'Color', colors_n{n}, 'LineWidth', 1.5, ...
        'DisplayName', sprintf('NF = %.1f dB', NF_targets_dB(n)));
end

% Plot Source Stability Circle (clipped view to Smith Chart)
plot(C_S + r_S*unit_circle, 'r-', 'LineWidth', 1.8, 'DisplayName', 'Source Stability');
xlim([-1.15 1.15]); ylim([-1.15 1.15]); axis square;
title('Source Plane (\Gamma_S): Available Gain, Noise & Stability');
legend('Location', 'southoutside', 'NumColumns', 2);

% --- RIGHT SUBPLOT: LOAD PLANE (Gamma_L) -> Gp Circles & Load Stability ---
subplot(1,2,2);
draw_smith_grid(); hold on;

% Plot Operating Power Gain (Gp) Circles
for m = 1:length(Gp_targets_dB)
    gp = (10^(Gp_targets_dB(m)/10)) / (abs(S21)^2);
    denom = 1 + gp * (abs(S22)^2 - abs(Delta)^2);
    C_gp = (gp * conj(S22 - Delta * conj(S11))) / denom;
    r_gp = sqrt(1 - 2*K*gp*abs(S12*S21) + (gp^2)*(abs(S12*S21)^2)) / abs(denom);
    plot(C_gp + r_gp*unit_circle, 'Color', colors_g{m}, 'LineWidth', 1.5, ...
        'DisplayName', sprintf('G_P = %.1f dB', Gp_targets_dB(m)));
end

% Plot Load Stability Circle
plot(C_L + r_L*unit_circle, 'r-', 'LineWidth', 1.8, 'DisplayName', 'Load Stability');
xlim([-1.15 1.15]); ylim([-1.15 1.15]); axis square;
title('Load Plane (\Gamma_L): Operating Power Gain & Stability');
legend('Location', 'southoutside', 'NumColumns', 2);

%% Helper Function: Lightweight Smith Chart Grid (No Toolbox Required)
function draw_smith_grid()
    th = linspace(0, 2*pi, 361);
    plot(exp(1j*th), 'k-', 'LineWidth', 1.2, 'HandleVisibility', 'off'); hold on;
    plot([-1 1], [0 0], 'Color', [0.7 0.7 0.7], 'HandleVisibility', 'off');
    % Constant resistance circles (r = 0.2, 0.5, 1, 2, 5)
    for r = [0.2 0.5 1 2 5]
        c = r / (1 + r);
        rad = 1 / (1 + r);
        plot(c + rad*exp(1j*th), 'Color', [0.85 0.85 0.85], 'HandleVisibility', 'off');
    end
    % Constant reactance arcs (x = +-0.5, +-1, +-2)
    for x = [0.5 1 2]
        c = 1 + 1j/x;
        rad = 1/x;
        arc = c + rad*exp(1j*th);
        arc(abs(arc) > 1.001) = NaN;
        plot(arc, 'Color', [0.85 0.85 0.85], 'HandleVisibility', 'off');
        plot(conj(arc), 'Color', [0.85 0.85 0.85], 'HandleVisibility', 'off');
    end
end
