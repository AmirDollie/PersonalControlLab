%% Test ReadSystemData and SelectSystemData
folderName = "ServoMotorData";
regex_prefix = "ServoMotorData_";
data = ReadSystemData(folderName, regex_prefix); % Read the system data
k = keys(data);

for i = 1:length(k)
    key = k{i};
    fprintf("Key: %s has matrix size: %d x %d. \n", key, size(data(key),1), size(data(key),2));
end
fprintf("\n The edited matrix files are: \n");

%1=time, 2 = angle, 3=input, 4 = speed;
selecting = cat(1,repmat([1 3 4], 14,1), repmat([1 4 2], 3,1));
%disp(selecting);

selectedData = SelectSystemData(data, selecting); % Select relevant data from the system
for i = 1:length(k)
    key = k{i};
    fprintf("Key: %s has matrix size: %d x %d. \n", key, size(data(key),1), size(data(key),2));
end

%% Example Use:
%Select wanted data for plotting/analysis
stepL1 = data("StepL1");
t = stepL1(:,1);
input = stepL1(:,2);
speed = stepL1(:,3);

%Plot data
plot(t, input, 'b-', t, speed, 'r--');
xlabel('Time (s)');
ylabel('Input / Speed');
title('Input and Speed vs Time');
legend('Input', 'Speed');
grid on;