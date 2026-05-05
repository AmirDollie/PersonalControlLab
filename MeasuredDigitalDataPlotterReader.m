        %% Plot Experimental Response: y(t) and r(t)
data = readmatrix('Group6TestShifted.txt', 'NumHeaderLines', 1);
t_raw = data(:, 1);
y     = data(:, 2);
r     = data(:, 3);
t     = t_raw - t_raw(1);
t_split1 = 30;
idx1 = t <= t_split1;
idx2 = t >= t_split1;

%% Colours & style
c_r    = [0.85 0.15 0.15];
c_y    = [0.10 0.35 0.75];
c_reg1 = [0.75 0.88 1.00];
c_reg2 = [1.00 0.88 0.70];
lw     = 1.5;
yLims  = [min(y)-0.5, max(y)+0.5];

%% ── Compute step metrics ──────────────────────────────────────────────
t1  = t(idx1);
y1  = y(idx1);
r1  = r(idx1);
tol = 0.02;

% Detect step transition times from r(t)
dr        = abs(diff(r1));
stepTimes = t1(find(dr > 1) + 1);

% Define each step window, start, end, and setpoint values
steps(1).t_start = stepTimes(1);
steps(1).t_end   = stepTimes(2) - 0.1;
steps(1).r_start = 0;
steps(1).r_final = 5;
steps(1).label   = 'Step 1 (0 -> +5)';

steps(2).t_start = stepTimes(2);
steps(2).t_end   = stepTimes(3) - 0.1;
steps(2).r_start = 5;
steps(2).r_final = -5;
steps(2).label   = 'Step 2 (+5 -> -5)';

steps(3).t_start = stepTimes(3);
steps(3).t_end   = t1(end);
steps(3).r_start = -5;
steps(3).r_final = 5;
steps(3).label   = 'Step 3 (-5 -> +5)';

fprintf('%-20s  %8s  %8s\n', 'Step', '%OS', 'Ts (2%)');
fprintf('%s\n', repmat('-', 1, 42));

for k = 1:3
    mask     = t1 >= steps(k).t_start & t1 <= steps(k).t_end;
    t_seg    = t1(mask) - steps(k).t_start;   % re-zero to step start
    y_seg    = y1(mask);
    r_fin    = steps(k).r_final;
    r_start  = steps(k).r_start;
    step_amp = abs(r_fin - r_start);

    % Peak overshoot relative to step amplitude
    if r_fin > r_start
        pk = max(y_seg);
    else
        pk = min(y_seg);
    end
    OS_pct = 100 * abs(pk - r_fin) / step_amp;

    % 2% settling band relative to step amplitude
    band_lo = r_fin - tol * step_amp;
    band_hi = r_fin + tol * step_amp;
    outside = t_seg(y_seg < band_lo | y_seg > band_hi);
    if isempty(outside)
        t_settle = 0;
    else
        t_settle = outside(end);
    end

    fprintf('%-20s  %7.2f%%  %7.2f s\n', steps(k).label, OS_pct, t_settle);
end

%% ── Figure ────────────────────────────────────────────────────────────
figure('Color','w', 'Position', [100 80 960 820]);

%% ── Subplot 1: Full response ──────────────────────────────────────────
ax1 = subplot(3,1,1);
fill([0 t_split1 t_split1 0], [yLims(1) yLims(1) yLims(2) yLims(2)], ...
    c_reg1, 'EdgeColor','none', 'FaceAlpha', 0.7, 'HandleVisibility','off'); hold on;
fill([t_split1 t(end) t(end) t_split1], [yLims(1) yLims(1) yLims(2) yLims(2)], ...
    c_reg2, 'EdgeColor','none', 'FaceAlpha', 0.7, 'HandleVisibility','off');
xline(t_split1, '-', 'Color', [0.2 0.2 0.2], 'LineWidth', 2.0, 'HandleVisibility','off');
plot(t, r, '--', 'Color', c_r, 'LineWidth', lw, 'DisplayName', 'r(t)  Setpoint');
plot(t, y,  '-', 'Color', c_y, 'LineWidth', lw, 'DisplayName', 'y(t)  Output');
ylim(yLims); xlim([0 t(end)]);
ylabel('Position'); title('Full Experimental Response');
legend('Location','northeast','FontSize',8);
grid on; box on;

%% ── Subplot 2: Step response (0 – 30 s) ──────────────────────────────
ax2 = subplot(3,1,2);
fill([0 t_split1 t_split1 0], [yLims(1) yLims(1) yLims(2) yLims(2)], ...
    c_reg1, 'EdgeColor','none', 'FaceAlpha', 0.7, 'HandleVisibility','off'); hold on;
plot(t1, r1, '--', 'Color', c_r, 'LineWidth', lw, 'DisplayName', 'r(t)  Setpoint');
plot(t1, y1,  '-', 'Color', c_y, 'LineWidth', lw, 'DisplayName', 'y(t)  Output');
xlim([0 t_split1]); ylim(yLims);
ylabel('Position'); title('Step Response  (0 – 30 s)');
legend('Location','northeast','FontSize',8);
grid on; box on;

%% ── Subplot 3: Disturbance rejection (30 s – end) ────────────────────
ax3 = subplot(3,1,3);
t3     = t(idx2) - t_split1;
yLims3 = [min(y(idx2))-0.3, max(y(idx2))+0.5];
fill([0 t3(end) t3(end) 0], [yLims3(1) yLims3(1) yLims3(2) yLims3(2)], ...
    c_reg2, 'EdgeColor','none', 'FaceAlpha', 0.7, 'HandleVisibility','off'); hold on;
plot(t3, r(idx2), '--', 'Color', c_r, 'LineWidth', lw, 'DisplayName', 'r(t)  Setpoint');
plot(t3, y(idx2),  '-', 'Color', c_y, 'LineWidth', lw, 'DisplayName', 'y(t)  Output');
xlim([0 t3(end)]); ylim(yLims3);
ylabel('Position'); xlabel('Time (s)');
title('Disturbance Rejection  (30 s – end,  t re-zeroed)');
legend('Location','northeast','FontSize',8);
grid on; box on;

%% Tighten layout
set([ax1 ax2 ax3], 'FontSize', 9);
set(gcf, 'PaperPositionMode', 'auto');