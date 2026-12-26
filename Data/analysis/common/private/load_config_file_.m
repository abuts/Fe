function [cfg, present] = load_config_file_(cfgFile, fill_defaults)
%LOAD_CONFIG_FILE_ Load application configuration structure from a .mat file.
%
%   [cfg, present] = load_config_file_(cfgFile)
%   [cfg, present] = load_config_file_(cfgFile, fill_defaults)
%
%   Returns cfg struct with fields:
%       wdisp        - dnd array of datasets for spaghetti plot
%       comb_ranges  - struct array of size numel(wdisp) with field data_ranges (2xN)
%       labels       - cell array of panel boundary labels
%       dispFunc     - dispersion function name/expression
%       sliders_init - initial slider specification text
%
%   present is a struct with logical flags indicating which fields were
%   present and valid in cfgFile. When fill_defaults is true (default),
%   missing fields in cfg are populated with built-in defaults.

if nargin < 2 || isempty(fill_defaults)
    fill_defaults = true;
end

default_sliders_init = [...
    ' Seff:0.1,2; gap:0,0,10; J0:10,30,50; J1:-30,10,30;' ...
    'J2:-10,-5,30; J3:-20,10,30; J4:-10,10,10; J5:-5,1,5'];
default_disp_fcn = 'disp_bcc_hfm';
default_labels = {'G', 'H', 'N', 'G', 'P', 'N'};
default_comb_ranges = [];

canon_fields = {'wdisp', 'comb_ranges', 'labels', 'dispFunc', 'sliders_init'};
present = struct( ...
    'wdisp', false, ...
    'comb_ranges', false, ...
    'labels', false, ...
    'dispFunc', false, ...
    'sliders_init', false);
cfg = struct( ...
    'wdisp', [], ...
    'comb_ranges', [], ...
    'labels', {{}}, ...
    'dispFunc', '', ...
    'sliders_init', '');

if ~isempty(cfgFile) && isfile(cfgFile)
    ld = load(cfgFile);
    % Support .mat files storing a single top-level config struct variable
    if ~any(isfield(ld, canon_fields))
        fnames = fieldnames(ld);
        if isscalar(fnames) && isstruct(ld.(fnames{1})) && isscalar(ld.(fnames{1})) ...
                && any(isfield(ld.(fnames{1}), canon_fields))
            ld = ld.(fnames{1});
        end
    end

    if isfield(ld, 'wdisp') && ~isempty(ld.wdisp) && ...
            (isa(ld.wdisp, 'd2d') || isa(ld.wdisp, 'DnDBase') || isa(ld.wdisp, 'IX_dataset_2d'))
        cfg.wdisp = ld.wdisp;
        present.wdisp = true;
    end

    if isfield(ld, 'comb_ranges')
        if isempty(ld.comb_ranges)
            cfg.comb_ranges = [];
            present.comb_ranges = true;
        elseif isstruct(ld.comb_ranges) && isfield(ld.comb_ranges, 'data_ranges')
            cfg.comb_ranges = ld.comb_ranges;
            present.comb_ranges = true;
        elseif iscell(ld.comb_ranges)
            cfg.comb_ranges = struct('data_ranges', ld.comb_ranges);
            present.comb_ranges = true;
        end
    end

    if isfield(ld, 'labels')
        cfg.labels = normalize_labels_(ld.labels);
        present.labels = true;
    end

    if isfield(ld, 'dispFunc') && ~isempty(ld.dispFunc)
        if isa(ld.dispFunc, 'function_handle')
            cfg.dispFunc = func2str(ld.dispFunc);
            present.dispFunc = true;
        elseif ischar(ld.dispFunc) || isstring(ld.dispFunc)
            df = strtrim(char(ld.dispFunc));
            if ~isempty(df)
                cfg.dispFunc = df;
                present.dispFunc = true;
            end
        end
    end

    if isfield(ld, 'sliders_init') && ~isempty(ld.sliders_init)
        if ischar(ld.sliders_init) || isstring(ld.sliders_init)
            si = char(ld.sliders_init);
            if ~isempty(strtrim(si))
                cfg.sliders_init = si;
                present.sliders_init = true;
            end
        end
    end
end

if fill_defaults
    if ~present.wdisp
        cfg.wdisp = default_spaghetti_wdisp_();
    end
    if ~present.comb_ranges
        cfg.comb_ranges = default_comb_ranges;
    end
    if ~present.labels
        cfg.labels = default_labels;
    end
    if ~present.dispFunc
        cfg.dispFunc = default_disp_fcn;
    end
    if ~present.sliders_init
        cfg.sliders_init = default_sliders_init;
    end
end
end

function lbls = normalize_labels_(raw)
if isempty(raw)
    lbls = {};
elseif iscell(raw)
    lbls = cellfun(@(x)strtrim(char(x)), raw(:)', 'UniformOutput', false);
    lbls = lbls(~cellfun(@isempty, lbls));
elseif isstring(raw)
    lbls = cellstr(strtrim(raw(:)'));
    lbls = lbls(~cellfun(@isempty, lbls));
elseif ischar(raw)
    s = strtrim(raw);
    if startsWith(s, '{') && endsWith(s, '}')
        s = strtrim(s(2:end-1));
    end
    if isempty(s)
        lbls = {};
    else
        parts = regexp(s, '[,;]', 'split');
        parts = cellfun(@(p)strtrim(regexprep(p, '^[''"]|[''"]$', '')), parts, 'UniformOutput', false);
        lbls = parts(~cellfun(@isempty, parts));
    end
else
    lbls = {};
end
end
