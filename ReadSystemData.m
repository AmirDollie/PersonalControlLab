function fileDictionary = ReadSystemData(Foldername, regex)
% ReadSystemData
% Reads all CSV files in a folder and stores them in a dictionary
% (containers.Map) with keys equal to the filename after removing a regex.
%
% Inputs:
%   Foldername - Path to folder containing CSV files
%   regex      - Prefix string to remove from filenames
%
% Output:
%   fileDictionary - containers.Map with structure:
%       {"filename_after_regex"} -> [n x 5 double]

    % Get list of CSV files
    files = dir(fullfile(Foldername, '*.CSV'));

    % Initialize dictionary
    fileDictionary = containers.Map('KeyType','char','ValueType','any');

    for k = 1:length(files)
        
        % Full file path
        filepath = fullfile(Foldername, files(k).name);
        
        % Read CSV data
        data = readmatrix(filepath);

        % Remove extension
        [~, name, ~] = fileparts(files(k).name);

        % Remove regex prefix
        key = regexprep(name, ['^' regex], '');

        % Store in dictionary
        fileDictionary(key) = data;

    end
end