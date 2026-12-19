%% Load data file
data_forward = readmatrix("data/hyst_sweep/30_4_updowncurrent/forward.csv");
% Brug sweepets første punkt (0-strøms målingen) som offset for denne retning
offset_1_forward = data_forward(1, 3);
offset_2_forward = data_forward(1, 4);
offset_3_forward = data_forward(1, 5);
I_L_forward = (data_forward(:, 1));
H_y_forward = (data_forward(:, 2));
sig_1_forward = (data_forward(:, 3)) - offset_1_forward;
sig_2_forward = (data_forward(:, 4)) - offset_2_forward;
sig_3_forward = (data_forward(:, 5)) - offset_3_forward;
sig_1_forward = sig_1_forward * 1000;
sig_2_forward = sig_2_forward * 1000;
sig_3_forward = sig_3_forward * 1000;
[H_y_1_forward, sig_1_forward] = removePointsFarFromPeak(H_y_forward, sig_1_forward);
[H_y_2_forward, sig_2_forward] = removePointsFarFromPeak(H_y_forward, sig_2_forward);
[H_y_3_forward, sig_3_forward] = removePointsFarFromPeak(H_y_forward, sig_3_forward);

data_reverse = readmatrix("data/hyst_sweep/30_4_updowncurrent/reverse.csv");
% Brug samme offset som forward-sweepet (dets første punkt) for begge retninger
offset_1_reverse = offset_1_forward;
offset_2_reverse = offset_2_forward;
offset_3_reverse = offset_3_forward;
I_L_reverse = (data_reverse(:, 1));
H_y_reverse = (data_reverse(:, 2));
sig_1_reverse = (data_reverse(:, 3)) - offset_1_reverse;
sig_2_reverse = (data_reverse(:, 4)) - offset_2_reverse;
sig_3_reverse = (data_reverse(:, 5)) - offset_3_reverse;
sig_1_reverse = sig_1_reverse * 1000;
sig_2_reverse = sig_2_reverse * 1000;
sig_3_reverse = sig_3_reverse * 1000;
[H_y_1_reverse, sig_1_reverse] = removePointsFarFromPeak(H_y_reverse, sig_1_reverse);
[H_y_2_reverse, sig_2_reverse] = removePointsFarFromPeak(H_y_reverse, sig_2_reverse);
[H_y_3_reverse, sig_3_reverse] = removePointsFarFromPeak(H_y_reverse, sig_3_reverse);
% Palette (SDU)
accent0   = [224 126  60]/255;   % #E07E3C – SDU orange (data)
accent1   = [221 203 164]/255;   % #DDCBA4 – SDU beige (grid, line)
textColor = [0.15 0.15 0.17];    % titles
subColor  = [0.45 0.45 0.48];    % labels, ticks, subtitle
%% Figure 1
%figure('Color', 'w', 'Position', [100 100 1000 620])
%hold on
%scatter(I_L, sig_1, 70, accent0, 'filled', 'MarkerEdgeColor', 'w')
%scatter(I_L, sig_2, 70, accent0, 'filled', 'MarkerEdgeColor', 'w')
%scatter(I_L, sig_3, 70, accent0, 'filled', 'MarkerEdgeColor', 'w')
%hold off
%styleAxes(gca, textColor, subColor, accent1)
%title('HMC1021')
%subtitle('Sensor signal vs. coil current')
%xlabel('Coil current [A]')
%ylabel('Signal [V]')
%% Figure 2
figure('Color', 'w', 'Position', [150 150 1000 620])
hold on
%plot(H_y_forward, sig_1_forward, 'Color', 'blue', 'LineWidth', 2.5)
%plot(H_y_forward, sig_2_forward, 'Color', 'green', 'LineWidth', 2.5)
%plot(H_y_forward, sig_3_forward, 'Color', 'red', 'LineWidth', 2.5)
scatter(H_y_1_forward, sig_1_forward, 200, 'blue', 'x', 'LineWidth', 2)
scatter(H_y_2_forward, sig_2_forward, 200, 'green', 'x', 'LineWidth', 2)
scatter(H_y_3_forward, sig_3_forward, 200, 'red', 'x', 'LineWidth', 2)

% Reverse data
%plot(H_y_reverse, sig_1_reverse, 'Color', 'blue', 'LineWidth', 2.5)
%plot(H_y_reverse, sig_2_reverse, 'Color', 'green', 'LineWidth', 2.5)
%plot(H_y_reverse, sig_3_reverse, 'Color', 'red', 'LineWidth', 2.5)
scatter(H_y_1_reverse, sig_1_reverse, 200, 'blue', 'x', 'LineWidth', 2)
scatter(H_y_2_reverse, sig_2_reverse, 200, 'green', 'x', 'LineWidth', 2)
scatter(H_y_3_reverse, sig_3_reverse, 200, 'red', 'x', 'LineWidth', 2)
%Negative
%plot(H_y, sig_1_negative, 'Color', 'blue', 'LineWidth', 2.5)
%plot(H_y, sig_2_negative, 'Color', 'green', 'LineWidth', 2.5)
%plot(H_y, sig_3_negative, 'Color', 'red', 'LineWidth', 2.5)
%scatter(H_y, sig_1_negative, 70, 'blue', 'filled', 'MarkerEdgeColor', 'w')
%scatter(H_y, sig_2_negative, 70, 'green', 'filled', 'MarkerEdgeColor', 'w')
%scatter(H_y, sig_3_negative, 70, 'red', 'filled', 'MarkerEdgeColor', 'w')
hold off
%legend('Reference sensor', ...
%    'Location', 'northwest', 'FontSize', 20, 'TextColor', textColor, ...
%    'Box', 'on', 'EdgeColor', accent0, 'LineWidth', 2, 'Color', 'w')
styleAxes(gca, textColor, subColor, accent1)
title('Data for D1 (Reference)')
subtitle('Sensor signal vs. applied field')
xlabel('H [A/m]')
ylabel('U_A [mV]')
%% Style-funktion
function styleAxes(ax, textColor, subColor, gridColor)
set(ax, 'FontName', 'Helvetica', 'FontSize', 15, ...
    'Box', 'off', 'TickDir', 'in', 'TickLength', [0.012 0.012], ...
    'LineWidth', 1, 'Layer', 'bottom', ...
    'XColor', subColor, 'YColor', subColor)
% Padding inside the axes, then fewer gridlines
axis(ax, 'padded')
% Thin the y-ticks, but always keep one at zero
yt = ax.YTick;
if ~any(yt == 0)
    yt = sort([yt, 0]);
end
zIdx = find(yt == 0, 1);
keepIdx = unique([zIdx:-2:1, zIdx:2:numel(yt)]);
ax.YTick = yt(sort(keepIdx));
% Make sure zero is also an x-tick
xt = ax.XTick;
if ~any(xt == 0)
    ax.XTick = sort([xt, 0]);
end
% Gridlines on both axes, so there's a line through x=0 and y=0
ax.YGrid = 'on';
ax.XGrid = 'on';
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
%% Fjern punkter efter toppunktet
function [x_out, y_out] = removePointsFarFromPeak(x, y)
[~, peakIdx] = max(abs(y));
keep = (1:numel(y))' <= peakIdx;
x_out = x(keep);
y_out = y(keep);
end
