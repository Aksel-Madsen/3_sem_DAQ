function styleAxes(ax, textColor, subColor, gridColor)
%STYLEAXES Apply the shared SDU plot styling to an axes object.
%   STYLEAXES(AX, TEXTCOLOR, SUBCOLOR, GRIDCOLOR) sets fonts, ticks,
%   gridlines, title/subtitle/label styling and margins used across the
%   plotting scripts in this repo.
set(ax, 'FontName', 'CMU Serif', 'FontSize', 17, 'FontAngle', 'normal', ...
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
ax.Title.FontName = 'CMU Serif';
ax.Title.FontAngle = 'normal';
ax.Title.FontSize = 22;
ax.Title.FontWeight = 'bold';
ax.Title.Color = textColor;
ax.Subtitle.FontName = 'CMU Serif';
ax.Subtitle.FontAngle = 'normal';
ax.Subtitle.FontSize = 17;
ax.Subtitle.Color = subColor;
% Axis labels
ax.XLabel.FontName = 'CMU Serif';
ax.YLabel.FontName = 'CMU Serif';
ax.XLabel.FontAngle = 'normal';
ax.YLabel.FontAngle = 'normal';
ax.XLabel.FontSize = 18;
ax.YLabel.FontSize = 18;
ax.XLabel.Color = subColor;
ax.YLabel.Color = subColor;
% Margins around the axes
ax.Units = 'normalized';
ax.Position = [0.11 0.14 0.84 0.70];
end
