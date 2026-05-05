clc
clear
close all

%% Parameters
n_before = 1;
n_after  = 140;
Ts = 0.1;            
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
    
    %% Synchronized raw plots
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
    
    %% Average, smooth and interpolate
    w_average = mean(w_sync_all,2);
    
    %Smooth w/ Savitzky-Golay
    w_smooth = sgolayfilt(w_average,sgolay_order,sgolay_window);
    
    %Compute A and tau
    A = mean(w_smooth(end-10:end)) - w_smooth(1);  % average final 10 samples - IC
    target = w_smooth(1) + 0.632*A;               % 63.2% target
    
    [~, idx_tau] = min(abs(w_smooth - target));
    tau = t_sync(idx_tau);
    
    %Interpolate 
    time_fine = 0:dt_fine:t_sync(end);
    w_fine = interp1(t_sync,w_smooth,time_fine,'spline');
    
    %Shift to zero IC
    w_fine = w_fine - w_fine(1);
    
    %% Plot interpolated & smoothed
    figure
    plot(time_fine,w_fine,'LineWidth',2)
    hold on; grid on
    
    yline(A,'r--','LineWidth',2)       
    xline(tau,'g--','LineWidth',2)    
    plot(tau,0.632*A,'ko','MarkerFaceColor','k') 
    xlabel('Time (s)')
    ylabel('Motor Velocity')
    title(['Servo Motor Step Response (Smoothed): ', test_name])
    legend('Interpolated Response','Final Value A','Time Constant \tau','63.2% Point')
    
    %% Save results
    A_vals(k) = A;
    tau_vals(k) = tau;
    
end

%% Display A and tau for all sets
for k = 1:size(test_sets,1)
    fprintf('%s: A = %.3f, tau = %.3f s\n', test_sets{k,1}, A_vals(k), tau_vals(k));
end