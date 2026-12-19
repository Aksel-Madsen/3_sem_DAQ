%% Load data file
% 40_5_60S_7A/forward.csv is empty (not yet measured), so it is left out
currents = 1:10;
H_y_all = cell(1, numel(currents));
sig_1_all = cell(1, numel(currents));
sig_2_all = cell(1, numel(currents));
sig_3_all = cell(1, numel(currents));
for k = 1:numel(currents)
    data_forward = readmatrix(sprintf("data/init_field_sweep/40_5_60S_%dA/forward.csv", currents(k)));
    % Spring punkter over hvor strømmen er registreret som præcis 0
    data_forward = data_forward(data_forward(:, 1) ~= 0, :);
    H_y_forward = data_forward(:, 2);
    sig_1_forward = data_forward(:, 3) * 1000;
    sig_2_forward = data_forward(:, 4) * 1000;
    sig_3_forward = data_forward(:, 5) * 1000;
    % Start i 0 felt og 0 signal
    H_y_all{k} = H_y_forward - H_y_forward(1);
    sig_1_all{k} = sig_1_forward - sig_1_forward(1);
    sig_2_all{k} = sig_2_forward - sig_2_forward(1);
    sig_3_all{k} = sig_3_forward - sig_3_forward(1);
end

% Palette (SDU)
accent0   = [224 126  60]/255;   % #E07E3C – SDU orange (data)
accent1   = [221 203 164]/255;   % #DDCBA4 – SDU beige (grid, line)
textColor = [0.15 0.15 0.17];    % titles
subColor  = [0.45 0.45 0.48];    % labels, ticks, subtitle

%% Figures: sensor signal vs. applied field, one per coil current level
gradientColors = [linspace(0, 1, numel(currents))', ...
    linspace(0, 0, numel(currents))', linspace(1, 0, numel(currents))'];

figure('Color', 'w', 'Position', [100 100 1000 620])
hold on
plotHandles = gobjects(1, numel(H_y_all));
for k = 1:numel(H_y_all)
    plotHandles(k) = plot(H_y_all{k}, sig_1_all{k}, 'Color', gradientColors(k, :), 'LineWidth', 2.5);
    %plot(H_y_all{k}, sig_2_all{k}, 'Color', 'green', 'LineWidth', 2.5)
    %plot(H_y_all{k}, sig_3_all{k}, 'Color', 'red', 'LineWidth', 2.5)
    scatter(H_y_all{k}, sig_1_all{k}, 70, gradientColors(k, :), 'filled', 'MarkerEdgeColor', 'w')
    %scatter(H_y_all{k}, sig_2_all{k}, 70, 'green', 'filled', 'MarkerEdgeColor', 'w')
    %scatter(H_y_all{k}, sig_3_all{k}, 70, 'red', 'filled', 'MarkerEdgeColor', 'w')
end
legend(plotHandles, arrayfun(@(a) sprintf('%dA', a), currents, 'UniformOutput', false), ...
    'Location', 'northwest', 'FontSize', 15, 'TextColor', textColor, ...
    'Box', 'on', 'EdgeColor', accent1, 'Color', 'w')
styleAxes(gca, textColor, subColor, accent1)
title('Data for design 1, 2, 3')
subtitle('Sensor signal vs. applied field (calculated from coil current)')
xlabel('H [A/m]')
ylabel('V_{out} [mV]')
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
