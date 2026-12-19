%% Palette (SDU)
accent0   = [224 126  60]/255;   % #E07E3C – SDU orange (data)
accent1   = [221 203 164]/255;   % #DDCBA4 – SDU beige (grid, line)
textColor = [0.15 0.15 0.17];    % titles
subColor  = textColor;    % labels, ticks, subtitle
%subColor  = [0.45 0.45 0.48];    % labels, ticks, subtitle

% Signal colors (shared between scatter points and Hlin lines)
color_1 = [224 126  60]/255;   % #E07E3C – Orange
color_2 = [120 157  74]/255;   % #789D4A – Green
color_3 = [225 187 180]/255;   % #E1BBB4 – Rose
color_4 = [208  90  87]/255;   % #D05A57 – Red

% Supply voltage used for the sensitivity measurements
U_B = 7.5; % [V]

% One color per folder/data series (wraps if more than 4 folders are listed)
folderColors = {color_1, color_2, color_3, color_4};

%% Loop over the listed folders in data/hyst_sweep_cl and plot each
% Each entry is {folderName, [plotSignal1 plotSignal2 plotSignal3]}: the
% logical triplet says whether that signal should be plotted for this folder.
sweepRoot = "data/hyst_sweep_cl";
folderNames = {
    {"commercial", [true false false]}
    {"commercial_reverse", [true false false]}
    };

%% Shared figures: data from every listed folder is plotted into these two
figLin = figure('Color', 'w', 'Position', [150 150 1000 620]);
hold on
linHandles = gobjects(0);
linLabels = {};

figSens = figure('Color', 'w', 'Position', [150 150 1000 620]);
hold on
sensHandles = gobjects(0);
sensLabels = {};

seriesColorCounter = 0; % advances once per plotted (folder, signal) series

for k = 1:numel(folderNames)
    folderEntry = folderNames{k};
    folderName = folderEntry{1};
    plotMask = folderEntry{2};
    folderPath = fullfile(sweepRoot, folderName);
    forwardFile = fullfile(folderPath, "forward.csv");
    reverseFile = fullfile(folderPath, "reverse.csv");
    if ~isfile(forwardFile) || ~isfile(reverseFile)
        continue
    end

    % Én farve per plottet (mappe, signal)-serie, så ingen to aktive serier
    % i figuren deler farve (cykler igennem folderColors hvis der er flere
    % aktive serier end farver)
    seriesColor = cell(1, 3);
    for i_color = 1:3
        if plotMask(i_color)
            seriesColorCounter = seriesColorCounter + 1;
            seriesColor{i_color} = folderColors{mod(seriesColorCounter-1, numel(folderColors)) + 1};
        end
    end

    % Tykkelses-label til legend, ud fra mappenavnets præfiks
    if startsWith(folderName, "30_")
        thicknessLabel = "30nm";
    elseif startsWith(folderName, "40_")
        thicknessLabel = "40nm";
    else
        thicknessLabel = folderName;
    end

    % Sensornavne for denne mappe, fra csv-headeren (kolonne 3-5)
    sensorOpts = detectImportOptions(forwardFile);
    sensorNames = sensorOpts.VariableNames(3:5);
    name_1 = sensorNames{1};
    name_2 = sensorNames{2};
    name_3 = sensorNames{3};

    %% Load data file
    data_forward = readmatrix(forwardFile);
    % Brug sweepets første punkt (0-strøms målingen) som offset for denne retning
    offset_1_forward = data_forward(1, 3);
    offset_2_forward = data_forward(1, 4);
    offset_3_forward = data_forward(1, 5);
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

    data_reverse = readmatrix(reverseFile);
    % Brug sweepets første punkt (0-strøms målingen) som offset for denne retning
    offset_1_reverse = data_reverse(1, 3);
    offset_2_reverse = data_reverse(1, 4);
    offset_3_reverse = data_reverse(1, 5);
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

    %% Linear range
    % Start med forward
    [Hr_plus_1, Ur_plus_1] = find_linear_range(H_y_1_forward, sig_1_forward);
    [Hr_plus_2, Ur_plus_2] = find_linear_range(H_y_2_forward, sig_2_forward);
    [Hr_plus_3, Ur_plus_3] = find_linear_range(H_y_3_forward, sig_3_forward);

    [Hr_minus_1, Ur_minus_1] = find_linear_range(H_y_1_reverse, sig_1_reverse);
    [Hr_minus_2, Ur_minus_2] = find_linear_range(H_y_2_reverse, sig_2_reverse);
    [Hr_minus_3, Ur_minus_3] = find_linear_range(H_y_3_reverse, sig_3_reverse);

    Hlin_plus_1 = abs(Hr_plus_1);
    Hlin_plus_2 = abs(Hr_plus_2);
    Hlin_plus_3 = abs(Hr_plus_3);

    Hlin_minus_1 = abs(Hr_minus_1);
    Hlin_minus_2 = abs(Hr_minus_2);
    Hlin_minus_3 = abs(Hr_minus_3);

    Hlin_1 = min(Hlin_plus_1, Hlin_minus_1);
    Hlin_2 = min(Hlin_plus_2, Hlin_minus_2);
    Hlin_3 = min(Hlin_plus_3, Hlin_minus_3);

    fprintf('%s:\n', folderPath);
    fprintf('  %s: Hlin = %.4g (Hlin+ = %.4g, Hlin- = %.4g)\n', name_1, Hlin_1, Hlin_plus_1, Hlin_minus_1);
    fprintf('  %s: Hlin = %.4g (Hlin+ = %.4g, Hlin- = %.4g)\n', name_2, Hlin_2, Hlin_plus_2, Hlin_minus_2);
    fprintf('  %s: Hlin = %.4g (Hlin+ = %.4g, Hlin- = %.4g)\n', name_3, Hlin_3, Hlin_plus_3, Hlin_minus_3);

    %% Sensitivity
    % Lineært fit gennem de første 7 datapunkter (inkl. H~0) for hver retning
    [S0_plus_1, p_plus_1] = find_sensitivity(H_y_1_forward, sig_1_forward, U_B);
    [S0_plus_2, p_plus_2] = find_sensitivity(H_y_2_forward, sig_2_forward, U_B);
    [S0_plus_3, p_plus_3] = find_sensitivity(H_y_3_forward, sig_3_forward, U_B);

    [S0_minus_1, p_minus_1] = find_sensitivity(H_y_1_reverse, sig_1_reverse, U_B);
    [S0_minus_2, p_minus_2] = find_sensitivity(H_y_2_reverse, sig_2_reverse, U_B);
    [S0_minus_3, p_minus_3] = find_sensitivity(H_y_3_reverse, sig_3_reverse, U_B);

    fprintf('  %s: S0+ = %.4g, S0- = %.4g [mV/V/(A/m)]\n', name_1, S0_plus_1, S0_minus_1);
    fprintf('  %s: S0+ = %.4g, S0- = %.4g [mV/V/(A/m)]\n', name_2, S0_plus_2, S0_minus_2);
    fprintf('  %s: S0+ = %.4g, S0- = %.4g [mV/V/(A/m)]\n', name_3, S0_plus_3, S0_minus_3);

    %% Per-folder data, shared by both figures
    sigForward = {sig_1_forward, sig_2_forward, sig_3_forward};
    sigReverse = {sig_1_reverse, sig_2_reverse, sig_3_reverse};
    HForward = {H_y_1_forward, H_y_2_forward, H_y_3_forward};
    HReverse = {H_y_1_reverse, H_y_2_reverse, H_y_3_reverse};
    names = {name_1, name_2, name_3};
    HlinPlus = [Hlin_plus_1, Hlin_plus_2, Hlin_plus_3];
    HlinMinus = [Hlin_minus_1, Hlin_minus_2, Hlin_minus_3];
    HrPlus = [Hr_plus_1, Hr_plus_2, Hr_plus_3];
    UrPlus = [Ur_plus_1, Ur_plus_2, Ur_plus_3];
    HrMinus = [Hr_minus_1, Hr_minus_2, Hr_minus_3];
    UrMinus = [Ur_minus_1, Ur_minus_2, Ur_minus_3];
    pPlus = {p_plus_1, p_plus_2, p_plus_3};
    pMinus = {p_minus_1, p_minus_2, p_minus_3};
    S0Plus = [S0_plus_1, S0_plus_2, S0_plus_3];
    S0Minus = [S0_minus_1, S0_minus_2, S0_minus_3];

    %% Figure 1: Linear range
    figure(figLin);
    for i = 1:3
        if ~plotMask(i)
            continue
        end
        h = scatter(HForward{i}, sigForward{i}, 200, seriesColor{i}, 'x', 'LineWidth', 3);
        scatter(HReverse{i}, sigReverse{i}, 200, seriesColor{i}, 'x', 'LineWidth', 3)

        % Linear range boundaries (dashed, same color as the series)
        xline(HlinPlus(i), '--', 'Color', seriesColor{i}, 'LineWidth', 3)
        xline(-HlinMinus(i), '--', 'Color', seriesColor{i}, 'LineWidth', 3)

        % Reference line (0,0) -> (Hr, u(Hr)) that decided Hlin+ / Hlin- (dotted)
        plot([0 HrPlus(i)], [0 UrPlus(i)], ':', 'Color', seriesColor{i}, 'LineWidth', 2)
        plot([0 HrMinus(i)], [0 UrMinus(i)], ':', 'Color', seriesColor{i}, 'LineWidth', 2)

        nameEsc = regexprep(names{i}, '_(\w+)', '_{$1}'); % brace the subscript, e.g. a_10 -> a_{10}
        linHandles(end+1) = h; %#ok<SAGROW>
        linLabels{end+1} = sprintf('%s: %s (H_{lin+} = %.3g, H_{lin-} = %.3g)', thicknessLabel, nameEsc, HlinPlus(i), HlinMinus(i)); %#ok<SAGROW>
    end

    %% Figure 2: Sensitivity (first 10 points in each direction)
    figure(figSens);
    for i = 1:3
        if ~plotMask(i)
            continue
        end
        g = plotSensitivityPoints(HForward{i}, sigForward{i}, seriesColor{i}, 200);
        plotSensitivityPoints(HReverse{i}, sigReverse{i}, seriesColor{i}, 200);

        % Sensitivity fit line, drawn out to the last of the first 10
        % points shown in each direction
        H10_plus = HForward{i}(min(10, numel(HForward{i})));
        H10_minus = HReverse{i}(min(10, numel(HReverse{i})));
        plot([0 H10_plus], polyval(pPlus{i}, [0 H10_plus]), '-', 'Color', seriesColor{i}, 'LineWidth', 3)
        plot([0 H10_minus], polyval(pMinus{i}, [0 H10_minus]), '-', 'Color', seriesColor{i}, 'LineWidth', 3)

        nameEsc = regexprep(names{i}, '_(\w+)', '_{$1}'); % brace the subscript, e.g. a_10 -> a_{10}
        sensHandles(end+1) = g; %#ok<SAGROW>
        sensLabels{end+1} = sprintf('%s: %s (S_{0+} = %.3g, S_{0-} = %.3g)', thicknessLabel, nameEsc, S0Plus(i), S0Minus(i)); %#ok<SAGROW>
    end
end

%% Finalize Figure 1: Linear range
figure(figLin);
hold off
legend(linHandles, linLabels, ...
    'Location', 'northwest', 'FontSize', 20, 'TextColor', textColor, ...
    'Box', 'on', 'EdgeColor', accent0, 'LineWidth', 2, 'Color', 'w', ...
    'Interpreter', 'tex')
styleAxes(gca, textColor, subColor, accent1)
title('Linear range')
subtitle('Sensor signal vs. applied field')
xlabel('H [A/m]')
ylabel('U_A [mV]')

%% Finalize Figure 2: Sensitivity
figure(figSens);
hold off
legend(sensHandles, sensLabels, ...
    'Location', 'northwest', 'FontSize', 20, 'TextColor', textColor, ...
    'Box', 'on', 'EdgeColor', accent0, 'LineWidth', 2, 'Color', 'w', ...
    'Interpreter', 'tex')
styleAxes(gca, textColor, subColor, accent1)
title('Sensitivity')
subtitle('First 10 points per direction (filled = used in fit)')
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
ax.Title.FontSize = 24;
ax.Title.FontWeight = 'bold';
ax.Title.Color = textColor;
ax.Subtitle.FontSize = 18;
ax.Subtitle.Color = subColor;
% Axis labels
ax.XLabel.FontSize = 32;
ax.YLabel.FontSize = 32;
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

%% Find lineært område for ét sweep (en retning: H>=0 eller H<=0)
function [Hr_best, Ur_best] = find_linear_range(H, u)
% Linjen fra (0,0) til (Hr, u(Hr)) bruges som reference; epsilon(H) =
% (u(H) - u(Hr)*H/Hr) / u(Hr). Hr_best er det Hr (med fortegn) hvor |Hr|
% er størst, og epsilon er <= 5% for alle punkter mellem 0 og Hr. Ur_best
% er u(Hr_best), så linjen (0,0) -> (Hr_best, Ur_best) kan plottes. Fuldt
% scan: hver kandidat Hr tjekkes uafhængigt, så en senere kandidat kan
% være gyldig, selvom en tidligere (mindre) kandidat ikke var det.
Habs = abs(H);
[Habs, order] = sort(Habs);
Hs = H(order);
us = u(order);
n = numel(Hs);
Hr_best = 0;
Ur_best = 0;
for k = 2:n
    Hr = Hs(k);
    Ur = us(k);
    if Ur == 0
        continue
    end
    valid = true;
    for j = 1:k
        pred = Ur * Hs(j) / Hr;
        epsilon = (us(j) - pred) / Ur;
        if abs(epsilon) > 0.016
            valid = false;
            break
        end
    end
    if valid && Habs(k) > abs(Hr_best)
        Hr_best = Hr;
        Ur_best = Ur;
    end
end
end

%% Find sensitivitet S0 for ét sweep (en retning: H>=0 eller H<=0)
function [S0, p] = find_sensitivity(H, u, U_B)
% Lineært fit (frit intercept) gennem de første 7 punkter (sorteret efter
% |H|, inkl. H~0-punktet). S0 er den numeriske hældning divideret med
% forsyningsspændingen U_B. p er polyfit-koefficienterne, så fit-linjen
% kan genskabes med polyval(p, H).
Habs = abs(H);
[~, order] = sort(Habs);
Hs = H(order);
us = u(order);
n = min(7, numel(Hs));
p = polyfit(Hs(1:n), us(1:n), 1);
S0 = abs(p(1)) / U_B;
end

%% Plot de første 10 punkter (sorteret efter |H|) af ét sweep: fyldte
%% cirkler for de første 7 (brugt til sensitivitetsfit), tomme for resten
function h = plotSensitivityPoints(H, u, color, markerSize)
Habs = abs(H);
[~, order] = sort(Habs);
Hs = H(order);
us = u(order);
nShow = min(10, numel(Hs));
nFit = min(7, nShow);
h = scatter(Hs(1:nFit), us(1:nFit), markerSize, color, 'o', 'filled', 'LineWidth', 2);
if nShow > nFit
    scatter(Hs(nFit+1:nShow), us(nFit+1:nShow), markerSize, color, 'o', 'LineWidth', 2)
end
end
