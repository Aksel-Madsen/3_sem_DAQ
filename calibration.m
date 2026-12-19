%% Load data file
data = readmatrix("data_calibration/calibration.csv");
I = abs((data(:, 1)));
H = (data(:, 2));
H = H - H(1);
% Palette (SDU)
accent0   = [224 126  60]/255;   % #E07E3C – SDU orange (data)
accent1   = [221 203 164]/255;   % #DDCBA4 – SDU beige (grid)
textColor = [0.15 0.15 0.17];    % titles
subColor  = [0.45 0.45 0.48];    % labels, ticks, subtitle
%% Linear fit through origin: H = a*I
[f, gof] = fit(I, H, 'a*x', 'StartPoint', 1);
a  = f.a;
R2 = gof.rsquare;
%% Figure 1
figure('Color', 'w', 'Position', [100 100 1000 620])
hFit = plot(I, a*I, 'Color', accent1, 'LineWidth', 2.5);
hold on
hData = scatter(I, H, 70, accent0, 'filled', 'MarkerEdgeColor', 'w');
hold off
styleAxes(gca, textColor, subColor, accent1)
title('Magnetic field of Helmholtz coil')
subtitle('Measured with gauss-meter')
xlabel('I [A]')
ylabel('H [A/m]')
legend([hData hFit], {'Data', sprintf('Fit:  H = %.2f I,   R^2 = %.4f', a, R2)}, ...
    'Location', 'northwest', 'FontSize', 15, 'TextColor', textColor, ...
    'Box', 'on', 'EdgeColor', accent1, 'Color', 'w')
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
