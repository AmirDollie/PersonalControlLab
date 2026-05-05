function [A_avg, tau_avg, results] = FirstOrderParamsLSR(varargin)

nTests = nargin;

results = zeros(nTests,2);

for k = 1:nTests

    test = varargin{k};

    x = IntegralLMS(test);

    a0 = x(1);
    b0 = x(2);

    tau = 1/a0;
    A = b0/a0;

    results(k,:) = [A tau];

end

A_avg = mean(results(:,1));
tau_avg = mean(results(:,2));

end