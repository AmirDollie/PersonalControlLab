%% Discrete Controller Stability Analysis
% Verify poles of G_inner(z) and G_outer(z) lie within |z| < 1

%% Define transfer functions
% G_inner(z) = (69.626z - 54.374) / (2z - 2)
num_inner = [69.626, -54.374];
den_inner = [2, -2];
G_inner = tf(num_inner, den_inner, 0.03);

% G_outer(z) = (32.111z^2 - 53.079z + 21.690) / (z^2 + 0.4z + 0.04)
num_outer = [32.111, -53.079, 21.690];
den_outer = [1, 0.4, 0.04];
G_outer = tf(num_outer, den_outer, 0.03);

%% Compute poles and zeros
poles_inner = roots(den_inner);
poles_outer = roots(den_outer);
zeros_inner = roots(num_inner);
zeros_outer = roots(num_outer);

fprintf('--- G_inner(z) ---\n');
fprintf('  Poles: '); disp(poles_inner.');
fprintf('  |poles|: '); disp(abs(poles_inner).');
fprintf('  Zeros: '); disp(zeros_inner.');

fprintf('--- G_outer(z) ---\n');
fprintf('  Poles: '); disp(poles_outer.');
fprintf('  |poles|: '); disp(abs(poles_outer).');
fprintf('  Zeros: '); disp(zeros_outer.');

fprintf('G_inner stable: %s\n', mat2str(all(abs(poles_inner) <= 1)));
fprintf('G_outer stable: %s\n', mat2str(all(abs(poles_outer) <  1)));

%% Plot z-plane
figure;
hold on;

% Unit circle
theta = linspace(0, 2*pi, 500);
plot(cos(theta), sin(theta), 'k--', 'LineWidth', 1.2, ...
    'DisplayName', 'Unit circle');

% Axes
xline(0, 'Color', [0.6 0.6 0.6]);
yline(0, 'Color', [0.6 0.6 0.6]);

% G_inner poles and zeros
plot(real(poles_inner), imag(poles_inner), 'bx', ...
    'MarkerSize', 12, 'LineWidth', 2.5, 'DisplayName', 'G_{inner} poles');
plot(real(zeros_inner), imag(zeros_inner), 'bo', ...
    'MarkerSize', 8,  'LineWidth', 2,   'DisplayName', 'G_{inner} zeros');

% G_outer poles and zeros
plot(real(poles_outer), imag(poles_outer), 'rx', ...
    'MarkerSize', 12, 'LineWidth', 2.5, 'DisplayName', 'G_{outer} poles');
plot(real(zeros_outer), imag(zeros_outer), 'rs', ...
    'MarkerSize', 8,  'LineWidth', 2,   'DisplayName', 'G_{outer} zeros');

% Annotate pole magnitudes
for k = 1:length(poles_inner)
    text(real(poles_inner(k)) + 0.03, imag(poles_inner(k)) + 0.05, ...
        sprintf('|z|=%.3f', abs(poles_inner(k))), ...
        'Color', 'b', 'FontSize', 9);
end
for k = 1:length(poles_outer)
    text(real(poles_outer(k)) + 0.03, imag(poles_outer(k)) + 0.05, ...
        sprintf('|z|=%.3f', abs(poles_outer(k))), ...
        'Color', 'r', 'FontSize', 9);
end

axis equal;
xlim([-1.5 1.5]); ylim([-1.5 1.5]);
grid on;
legend('Location', 'northwest', 'FontSize', 9);
title('z-Plane Pole-Zero Map: G_{inner}(z) and G_{outer}(z)');
xlabel('Real'); ylabel('Imaginary');