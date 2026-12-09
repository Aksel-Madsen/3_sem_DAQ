%% Load data file
data = readmatrix("data/plain_strip_rho.csv");
H = (data(:, 1));
rho = (data(:, 2));


% Palette (SDU)
accent0   = [224 126  60]/255;   % #E07E3C – SDU orange (data)
accent1   = [221 203 164]/255;   % #DDCBA4 – SDU beige (grid, line)
textColor = [0.15 0.15 0.17];    % titles
subColor  = [0.45 0.45 0.48];    % labels, ticks, subtitle
%% For the single strip H and rho
figure('Color', 'w', 'Position', [100 100 1000 620])
plot(H, rho, 'Color', accent1, 'LineWidth', 2.5)
hold on
hold off
styleAxes(gca, textColor, subColor, accent1)
title('Strip without barber poles')
subtitle('$\rho(H) = \rho_\perp + \Delta\rho\,\left(1 - (H/H_0)^2\right)$', ...
    'Interpreter', 'latex')

xlabel('$H / H_0$', 'Interpreter', 'latex')
ylabel('$(\rho - \rho_\perp) / \Delta\rho$', 'Interpreter', 'latex')
%% Figure 2
%figure('Color', 'w', 'Position', [150 150 1000 620])
%plot(H_y, sig, 'Color', accent1, 'LineWidth', 2.5)
%hold on
%hold off
%styleAxes(gca, textColor, subColor, accent1)
%title('Sensor 1 (Reference)')
%subtitle('Sensor signal vs. applied field (calculated from coil current)')
%xlabel('H [A/m]')
%ylabel('V_{out} [V]')
