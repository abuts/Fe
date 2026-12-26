function [pannels, fg] = get_spaghetti_from_inputs_and_plot_it_(data_in)
% Build spaghetti plot from provided DnD cuts array, config structure,
% or .mat file containing wdisp and optional labels / comb_ranges.
if nargin < 1 || isempty(data_in)
    dnd_pannels = default_spaghetti_wdisp_();
    comb_ranges = [];
    argi = {'labels', {'G', 'H', 'N', 'G', 'P', 'N'}};
elseif (ischar(data_in) || (isstring(data_in) && isscalar(data_in))) ...
        && isfile(data_in) && endsWith(data_in, '.mat', 'IgnoreCase', true)
    ld = load(data_in);
    [dnd_pannels, comb_ranges, argi] = process_spagetti_arguments(ld);
elseif isstruct(data_in)
    [dnd_pannels, comb_ranges, argi] = process_spagetti_arguments(data_in);
elseif isa(data_in, 'd2d') || isa(data_in, 'DnDBase') || isa(data_in, 'IX_dataset_2d')
    dnd_pannels = data_in;
    comb_ranges = [];
    argi = {};
else
    error('HORACE:disp_line:invalid_argument', ...
        'Unsupported input type "%s" for spaghetti plot.', class(data_in));
end

[pl_pannels, ~, fg, ah] = spaghetti_plot(dnd_pannels, argi{:});
pannels = struct();
pannels.dnd_pannels = dnd_pannels;
pannels.pl_pannels = pl_pannels;

lz 0 1;
if ~isempty(comb_ranges)
    n_pannels = min(numel(comb_ranges), numel(pl_pannels));
    pan0 = zeros(1, n_pannels + 1);
    all_x = cell(1, n_pannels);
    all_y = cell(1, n_pannels);
    for i = 1:n_pannels
        if numel(pl_pannels(i).x) == size(pl_pannels(i).signal, 1)
            x_centers = pl_pannels(i).x;
        else
            x_centers = 0.5 * (pl_pannels(i).x(1:end-1) + pl_pannels(i).x(2:end));
        end
        x_range = min_max(x_centers);
        %pan0(i+1) = pan0(i) + x_range(2); % unshifted DS
        pan0(i+1) = x_range(2);
        if iscell(comb_ranges)
            dr = comb_ranges{i};
        else
            dr = [];
        end
        if ~isempty(dr) && isnumeric(dr) && size(dr, 1) >= 2
            all_y{i} = [dr(2, :); dr(2, :)];
            all_x{i} = repmat([pan0(i); pan0(i+1)], 1, size(dr, 2));
        else
            all_x{i} = zeros(2, 0);
            all_y{i} = zeros(2, 0);
        end
    end
    ax = [all_x{:}];
    ay = [all_y{:}];
    if ~isempty(ax)
        line(ah, ax, ay, 'Color', 'red', 'LineStyle', '--');
    end
end
keep_figure;
end

function [dnd_pannels, comb_ranges, argi] = process_spagetti_arguments(input_strct)
if ~isfield(input_strct, 'wdisp') || isempty(input_strct.wdisp)
    error('HORACE:disp_line:invalid_argument', ...
        'Input structure or file does not have non-empty field "wdisp" in it.');
end
dnd_pannels = input_strct.wdisp;
argi = {};
comb_ranges = [];
if isfield(input_strct, 'labels') && ~isempty(input_strct.labels)
    argi = {'labels', input_strct.labels};
end
if isfield(input_strct, 'comb_ranges') && ~isempty(input_strct.comb_ranges)
    comb_ranges = input_strct.comb_ranges;
end
end
