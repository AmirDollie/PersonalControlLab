function h = annotate_line(value, orientation, label, color, style, showInLegend)
%ANNOTATE_LINE Draws a horizontal or vertical annotation line with a label.
%   Optionally includes the line in the legend using the same label text.
%
%   h = annotate_line(value, orientation, label, color, style, showInLegend)
%
%   Inputs:
%       value        - numeric value for line (y for 'h', x for 'v')
%       orientation  - 'h' for horizontal (yline), 'v' for vertical (xline)
%       label        - text string for both line label and legend (optional)
%       color        - line color (e.g. 'r', 'g', 'k') (optional, default 'k')
%       style        - line style (e.g. '--', '-.', ':') (optional, default '--')
%       showInLegend - true/false, whether to include line in legend (optional, default = false)
%
%   Output:
%       h            - handle to the created line object

    % Defaults
    if nargin < 3 || isempty(label), label = ''; end
    if nargin < 4 || isempty(color), color = 'k'; end
    if nargin < 5 || isempty(style), style = '--'; end
    if nargin < 6 || isempty(showInLegend), showInLegend = false; end

    % Build combined linestyle+color string
    lineSpec = [style color];

    % Handle visibility for legend
    if showInLegend && ~isempty(label)
        vis = 'on';
    else
        vis = 'off';
    end

    % Draw the line
    switch lower(orientation)
        case 'h' % horizontal line
            h = yline(value, lineSpec, label, ...
                'LabelHorizontalAlignment','left', ...
                'LabelVerticalAlignment','bottom', ...
                'HandleVisibility',vis);
        case 'v' % vertical line
            h = xline(value, lineSpec, label, ...
                'LabelOrientation','aligned', ...
                'LabelVerticalAlignment','bottom', ...
                'HandleVisibility',vis);
        otherwise
            error('Orientation must be ''h'' or ''v''.');
    end

    % If line should appear in legend, set DisplayName
    if showInLegend && ~isempty(label)
        set(h,'DisplayName',label);
    end
end
