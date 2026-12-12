%% Load data file
data = readmatrix("data/3_30_2.csv");
I_L = (data(:, 1));
H_y = (data(:, 2));
sig = (data(:, 3));
sig = sig - sig(1);

% Palette (SDU)
accent0   = [224 126  60]/255;   % #E07E3C – SDU orange (data)
accent1   = [221 203 164]/255;   % #DDCBA4 – SDU beige (grid, line)
textColor = [0.15 0.15 0.17];    % titles
subColor  = [0.45 0.45 0.48];    % labels, ticks, subtitle
%% Figure 1
figure('Color', 'w', 'Position', [100 100 1000 620])
plot(I_L, sig, 'Color', accent1, 'LineWidth', 2.5)
hold on
scatter(I_L, sig, 70, accent0, 'filled', 'MarkerEdgeColor', 'w')
hold off
styleAxes(gca, textColor, subColor, accent1)
title('HMC1021')
subtitle('Sensor signal vs. coil current')
xlabel('Coil current [A]')
ylabel('Signal [V]')
%% Figure 2
figure('Color', 'w', 'Position', [150 150 1000 620])
plot(H_y, sig, 'Color', accent1, 'LineWidth', 2.5)
hold on
scatter(H_y, sig, 70, accent0, 'filled', 'MarkerEdgeColor', 'w')
hold off
styleAxes(gca, textColor, subColor, accent1)
title('Sensor 1 (Reference)')
subtitle('Sensor signal vs. applied field (calculated from coil current)')
xlabel('H [A/m]')
ylabel('V_{out} [V]')
%% Style-funktion
function styleAxes(ax, textColor, subColor, gridColor)
set(ax, 'FontName', 'Helvetica', 'FontSize', 15, ...
    'Box', 'off', 'TickDir', 'out', 'TickLength', [0 0], ...
    'LineWidth', 1, 'Layer', 'bottom', ...
    'XColor', subColor, 'YColor', subColor)
% Padding inside the axes, then fewer gridlines
axis(ax, 'padded')
ax.YTick = ax.YTick(1:2:end);
% Only light horizontal gridlines, no y-axis line
ax.YGrid = 'on';
ax.XGrid = 'off';
ax.GridColor = gridColor;
ax.GridAlpha = 0.6;
ax.YRuler.Axle.Visible = 'off';
ax.XRuler.Axle.Visible = 'on';
ax.XRuler.Axle.ColorData = uint8([gridColor*255 255]');
% Title + subtitle, left-aligned
ax.TitleHorizontalAlignment = 'left';
ax.Title.FontSize = 20;
ax.Title.FontWeight = 'bold';
ax.Title.Color = textColor;
ax.Subtitle.FontSize = 15;
ax.Subtitle.Color = subColor;
% Axis labels
ax.XLabel.FontSize = 16;
ax.YLabel.FontSize = 16;
ax.XLabel.Color = subColor;
ax.YLabel.Color = subColor;
% Margins around the axes
ax.Units = 'normalized';
ax.Position = [0.11 0.14 0.84 0.70];
end
