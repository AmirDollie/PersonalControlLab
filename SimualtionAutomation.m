%% AutomatedSpeedControllerTests.m
% Iterates over 5 plant cases, simulates SpeedControllerTests.slx,
% and plots all speed response curves on a single figure.
%
% ASSUMPTIONS:
%   - Simulink model: SpeedControllerTests.slx
%   - 1st order plant TF block path: as defined in BLOCK_PATH below
%   - To Workspace block outputs a timeseries variable: speed_out
%   - A_1..A_5 and tau_1..tau_5 already exist in base workspace

clear; clc; close all;

%% ---- User Configuration ------------------------------------------------

MODEL_NAME  = 'SpeedControllerTests';
BLOCK_PATH  = [MODEL_NAME, '/1st order approximation'];  % adjust if needed
SIM_TIME    = 10;                                         % seconds - adjust as needed

% Plant parameters - edit these to match your cases
% These can also be pre-assigned in the base workspace; 
% the script will use/overwrite them via assignin for safety
plantCases = cat(2, [1.517 1.32 0.593 0.288 1.460]', [1.076 2.650 0.242 0.112 1.15]'); %[A_i tau_i]
for i = 1:5
    A = plantCases(i, 1);
    tau = plantCases(i, 2);
    str_A = cat(2, 'A_', num2str(i));
    str_t = cat(2, 'tau_', num2str(i));
    assignin('base', str_A, A);
    assignin('base', str_t, tau);
end
A   = [A_1,   A_2,   A_3,   A_4,   A_5  ];   % numerator gains
tau = [tau_1, tau_2, tau_3, tau_4, tau_5 ];   % time constants

NUM_CASES = numel(A);

%% ---- Load and configure model ------------------------------------------

load_system(MODEL_NAME);
set_param(MODEL_NAME, 'StopTime',       num2str(SIM_TIME));
set_param(MODEL_NAME, 'FixedStep',      '0.0001');   % <-- reduce this for smoother plots

%% ---- Storage for results -----------------------------------------------

results(NUM_CASES) = struct('time', [], 'speed', [], 'label', '');

%% ---- Simulation loop ---------------------------------------------------

for i = 1:NUM_CASES

    fprintf('Running case %d/%d:  A = %.4f,  tau = %.4f\n', ...
             i, NUM_CASES, A(i), tau(i));

    % --- Update the TF block numerator and denominator coefficients ---
    % Numerator:   [A_i]        -> coefficients of A_i (static gain)
    % Denominator: [tau_i, 1]   -> coefficients of tau_i*s + 1
    set_param(BLOCK_PATH, ...
        'Numerator',   mat2str([A(i)]), ...
        'Denominator', mat2str([tau(i), 1]));

    % Also push values to base workspace so any Workspace-linked 
    % parameters stay consistent
    assignin('base', 'A_1',   A(i));
    assignin('base', 'tau_1', tau(i));

    % --- Run simulation --------------------------------------------------
    simOut = sim(MODEL_NAME, 'ReturnWorkspaceOutputs', 'on');

    % --- Extract timeseries from To Workspace block ----------------------
    ts = simOut.get('speed_out');   % timeseries object

    results(i).time  = ts.Time;
    results(i).speed = ts.Data;
    results(i).label = sprintf('Case %d: A=%.3g, \\tau=%.3g', i, A(i), tau(i));

end

fprintf('\nAll simulations complete.\n');

%% ---- Plot all responses ------------------------------------------------

figure('Name', 'Speed Controller - Plant Case Comparison', ...
       'NumberTitle', 'off', ...
       'Position', [100 100 900 550]);

hold on; grid on; box on;

colors = lines(NUM_CASES);   % distinct colors for each case

for i = 1:NUM_CASES
    plot(results(i).time, results(i).speed, ...
         'Color',     colors(i,:), ...
         'LineWidth', 2, ...
         'DisplayName', results(i).label);
end

xlabel('Time (s)',          'FontSize', 12);
ylabel('Simulated Speed (V)', 'FontSize', 12);
title('Speed Response - All Plant Cases', 'FontSize', 14);
legend('Location', 'best', 'FontSize', 10);
hold off;

%% ---- Clean up ----------------------------------------------------------

% Restore original nominal plant (case 1) after all tests
set_param(BLOCK_PATH, ...
    'Numerator',   mat2str([A(1)]), ...
    'Denominator', mat2str([tau(1), 1]));

save_system(MODEL_NAME);
close_system(MODEL_NAME);