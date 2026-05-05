%% Plot Experimental Response: y(t), r(t) and u(t)

% Load data
data = readmatrix('GrpBlacklines.txt', 'NumHeaderLines', 1);

% Extract columns
t_raw = data(:, 1);
y     = data(:, 2);   % y(t) Output
r     = data(:, 3);   % r(t) Setpoint
u     = data(:, 5);   % u(t) Input

% Shift time to start at t = 0
t = t_raw - t_raw(1);

%% Plot
figure;

% Top subplot: y(t) and r(t)
subplot(2, 1, 1);
plot(t, r, 'r--', 'LineWidth', 1.5, 'DisplayName', 'r(t) — Setpoint');
hold on;
plot(t, y, 'b',   'LineWidth', 1.5, 'DisplayName', 'y(t) — Output');
ylabel('Position');
title('System Response');
legend('Location', 'best');
grid on;
xlim([0, t(end)]);

% Bottom subplot: u(t)
subplot(2, 1, 2);
plot(t, u, 'k', 'LineWidth', 1.5, 'DisplayName', 'u(t) — Control Input');
ylabel('Control Input');
xlabel('Time (s)');
title('Control Signal');
legend('Location', 'best');
grid on;
xlim([0, t(end)]);