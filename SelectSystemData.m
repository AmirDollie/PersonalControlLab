function file_container = SelectSystemData(file_container,selecting_matrix)
% SelectSystemData
% Selects and reorders columns from matrices stored in a containers.Map.
%
% This function iterates through all matrices stored in a dictionary
% (containers.Map) and replaces each matrix with a version containing only
% the selected columns specified in the selecting_matrix.
%
% INPUTS
%   file_container : containers.Map
%       Dictionary where:
%           key   -> experiment name (char/string)
%           value -> numeric matrix of size (n x m)
%
%   selecting_matrix : numeric matrix
%       Each row specifies which columns to select for the corresponding
%       file in the dictionary.
%
%       Example:
%           selecting_matrix =
%               [1 2 5;
%                1 2 5;
%                1 3 4]
%
%       Row i determines which columns are selected from the i-th file.
%       Columns can also be reordered.
%
% OUTPUT
%   file_container : containers.Map
%       The same dictionary with matrices replaced by their selected
%       column subsets.
%
% EXAMPLE
%   data = ReadSystemData("DataFolder","ServoMotorData_");
%
%   selecting_matrix = repmat([1 2 5], data.Count, 1);
%
%   data = SelectSystemData(data, selecting_matrix);
%
%   rampData = data("Ramp1");
%
% NOTES
%   - The number of rows in selecting_matrix must match the number of
%     files stored in file_container.
%   - Column ordering in selecting_matrix determines output ordering.

    arguments
        file_container containers.Map
        selecting_matrix {mustBeNumeric, mustBeMatrix}
    end

    if isempty(selecting_matrix)
        error("selecting_matrix must specify at least one column.");
    end

    
    k = keys(file_container);
    
    for i = 1:length(k)
        key = k{i};
        matrix = file_container(key);
        % Process the selected data based on the selecting_matrix
        selectedData = matrix(:, selecting_matrix(i,:)); %selects and reorders wanted data
        file_container(key) = selectedData; %reassigns data in the file container map
    end

end