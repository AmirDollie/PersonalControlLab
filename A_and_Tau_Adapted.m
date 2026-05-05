clc
clear
close all

%% Parameters
n_before = 1;
n_after  = 140;
Ts = 0.1;             %100ms known sampling
N = n_before+n_after+1;
dt_fine = 0.001;      
sgolay_order = 3;
sgolay_window = 21;  

%% Define test sets 
test_sets = {
    'Heavy Disk',   {'ServoMotorData/ServoMotorData_H1.CSV', 'ServoMotorData/ServoMotorData_H2.CSV', 'ServoMotorData/ServoMotorData_H3.CSV'};
    'Light Brake',  {'ServoMotorData/ServoMotorData_LB1.CSV','ServoMotorData/ServoMotorData_LB2.CSV','ServoMotorData/ServoMotorData_LB3.CSV'};
    'Heavy Brake',  {'ServoMotorData/ServoMotorData_HB1.CSV','ServoMotorData/ServoMotorData_HB2.CSV','ServoMotorData/ServoMotorData_HB3.CSV'};
};

%% Loop over each test set
A_vals = zeros(size(test_sets,1),1);
tau_vals = zeros(size(test_sets,1),1);

for k = 1:size(test_sets,1)
    
    test_name = test_sets{k,1};
    files = test_sets{k,2};
    
    
    w_sync_all = zeros(N,3);
    
    figure; hold on; grid on;
    colors = {'r','b','k'};
    
    for i = 1:3
        %Load CSV
        data = readtable(files{i});
        t_n = data.TIME;
        step_n = data.ut_Input;
        w_n = data.Motor_Velocity;
        
        %Detect step
        [~, idx] = max(abs(diff(step_n)));
        idx = idx + 1;
        
        %Window around step
        range = (idx-n_before):(idx+n_after);
        t_sync = (0:N-1)'*Ts;     
        w_sync = w_n(range);
        
        
        w_sync_all(:,i) = w_sync;
        
        %Plot synchronized raw signals
        plot(t_sync,w_sync,colors{i},'LineWidth',1.5)
    end
    
    xlabel('Time (s)')
    ylabel('Motor Velocity')
    title(['Synchronized Step Responses: ', test_name])
    legend('Test 1','Test 2','Test 3')
    
    %% Average, normalize and smooth
    w_average = mean(w_sync_all,2);
    
    % Normalize
    step_amplitude = max(step_n(range)) - min(step_n(range)); 
    w_average = w_average / step_amplitude;
    
    %Smooth w/ Savitzky-Golay
    w_smooth = sgolayfilt(w_average,sgolay_order,sgolay_window);
    
    
    time_fine = 0:dt_fine:t_sync(end);
    w_fine = interp1(t_sync,w_smooth,time_fine,'spline');
    
    figure;
    plot(time_fine,w_fine,'LineWidth',2)
    grid on
    xlabel('Time (s)')
    ylabel('Interpolated Average Speed')
    title(['Smoothed & Interpolated Step Response: ', test_name])
    
    %% Compute A and tau
    y0 = w_fine(1);
    A = w_fine(end) - y0;         
    target = y0 + 0.632*A;
    
    [~, idx_tau] = min(abs(w_fine - target));
    tau = time_fine(idx_tau);
    
    
    A_vals(k) = A;
    tau_vals(k) = tau;
    
    
    hold on
    yline(y0+A,'r--','LineWidth',2)
    xline(tau,'g--','LineWidth',2)
    plot(tau,target,'ko','MarkerFaceColor','k')
    legend('Smoothed & Interpolated','Final Value A','Time Constant \tau','63.2% Point')
    
end

%% Display results
for k = 1:size(test_sets,1)
    fprintf('%s: A = %.3f, tau = %.3f s\n', test_sets{k,1}, A_vals(k), tau_vals(k));
end