function M = pmToMcircle(PM_deg)
% PMTOMCIRCLE  Find the M-circle (closed-loop magnitude contour) on the
%              Nichols chart that intersects the 0 dB open-loop gain axis
%              at a specified phase margin.
%
%  INPUTS:
%    PM_deg  - Phase margin in degrees (e.g. 45)
%
%  OUTPUTS:
%    M       - Closed-loop magnitude (linear) of the intersecting M-circle
%
%  The 0 dB axis intersection occurs at open-loop phase:
%    phi = -(180 - PM) degrees
%
%  At |L|=1, M = 1 / (2 * |cos(phi/2)|)
%
%  Example:
%    M = pmToMcircle(45);
%    fprintf('PM = 45 deg corresponds to M-circle: %.4f (%.2f dB)\n', M, 20*log10(M));

    % Phase at 0dB crossing on Nichols chart (degrees and radians)
    phi_deg = -(180 - PM_deg);          % e.g. PM=45 -> phi = -135 deg
    phi_rad = phi_deg * pi / 180;

    % M-circle magnitude from closed form
    M = 1 / (2 * abs(cos(phi_rad / 2)));

    fprintf('Phase Margin : %g deg\n',          PM_deg);
    fprintf('0dB crossing phase : %g deg\n',    phi_deg);
    fprintf('M-circle magnitude : %.4f (%.3f dB)\n', M, 20*log10(M));
end