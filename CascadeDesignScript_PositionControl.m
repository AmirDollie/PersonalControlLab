% ================================================
% CascadeDesignScript_PositionControl.m
% Position Regulating Loop - Updated Specs (Mp < 10%)
% ================================================

% 1. Plant Family (k_int uncertainty)
k_nom = 7.82;
k_values = k_nom + [-0.36, -0.18, 0, 0.18, 0.36];
k_values = sort(k_values);

zeta_plant = 0.4037;
wn_plant   = 4.9540;

s = tf('s');

p = tf(zeros(1,1,5));
for i = 1:5
    k = k_values(i);
    second_order = wn_plant^2 / (s^2 + 2*zeta_plant*wn_plant*s + wn_plant^2);
    p(1,1,i) = (k / s) * second_order;
end

nom = 3;   % nominal plant (k_int = 7.82)

% 2. New Specifications
Ts = 1.5;      % settling time (2%)
Mp = 0.10;     % overshoot < 10%

function [zeta, wn, wbw, PM, GM, Mr] = time2freq_specs(Ts, Mp)
    zeta = sqrt( log(Mp)^2 / (pi^2 + log(Mp)^2) );
    PM   = atan((2*zeta) / sqrt(-2*zeta^2 + sqrt(1 + 4*zeta^4))) * 180/pi;
    wn   = 4 / (zeta * Ts);                    % 2% settling
    wbw  = wn * sqrt(1 - 2*zeta^2 + sqrt(4*zeta^4 - 4*zeta^2 + 2));
    GM   = 6;      % dB
    Mr   = 1 / (2*zeta*sqrt(1 - zeta^2));
end

[zeta, wn, wbw, PM, ~, ~] = time2freq_specs(Ts, Mp);

disp(['Phase Margin : ' num2str(PM) ' deg']);
Mcircle = pmToMcircle(PM);   % should be ≈1.0218 as you saw
if 20*log10(Mcircle)<3
    Mcircle = 10^(3/20);
end

Tdes = tf(wn^2, [1 2*zeta*wn wn^2]);
Sdes = 1 - Tdes;

% 3. Design Frequencies + Performance Weights (FIXED LENGTH)
w = [0.1, 0.5, 1, wn, wbw,10,20, 30, 60, 90, 120]   % 9 frequencies

% Compute |Sdes(jw)| at the first 5 frequencies only
W_s_perf = squeeze(abs(freqresp(Sdes, w(1:5))))';

% Add M-circle robustness at high frequencies (last 4 points)
W_s = [W_s_perf, Mcircle, Mcircle,Mcircle, Mcircle, Mcircle, Mcircle];

% Check lengths (this should now be equal)
assert(length(W_s) == length(w), 'W_s and w must have the same length!');

ws_dB = 20*log10(W_s)

% 4. Compute QFT Bounds & Loop Shaping
bnd = sisobnds(2, w, W_s, p, [], nom);   % type 2 = robust performance

plotbnds(bnd)
lpshape(w, bnd, p(1,1,nom))

disp('Bounds computed successfully. Now shape the loop on the Nichols chart.')