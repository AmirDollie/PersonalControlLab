plantCases = cat(2, [1.517 1.32 0.593 0.288 1.460]', [1.076 2.650 0.242 0.112 1.15]'); %[A_i tau_i]
for i = 1:5
    A = plantCases(i, 1);
    tau = plantCases(i, 2);
    str_A = cat(2, 'A_', num2str(i));
    str_t = cat(2, 'tau_', num2str(i));
    assignin('base', str_A, A);
    assignin('base', str_t, tau);
end
%P0 = tf(plantCases(1,1), [plantCases(1, 2) 1]);
s = tf('s'); 
% Define plant family: p(1,1,i) = A/(tau*s + 1)
p(1,1,1) = 1.517/(1.076*s + 1);   % Light disc NOMINAL SISO input
p(1,1,2) = 1.320/(2.650*s + 1);   % Heavy disc
p(1,1,3) = 0.593/(0.242*s + 1);   % Light brake
p(1,1,4) = 0.288/(0.112*s + 1);   % Heavy brake
p(1,1,5) = 1.460/(1.150*s + 1);   % Stress test
p = reshape(p, [1 1 5]);   % make it a 1x1x5 LTI array (or use stack(plants))


function [zeta, wn, wbw, PM, GM, Mr] = time2freq_specs(Ts, Mp)

    % Solve damping ratio from overshoot
    zeta = sqrt( log(Mp)^2 / (pi^2 + log(Mp)^2 )); %lower spec
    % Phase margin approximation
    PM = atan((2*zeta) / sqrt(-2*zeta^2 + sqrt(1 + 4*zeta^4))) * 180/pi; %lower spec
    %PM (in degrees) = zeta*100
    % if PM<=50
    %     zeta = 0.55;
    %     PM = atan((2*zeta) / sqrt(-2*zeta^2 + sqrt(1 + 4*zeta^4))) * 180/pi; %lower spec
    % end

    % Natural frequency from settling time (2% criterion)
    wn = 4 / (zeta * Ts); %low bnd spec

    % Bandwidth relation (second-order system)
    wbw = wn * sqrt(1 - 2*zeta^2 + sqrt(4*zeta^4 - 4*zeta^2 + 2)); %think 

    % Gain margin requirement
    GM = 6; % dB (standard QFT robustness requirement)

    % Resonance peak
    Mr = 1 / (2*zeta*sqrt(1 - zeta^2)); %linear gain magin lower spec
end

% Define sampling time and percentage overshoot
Ts = 1.5; % Example value for sampling time
Mp = 0.25; % Example value for percentage overshoot

% Calculate frequency specifications
[zeta, wn, wbw, PM, ~, ~] = time2freq_specs(Ts, Mp)
%mr_dB = 20*log10(abs(Mr));
% Desired closed-loop TF
Mcircle = pmToMcircle(PM);

Tdes = tf(wn^2, [1 2*zeta*wn wn^2]);
Sdes = 1-Tdes;
% Design frequencies
w = [0.1, 0.5, 1, wn, wbw]%, 50, 100];
% Compute bounds from desired system
%Forces the system to be below Tdes(wi) ie cannot resonate/OS any more
W_s = squeeze(abs(freqresp(Sdes, w)))'; % essentially: ws = [|Tdes(j*w1)|, |Tdes(j*w2)|, ..., |Tdes(j*wN)|];

w = [w 30 60 90 120]
W_s = [W_s ,Mcircle, Mcircle, Mcircle, Mcircle];
% ws = [w_mags(1),w_mags(1),w_mags(1),w_mags(1),w_mags(2)]%,Mr, Mr]
ws_dB = 20*log10(W_s)
% QFT bounds
nom = 1;
bnd = sisobnds(2, w, W_s, p, [], nom);   % [] for R (no non-parametric uncertainty)

% Plot + design
plotbnds(bnd)
lpshape(w, bnd, p(1,1,1))