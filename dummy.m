%% Generate Touchstone (.s2p) File from ADS S-Parameter Table Data
clear; clc;

% 1. Exact data from your ADS S-parameter table (0.5 GHz to 10.0 GHz)
freq_GHz = [0.5 1.0 1.5 2.0 2.5 3.0 3.5 4.0 4.5 5.0 ...
            5.5 6.0 6.5 7.0 7.5 8.0 8.5 9.0 9.5 10.0]';

S11_mag = [0.984 0.831 1.000 1.000 1.000 1.000 1.000 1.000 1.000 1.000 ...
           1.000 1.000 1.000 1.000 1.000 1.000 1.000 1.000 1.000 1.000]';
S11_ang = [101.950 -158.212 -15.450 -172.865 65.122 -161.496 -37.922 -176.522 58.919 -168.931 ...
           -42.762 -177.690 56.418 -172.099 -44.906 -178.270 55.062 -173.857 -46.117 -178.617]';

S21_mag = [2.924 120.175 0.629 0.012 0.005 0.002 8.965e-4 1.035e-4 1.179e-4 9.976e-5 ...
           4.795e-5 8.275e-6 1.288e-5 1.272e-5 6.878e-6 1.426e-6 2.591e-6 2.769e-6 1.597e-6 3.681e-7]';
S21_ang = [-31.333 -25.076 -154.415 15.264 -105.760 30.131 151.333 5.883 -116.919 16.768 ...
           141.338 2.710 -121.760 10.765 136.730 0.818 -124.702 7.145 133.876 -0.582]';

S12_mag = [5.114e-8 4.204e-6 3.302e-8 8.208e-10 4.071e-10 2.619e-10 1.098e-10 1.449e-11 1.856e-11 1.745e-11 ...
           9.226e-12 1.737e-12 2.930e-12 3.115e-12 1.805e-12 3.991e-13 7.706e-13 8.718e-13 5.310e-13 1.288e-13]';
S12_ang = [58.673 64.935 -64.399 105.285 -15.734 120.163 -118.629 95.926 -26.871 106.821 ...
           -128.603 92.774 -31.688 100.839 -133.188 90.902 -34.608 97.243 -136.024 89.526]';

S22_mag = [0.987 0.061 0.997 1.000 1.000 1.000 1.000 1.000 1.000 1.000 ...
           1.000 1.000 1.000 1.000 1.000 1.000 1.000 1.000 1.000 1.000]';
S22_ang = [-171.484 -147.612 53.406 -163.762 78.764 -141.250 -21.264 -172.642 67.090 -157.003 ...
           -33.414 -175.176 62.307 -163.623 -38.405 -176.402 59.674 -167.278 -41.131 -177.130]';

% 2. Write Touchstone 1.0 (.s2p) file
% Note: Touchstone 2-port column order is: Freq S11 S21 S12 S22
filename = 'corporate_wilkinson_pa.s2p';
fid = fopen(filename, 'w');
if fid == -1
    error('Could not open file %s for writing.', filename);
end

fprintf(fid, '! Touchstone 2-Port S-Parameter File\n');
fprintf(fid, '! Generated from ADS Corporate Wilkinson PA Simulation Data\n');
fprintf(fid, '# GHz S MA R 50\n');
fprintf(fid, '! Freq(GHz)   magS11     angS11       magS21     angS21       magS12     angS12       magS22     angS22\n');

for k = 1:length(freq_GHz)
    fprintf(fid, '%10.4f  %10.6E %10.3f  %10.6E %10.3f  %10.6E %10.3f  %10.6E %10.3f\n', ...
        freq_GHz(k), ...
        S11_mag(k), S11_ang(k), ...
        S21_mag(k), S21_ang(k), ...
        S12_mag(k), S12_ang(k), ...
        S22_mag(k), S22_ang(k));
end
fclose(fid);
fprintf('Successfully created %s in %s\n', filename, pwd);

% 3. Verify & Plot (Uses RF Toolbox if installed, otherwise standard MATLAB)
if exist('sparameters', 'file') == 2
    S_obj = sparameters(filename);
    disp(S_obj);
    figure('Name', 'S2P Verification Plot');
    rfplot(S_obj);
    title('Loaded Touchstone File: corporate\_wilkinson\_pa.s2p');
else
    % Pure MATLAB reader fallback (no RF Toolbox needed)
    raw = readmatrix(filename, 'FileType', 'text', 'CommentStyle', {'!', '#'});
    f_read = raw(:,1);
    s11_dB = 20*log10(raw(:,2));
    s21_dB = 20*log10(raw(:,4));
    s12_dB = 20*log10(raw(:,6));
    s22_dB = 20*log10(raw(:,8));

    figure('Name', 'S2P Verification Plot');
    plot(f_read, s11_dB, '-o', f_read, s21_dB, '-s', ...
         f_read, s12_dB, '-^', f_read, s22_dB, '-d', 'LineWidth', 1.5);
    grid on;
    xlabel('Frequency (GHz)'); ylabel('Magnitude (dB)');
    legend('S_{11}', 'S_{21}', 'S_{12}', 'S_{22}', 'Location', 'best');
    title('Loaded Touchstone File: corporate\_wilkinson\_pa.s2p');
end
