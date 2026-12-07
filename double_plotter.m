data1 = readmatrix("data\set_51.csv");
I_L1 = data1(:, 1);
H_y1 = data1(:, 2);
sig1 = data1(:, 3);

data2 = readmatrix("data\reset_51.csv");
I_L2 = data2(:, 1);
H_y2 = data2(:, 2);
sig2 = data2(:, 3);
% Palette (SDU)
accent0   = [224 126  60]/255;   % #E07E3C – SDU orange (series 1)
accent1   = [221 203 164]/255;   % #DDCBA4 – SDU beige (series 2, grid)
textColor = [0.15 0.15 0.17];    % titles
subColor  = [0.45 0.45 0.48];    % labels, ticks, subtitle
%% Figure 1
figure('Color', 'w', 'Position', [100 100 1000 620])
scatter(I_L1, sig1, 70, accent0, 'filled', 'MarkerEdgeColor', 'w')
hold on
scatter(I_L2, sig2, 70, accent1, 'filled', 'MarkerEdgeColor', 'w')
hold off
styleAxes(gca, textColor, subColor, accent1)
title('HMC1021')
subtitle('Sensor output vs. coil current')
xlabel('Coil current [A]')
ylabel('Signal [V]')
legend('Series 1', 'Series 2', ...
    'Location', 'northwest', 'FontSize', 15, 'TextColor', textColor, ...
    'Box', 'on', 'EdgeColor', accent1, 'Color', 'w')
%% Figure 2
Hlin = 6 * 1000/(4*pi);   % datasheet linear range: ±6 Oe in A/m

figure('Color', 'w', 'Position', [150 150 1000 620])
h1 = scatter(H_y1, sig1, 70, accent0, 'filled', 'MarkerEdgeColor', 'w');
hold on
h2 = scatter(H_y2, sig2, 70, accent1, 'filled', 'MarkerEdgeColor', 'w');
hold off
styleAxes(gca, textColor, subColor, accent1)
title('HMC1021Z')
subtitle('Sensor output vs. applied field')
xlabel('H [A/m]')
ylabel('V_{out} [V]')

% Shaded linear range, behind the data
yl = ylim;
hReg = patch([-Hlin Hlin Hlin -Hlin], [yl(1) yl(1) yl(2) yl(2)], accent1, ...
    'FaceAlpha', 0.25, 'EdgeColor', 'none');
uistack(hReg, 'bottom')
ylim(yl)
lgd = legend([h1 h2 hReg], {'Set', 'Reset', ...
    sprintf('Linear range \\pm%.0f A/m (1.6%% FS)', Hlin)}, ...
    'Location', 'west', 'FontSize', 14, 'TextColor', textColor, ...
    'Box', 'off', 'EdgeColor', accent0, 'Color', 'w');
lgd.ItemTokenSize = [16 16];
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