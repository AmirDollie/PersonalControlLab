function [t_sync,u_sync_all, w_sync_all] = Normalise_and_Synchronise(varargin)
%UNTITLED4 Summary of this function goes here
%   Detailed explanation goes here
    n_before = 0;
    n_after  = 140;
    Ts = 0.1;            
    N = n_before+n_after+1;

    nTests = nargin;
    w_sync_all = zeros(N,nTests);
    u_sync_all = zeros(N,nTests);

    % Normalize and synchronize each test
    for i = 1:nTests
        test = varargin{i};
        t = test(:,1);
        u = test(:,2);
        w = test(:,3);

        %Detect step and step amplitude
        [~, idx] = max(abs(diff(u)));
        idx = idx + 1;

        %Shift and normalise
        u = u-u(1);
        w = w - mean(w(1:idx-n_before));
        step_amp = u(end)-u(1);
        u = u/step_amp;
        w = w/step_amp;

        
        %Window around step
        range = (idx-n_before):(idx+n_after);
        t_sync = (0:N-1)'*Ts;
        w_sync = w(range);
        u_sync = u(range);
                
        w_sync_all(:,i) = w_sync;
        u_sync_all(:,i) = u_sync;
    end
end