function main()
    folder = "ServoMotorData";
    regex_prefix = "ServoMotorData_";
    dataContainer = ReadSystemData(folder, regex_prefix);

    %1=time, 2 = angle, 3=input, 4 = speed;
    selecting = cat(1,repmat([1 3 4], 14,1), repmat([1 4 2], 2,1), [1 3 4]);
    tests = SelectSystemData(dataContainer, selecting);

    k_test1 = tests("k_alive");
    k_test2 = tests("k_dead");

    k_tests = {k_test1 k_test2};

    for i=1:length(k_tests)
        %-----------Define variables----
        test = k_tests{i};
        t = test(:,1);
        w = test(:,2);
        theta = test(:,3);

        % ----------For Plotting ----------
        if i==1
            figure;
            tiledlayout(length(k_tests), 4, "TileSpacing","compact");
        end
        % 1) Raw data
        nexttile
        plot(t,theta,'LineWidth',1.2); hold on; grid on;
        plot(t,w,'LineWidth',1.2);
        xlabel('Time');
        ylabel('Voltage');
        title(sprintf('Test %d:\n Raw Data of Speed to Output Angle',i));
        legend('Output Angle [V]','Speed [V]','Location','best');

        %interpolate this data
        tq = linspace(t(1), t(end), length(t)*5);
        w = interp1(t, w, tq);
        theta = interp1(t, theta, tq);
        % 1.1) Interpolated Data
        % nexttile
        % plot(tq,w,'LineWidth',1.2); hold on; grid on;
        % plot(tq,theta,'LineWidth',1.2);
        % xlabel('Time');
        % ylabel('Voltage');
        % title(sprintf('Test %d:\n Interpolated Data of Speed to Output Angle',i));
        % legend('Speed [V]','Output Angle [V]','Location','best');

        %constrain a region of ROI with good data from theta
        w_new = w(theta>-4); %w must be constrained first as theta will change
        theta = theta(theta>-4);
        w_new = w_new(theta<4);
        theta = theta(theta<4);

        % 2) Angle signal only
        nexttile
        plot(theta,'LineWidth',1.2); hold on; grid on;
        plot(w_new, 'LineWidth',1.2);
        xlabel('Sample');
        ylabel('\theta (Voltage)');
        title('Constrained and Joint ROI');
        legend('Output Angle [V]','Speed [V]','Location','best');

        %obtain the w at which each theta occurs
        mean(diff(tq))
        d_theta_dt = diff(theta)/mean(diff(tq));
        w_new = w_new(1:end-1);
        % 3) Derivative
        nexttile
        plot(d_theta_dt,'LineWidth',1.2); hold on; grid on;
        %plot(w_new, 'LineWidth',1.2);
        xlabel('Sample');
        title('Raw Angular Rate');
        legend('Output Angle Derivative [V/s]','Location','best')

        cln_d_theta = d_theta_dt(d_theta_dt>10);
        w_new = w_new(d_theta_dt>10);
        % Further analysis on the cleaned derivative
        k = cln_d_theta./w_new;
        mean_k = mean(k);
        std_k = std(k);

        % 4) Cleaned derivative
        nexttile
        plot(cln_d_theta,'LineWidth',1.2); hold on; grid on;
        xlabel('Sample');
        title(sprintf('Cleaned Angular Rate and Corresponding Speed \n (Yeilds: k = %.2f \\pm %.2f)',mean_k,std_k));
        legend('Output Angle Derivative [V/s]','Speed [V]','Location','best');

        % Display the mean and standard deviation of k for the current test
        fprintf('Test %d: Mean k = %.2f, Std k = %.2f\n', i, mean_k, std_k);
    end
    
    %% ID and Plotting of Normals Step Test
    [A, tau, results] = FirstOrderParamsLSR(tests("StepL1"), tests("StepL2"), tests("StepL3"));
    fprintf("For the step tests: A = %d, tau = %d .\n", A, tau);
    disp("From the following: [A tau] array");
    disp(results);    
    % Transfer function
    G_L = tf(A,[tau 1]);
    
    deadZoneEnd = 4.4;
    randomTest = tests("nonsense");

    %For simulink model
    assignin('base',"input_rand",[randomTest(:,1)-randomTest(1,1), randomTest(:,2)-deadZoneEnd]);
    assignin('base', "speed_rand", [randomTest(:,1)-randomTest(1,1), randomTest(:,3)]);
    assignin('base', "A",A);
    assignin('base', "tau", tau);

    u_ran = randomTest(:,2) - deadZoneEnd;
    w_ran = randomTest(:,3)-A*u_ran(1);
    t = randomTest(:,1);
    t = t - t(1);
    rand_test = [t, u_ran, w_ran];
    r=IntegralLMS(rand_test,false);
    1/r(1);
    r(2)/r(1);
    % Simulate response
    y = lsim(G_L,u_ran,t);
    
    % Plotting for Random Input test comparisons Zones
    figure;
    plot(t,u_ran,'--', 'DisplayName','Input')
    hold on
    plot(t,y,'LineWidth',1.5,'DisplayName','Simulated Output')
    plot(t, w_ran, 'LineWidth',1.5, 'DisplayName', 'Actual Output')
    title("Stress Test of System Identification Against Arbitrary Input to Output Speed");
    xlabel('Time [s]')
    ylabel('Signal [V]')
    legend
    grid on

    %Getting RMS
    rmse = sqrt(mean((w_ran-y).^2));
    disp(["RMS of Test: ", rmse]);

    %% Plotting for comparisons ofor normal step test
    %tiledlayout(2,2,"TileSpacing","loose");
    [t_sync, u_sync, w_sync] = Normalise_and_Synchronise(tests("StepL1"), tests("StepL2"), tests("StepL3"));
    y = lsim(G_L,u_sync(:,1),t_sync);
    %nexttile;
    figure;
    plot(t_sync, y, 'LineWidth',1.7,'DisplayName','Simulated Response'); hold on;
    for i=1:3
        plot(t_sync, w_sync(:,i),'LineWidth',0.8, 'DisplayName', ['Test ' num2str(i) ' Speed']);

        %Getting RMS
        rmse = sqrt(mean((w_sync(:,i)-y).^2));
        disp(["RMS of Test: ", rmse/A]);
    end
    plot(t_sync, u_sync(:,1), 'LineWidth',1.5,'DisplayName','Positional Input Step');
    annotate_line(A,'h',['A = ' num2str(A)],'k','--');
    annotate_line(tau,'v',['\tau = ' num2str(tau)],'k','--');
    title("Step Reponse Curves for a Light Disk");
    xlabel("Time [s]");
    ylabel("Voltage Signal [V]");
    legend();
    grid on;
    hold off;
        
    %% Identity and Plotting of Light Brake Tests
    [A, tau, results] = FirstOrderParamsLSR(tests("LB1"), tests("LB2"), tests("LB3"));
    fprintf("For the light brake step tests: A = %d, tau = %d .\n", A, tau);
    disp("From the following: [A tau] array");
    disp(results);
    G_LB = tf(A,[tau 1]);

    [t_sync, u_sync, w_sync] = Normalise_and_Synchronise(tests("LB1"), tests("LB2"), tests("LB3"));
    y = lsim(G_LB,u_sync(:,1),t_sync);
    %nexttile;
    figure;
    plot(t_sync, y, 'LineWidth',1.7,'DisplayName','Simulated Response'); hold on;
    for i=1:3
        plot(t_sync, w_sync(:,i),'LineWidth',0.8, 'DisplayName', ['Test ' num2str(i) ' Speed']);
        %Getting RMS
        rmse = sqrt(mean((w_sync(:,i)-y).^2));
        disp(["RMS of Test: ", rmse/A]);
    end
    plot(t_sync, u_sync(:,1), 'LineWidth',1.5,'DisplayName','Positional Input Step');
    annotate_line(A,'h',['A = ' num2str(A)],'k','--');
    annotate_line(tau,'v',['\tau = ' num2str(tau)],'k','--');
    title("Step Reponse Curves for a Light Brake");
    xlabel("Time [s]");
    ylabel("Voltage Signal [V]");
    legend();
    grid on;
    hold off;

    %% ID and plotting for Heavy Disk

    [A, tau, results] = FirstOrderParamsLSR(tests("H1"), tests("H2"), tests("H3"));
    fprintf("For the heavy disk step tests: A = %d, tau = %d .\n", A, tau);
    disp("From the following: [A tau] array");
    disp(results);
    G_H = tf(A,[tau 1]);
    
    [t_sync, u_sync, w_sync] = Normalise_and_Synchronise(tests("H1"), tests("H2"), tests("H3"));
    y = lsim(G_H,u_sync(:,1),t_sync);
    %nexttile;
    figure;
    plot(t_sync, y, 'LineWidth',1.7,'DisplayName','Simulated Response'); hold on;
    for i=1:3
        plot(t_sync, w_sync(:,i),'LineWidth',0.8, 'DisplayName', ['Test ' num2str(i) ' Speed']);
        %Getting RMS
        rmse = sqrt(mean((w_sync(:,i)-y).^2));
        disp(["RMS of Test: ", rmse/A]);
    end
    plot(t_sync, u_sync(:,1), 'LineWidth',1.5,'DisplayName','Positional Input Step');
    annotate_line(A,'h',['A = ' num2str(A)],'k','--');
    annotate_line(tau,'v',['\tau = ' num2str(tau)],'k','--');
    title("Step Reponse Curves for a Heavy Disk");
    xlabel("Time [s]");
    ylabel("Voltage Signal [V]");
    legend();
    grid on;
    hold off;

    %% ID and plotting for heavy break
    [A, tau, results] = FirstOrderParamsLSR(tests("HB1"), tests("HB2"), tests("HB3"));
    fprintf("For the heavy brake step tests: A = %d, tau = %d .\n", A, tau);
    disp("From the following: [A tau] array");
    disp(results);
    G_HB = tf(A,[tau 1]);

    [t_sync, u_sync, w_sync] = Normalise_and_Synchronise(tests("HB1"), tests("HB2"), tests("HB3"));
    y = lsim(G_HB,u_sync(:,1),t_sync);
    %nexttile;
    figure;
    plot(t_sync, y, 'LineWidth',1.7,'DisplayName','Simulated Response'); hold on;
    for i=1:3
        plot(t_sync, w_sync(:,i),'LineWidth',0.8, 'DisplayName', ['Test ' num2str(i) ' Speed']);
        %Getting RMS
        rmse = sqrt(mean((w_sync(:,i)-y).^2));
        disp(["RMS of Test: ", rmse/A]);
    end
    plot(t_sync, u_sync(:,1), 'LineWidth',1.5,'DisplayName','Positional Input Step');
    annotate_line(A,'h',['A = ' num2str(A)],'k','--');
    annotate_line(tau,'v',['\tau = ' num2str(tau)],'k','--');
    title("Step Reponse Curves for a Heavy Brake");
    xlabel("Time [s]");
    ylabel("Voltage Signal [V]");
    legend();
    grid on;
    hold off;

    %% Ramp Test Info
    ramp_tests = {tests("Ramp1"), tests("Ramp2")};
    for i =1:length(ramp_tests)
       ramp = ramp_tests{i};
       t= ramp(:,1);
       u= ramp(:,2);
       w= ramp(:,3);

       if i==1
            figure;
            tiledlayout(length(ramp_tests), 1, "TileSpacing","compact");
       end
       logic_index = w<0.1 & w>=-0.1;
       logic_index(1) = 0;
       u_dead_band = u(logic_index);
       nexttile;
       plot(t, u, 'LineWidth', 1.2); hold on;
       plot(t, w, 'LineWidth', 1.2);
       xlabel('Time');
       ylabel('Voltage [V]');
       legend('Input Positional Ramp [V]', 'Motor Speed [V]');
       title(sprintf('Ramp Test %d', i));
       grid on;

       annotate_line(u_dead_band(1), 'h', ['DeadBandStart = ' num2str(u_dead_band(1))],'k','--');
       annotate_line(u_dead_band(end), 'h', ['DeadBandEnd = ' num2str(u_dead_band(end))],'k','--');

       hold off;
    end
end

main();