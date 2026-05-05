function x = IntegralLMS(test, optionalNormalisation)
%UNTITLED9 Summary of this function goes here
%   Detailed explanation goes here
    arguments
        test double
        optionalNormalisation logical = true;
    end

    t = test(:,1);
    u = test(:,2);
    y = test(:,3);
    
    if optionalNormalisation
        u = u - u(1);
        k_input = u(end)-u(1);
        u = u/k_input;
    
        y = y-mean(y(1:30));
        y = y/k_input;
    end

    Iu = cumtrapz(t,u);
    Iy = cumtrapz(t,y);

    M = [-Iy Iu ones(length(t),1)];
    
    x = M \ y;
end