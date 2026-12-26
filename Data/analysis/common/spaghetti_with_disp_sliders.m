function spaghetti_with_disp_sliders()
%--------------------------------------------------------------
% Layout parameters
%--------------------------------------------------------------
figWidth = 640;         % Main window width
minFigHeight = 500;     % Minimum main window height (fits configuration tab)

tabHeaderHeight = 30;   % Approximate height of uitabgroup header bar
panelMargin = 20;       % Margin around slider panel
sliderSpacing = 50;     % Vertical distance between sliders
sliderWidth = 370;      % Slider length
sliderX = 150;          % Slider horizontal position

topAreaHeight = 90;     % Textbox + Generate button area inside Sliders tab
bottomMargin = 20;

root_path = fileparts(mfilename('fullpath'));
restart_fileName = fullfile(root_path, 'spaghetti_with_disp_sliders_settings.mat');

%--------------------------------------------------------------
% Built-in defaults & function-wide shared configuration struct
%--------------------------------------------------------------
default_sliders_init = [...
    ' Seff:0.1,2; gap:0,0,10; J0:10,30,50; J1:-30,10,30;' ...
    'J2:-10,-5,30; J3:-20,10,30; J4:-10,10,10; J5:-5,1,5'];
default_disp_fcn = 'disp_bcc_hfm';
default_labels = {'G', 'H', 'N', 'G', 'P', 'N'};

app_config = struct( ...
    'wdisp', [], ...
    'comb_ranges', {{}}, ...
    'labels', {default_labels}, ...
    'dispFunc', default_disp_fcn, ...
    'sliders_init', default_sliders_init);
plot_dirty = true;

%--------------------------------------------------------------
% Main figure and tab group
%--------------------------------------------------------------
fig = uifigure( ...
    'Name', 'Variable Slider GUI', ...
    'Position', [100 100 figWidth minFigHeight]);

tabGroup = uitabgroup(fig, ...
    'Position', [0 0 figWidth minFigHeight]);

slidersTab = uitab(tabGroup, 'Title', 'Sliders');
initTab = uitab(tabGroup, 'Title', 'configuration', 'Scrollable', 'on');

%--------------------------------------------------------------
% Tab 1: Sliders
%--------------------------------------------------------------
tabInnerHeight = minFigHeight - tabHeaderHeight;

instrLabel = uilabel(slidersTab, ...
    'Position', [30 tabInnerHeight-40 figWidth-60 22], ...
    'Text', 'Enter set of values in the form Name1:min1,max;Name2:min2,max2;... separated by semicolon');

editBox = uieditfield(slidersTab, 'text', ...
    'Position', [30 tabInnerHeight-75 figWidth-180 30], ...
    'Value', default_sliders_init, ...
    'ValueChangedFcn', @(~,~)onSlidersInitChanged(false));

generateBtn = uibutton(slidersTab, ...
    'Position', [figWidth-135 tabInnerHeight-75 105 30], ...
    'Text', 'Generate', ...
    'ButtonPushedFcn', @(~,~)onSlidersInitChanged(true));

sliderPanel = uipanel(slidersTab, ...
    'Position', [panelMargin bottomMargin figWidth-2*panelMargin 100], ...
    'Title', 'Sliders');

sliders = gobjects(0);

%--------------------------------------------------------------
% Tab 2: Configuration (two logical parts)
%--------------------------------------------------------------
outerGrid = uigridlayout(initTab, [2, 1], ...
    'Padding', [12 12 12 12], ...
    'RowSpacing', 10, ...
    'RowHeight', {145, '1x'}, ...
    'ColumnWidth', {'1x'});

% Part 1: Configuration File management
configFilePanel = uipanel(outerGrid, 'Title', 'Configuration File');
configFilePanel.Layout.Row = 1;
configFilePanel.Layout.Column = 1;

fileGrid = uigridlayout(configFilePanel, [3, 3], ...
    'Padding', [12 10 12 10], ...
    'RowSpacing', 6, ...
    'ColumnSpacing', 8, ...
    'RowHeight', {20, 30, 32}, ...
    'ColumnWidth', {'1x', 100, 100});

configLabel = uilabel(fileGrid, ...
    'Text', 'Configuration file (.mat) for store/restore settings:');
configLabel.Layout.Row = 1;
configLabel.Layout.Column = [1 3];

configEdit = uieditfield(fileGrid, 'text', ...
    'Value', restart_fileName, ...
    'Tooltip', 'MAT-file storing wdisp, comb_ranges, labels, dispFunc, and sliders_init', ...
    'ValueChangedFcn', @(~,~)loadSelectedConfig());
configEdit.Layout.Row = 2;
configEdit.Layout.Column = 1;

configBrowseBtn = uibutton(fileGrid, ...
    'Text', 'Browse...', ...
    'ButtonPushedFcn', @(~,~)browseConfigFile());
configBrowseBtn.Layout.Row = 2;
configBrowseBtn.Layout.Column = 2;

configSaveAsBtn = uibutton(fileGrid, ...
    'Text', 'Save As...', ...
    'ButtonPushedFcn', @(~,~)saveAsConfigFile());
configSaveAsBtn.Layout.Row = 2;
configSaveAsBtn.Layout.Column = 3;

loadConfigBtn = uibutton(fileGrid, ...
    'Text', 'Load Config', ...
    'ButtonPushedFcn', @(~,~)loadSelectedConfig());
loadConfigBtn.Layout.Row = 3;
loadConfigBtn.Layout.Column = 2;

applySaveBtn = uibutton(fileGrid, ...
    'Text', 'Apply & Save', ...
    'ButtonPushedFcn', @(~,~)applyAndSaveInit());
applySaveBtn.Layout.Row = 3;
applySaveBtn.Layout.Column = 3;

% Part 2: Configuration Fields
configFieldsPanel = uipanel(outerGrid, 'Title', 'Configuration Fields');
configFieldsPanel.Layout.Row = 2;
configFieldsPanel.Layout.Column = 1;

fieldsGrid = uigridlayout(configFieldsPanel, [8, 3], ...
    'Padding', [12 10 12 10], ...
    'RowSpacing', 6, ...
    'ColumnSpacing', 8, ...
    'RowHeight', {20, 30, 20, 30, 20, 30, 20, 30}, ...
    'ColumnWidth', {'1x', 100, 100});

% Field: wdisp
cutsLabel = uilabel(fieldsGrid, ...
    'Text', 'DnD cuts array (wdisp: default, workspace variable, or .mat file(s)):');
cutsLabel.Layout.Row = 1;
cutsLabel.Layout.Column = [1 3];

cutsEdit = uieditfield(fieldsGrid, 'text', ...
    'Value', 'default', ...
    'Placeholder', 'default (or enter d2d variable / .mat file(s))', ...
    'Tooltip', 'Workspace d2d array variable name, ''default'', or path to .mat file(s) containing wdisp', ...
    'ValueChangedFcn', @(~,~)onWdispChanged());
cutsEdit.Layout.Row = 2;
cutsEdit.Layout.Column = 1;

cutsBrowseBtn = uibutton(fieldsGrid, ...
    'Text', 'Browse .mat...', ...
    'ButtonPushedFcn', @(~,~)browseCutsFiles());
cutsBrowseBtn.Layout.Row = 2;
cutsBrowseBtn.Layout.Column = 2;

cutsWsBtn = uibutton(fieldsGrid, ...
    'Text', 'Workspace...', ...
    'ButtonPushedFcn', @(~,~)browseWorkspaceCuts());
cutsWsBtn.Layout.Row = 2;
cutsWsBtn.Layout.Column = 3;

% Field: comb_ranges
combRangesLabel = uilabel(fieldsGrid, ...
    'Text', 'Combine ranges (comb_ranges: cell array of 2xN arrays):');
combRangesLabel.Layout.Row = 3;
combRangesLabel.Layout.Column = [1 3];

combRangesEdit = uieditfield(fieldsGrid, 'text', ...
    'Value', '', ...
    'Placeholder', 'Empty (or .mat file(s), workspace variable, or [min1,min2;max1,max2],[...])', ...
    'Tooltip', 'Empty, .mat file(s), workspace variable, or [min11,min12;max11,max12],[min21,min22;max21,max22]', ...
    'ValueChangedFcn', @(~,~)onCombRangesChanged());
combRangesEdit.Layout.Row = 4;
combRangesEdit.Layout.Column = 1;

combRangesBrowseBtn = uibutton(fieldsGrid, ...
    'Text', 'Browse .mat...', ...
    'ButtonPushedFcn', @(~,~)browseCombRangesFile());
combRangesBrowseBtn.Layout.Row = 4;
combRangesBrowseBtn.Layout.Column = 2;

combRangesWsBtn = uibutton(fieldsGrid, ...
    'Text', 'Workspace...', ...
    'ButtonPushedFcn', @(~,~)browseWorkspaceCombRanges());
combRangesWsBtn.Layout.Row = 4;
combRangesWsBtn.Layout.Column = 3;

% Field: labels
labelsLabel = uilabel(fieldsGrid, ...
    'Text', 'Panel boundary labels (labels, comma-separated):');
labelsLabel.Layout.Row = 5;
labelsLabel.Layout.Column = [1 3];

labelsEdit = uieditfield(fieldsGrid, 'text', ...
    'Value', strjoin(default_labels, ', '), ...
    'Placeholder', 'Comma-separated labels, e.g. G, H, N, G, P, N', ...
    'Tooltip', 'Labels passed to spaghetti_plot, e.g. G, H, N, G, P, N', ...
    'ValueChangedFcn', @(~,~)onLabelsChanged());
labelsEdit.Layout.Row = 6;
labelsEdit.Layout.Column = [1 3];

% Field: dispFunc
overplotLabel = uilabel(fieldsGrid, ...
    'Text', 'Dispersion function for spaghetti overplot (dispFunc):');
overplotLabel.Layout.Row = 7;
overplotLabel.Layout.Column = [1 3];

overplotEdit = uieditfield(fieldsGrid, 'text', ...
    'Value', default_disp_fcn, ...
    'Tooltip', 'Dispersion function [wdisp, sf] = fun(qh, qk, ql, par) used to overplot spaghetti', ...
    'ValueChangedFcn', @(~,~)onDispFuncChanged());
overplotEdit.Layout.Row = 8;
overplotEdit.Layout.Column = [1 2];

overplotBrowseBtn = uibutton(fieldsGrid, ...
    'Text', 'Browse .m...', ...
    'ButtonPushedFcn', @(~,~)browseOverplotFunc());
overplotBrowseBtn.Layout.Row = 8;
overplotBrowseBtn.Layout.Column = 3;

%--------------------------------------------------------------
% Load initial configuration (falling back to GUI field values for
% any missing fields or missing file) and create initial sliders & plot
%--------------------------------------------------------------
load_and_sync_config_(restart_fileName, true);
GenerateSliders(editBox, true);

%--------------------------------------------------------------
% Configuration loading, syncing, and field resolution
%--------------------------------------------------------------
    function ok = load_and_sync_config_(cfgFile, isStartup)
        ok = true;
        try
            [loaded_cfg, present] = load_config_file_(cfgFile, false);
        catch ME
            if isStartup
                warning('spaghetti_with_disp_sliders:configLoadFailed', ...
                    'Could not load configuration file "%s": %s', cfgFile, ME.message);
                present = struct('wdisp', false, 'comb_ranges', false, ...
                    'labels', false, 'dispFunc', false, 'sliders_init', false);
                loaded_cfg = struct();
            else
                uialert(fig, ...
                    sprintf('Failed to load configuration file "%s":\n%s', cfgFile, ME.message), ...
                    'Configuration Load Error');
                ok = false;
                return;
            end
        end

        % wdisp
        if present.wdisp
            app_config.wdisp = loaded_cfg.wdisp;
            cutsEdit.Value = format_wdisp_display_(app_config.wdisp);
        else
            try
                app_config.wdisp = resolve_wdisp_from_text_(cutsEdit.Value);
            catch ME
                if isStartup
                    warning('spaghetti_with_disp_sliders:wdispResolveFailed', '%s', ME.message);
                else
                    uialert(fig, ME.message, 'DnD Cuts Error');
                end
                app_config.wdisp = default_spaghetti_wdisp_();
                cutsEdit.Value = 'default';
            end
        end

        % comb_ranges
        if present.comb_ranges
            app_config.comb_ranges = loaded_cfg.comb_ranges;
            combRangesEdit.Value = format_comb_ranges_display_(app_config.comb_ranges);
        else
            try
                app_config.comb_ranges = resolve_comb_ranges_from_text_(combRangesEdit.Value);
            catch ME
                if isStartup
                    warning('spaghetti_with_disp_sliders:combRangesResolveFailed', '%s', ME.message);
                else
                    uialert(fig, ME.message, 'Combine Ranges Error');
                end
                app_config.comb_ranges = {};
                combRangesEdit.Value = '';
            end
        end

        % labels
        if present.labels
            app_config.labels = loaded_cfg.labels;
            labelsEdit.Value = strjoin(app_config.labels, ', ');
        else
            app_config.labels = parse_labels_text_(labelsEdit.Value);
        end

        % dispFunc
        if present.dispFunc
            app_config.dispFunc = loaded_cfg.dispFunc;
            overplotEdit.Value = app_config.dispFunc;
        else
            app_config.dispFunc = resolve_disp_func_from_text_(overplotEdit.Value);
            overplotEdit.Value = app_config.dispFunc;
        end

        % sliders_init
        if present.sliders_init
            app_config.sliders_init = loaded_cfg.sliders_init;
            editBox.Value = app_config.sliders_init;
        else
            si = strtrim(editBox.Value);
            if isempty(si)
                app_config.sliders_init = default_sliders_init;
                editBox.Value = app_config.sliders_init;
            else
                app_config.sliders_init = editBox.Value;
            end
        end

        plot_dirty = true;
    end

    function sync_all_fields_from_gui_()
        app_config.wdisp = resolve_wdisp_from_text_(cutsEdit.Value);
        app_config.comb_ranges = resolve_comb_ranges_from_text_(combRangesEdit.Value);
        app_config.labels = parse_labels_text_(labelsEdit.Value);
        app_config.dispFunc = resolve_disp_func_from_text_(overplotEdit.Value);
        overplotEdit.Value = app_config.dispFunc;
        if isempty(strtrim(editBox.Value))
            editBox.Value = default_sliders_init;
        end
        app_config.sliders_init = editBox.Value;
    end

    function w = resolve_wdisp_from_text_(txt)
        s = strtrim(txt);
        if isempty(s) || strcmpi(s, 'default')
            w = default_spaghetti_wdisp_();
            return;
        end
        if startsWith(s, 'from_config_file', 'IgnoreCase', true)
            if ~isempty(app_config.wdisp)
                w = app_config.wdisp;
            else
                w = default_spaghetti_wdisp_();
            end
            return;
        end

        parts = strtrim(strsplit(s, ';'));
        parts = parts(~cellfun(@isempty, parts));
        if ~isempty(parts) && (isfile(parts{1}) || endsWith(parts{1}, '.mat', 'IgnoreCase', true))
            w_cells = cell(1, numel(parts));
            for idx = 1:numel(parts)
                f = parts{idx};
                if ~isfile(f)
                    error('DnD cuts file not found: %s', f);
                end
                w_cells{idx} = extract_wdisp_from_mat_(f);
            end
            w = [w_cells{:}];
            return;
        end

        if isvarname(s) && evalin('base', sprintf('exist(''%s'', ''var'')', s))
            val = evalin('base', s);
            if is_dnd_array_(val)
                w = val;
                return;
            elseif isstruct(val) && isfield(val, 'wdisp') && is_dnd_array_(val.wdisp)
                w = val.wdisp;
                return;
            else
                error('Workspace variable "%s" is not a d2d/IX_dataset_2d array or struct with wdisp.', s);
            end
        end

        error('Could not resolve wdisp from "%s".', s);
    end

    function w = extract_wdisp_from_mat_(matFile)
        ld = load(matFile);
        if isfield(ld, 'wdisp') && is_dnd_array_(ld.wdisp)
            w = ld.wdisp;
            return;
        end
        if isfield(ld, 'pan_data') && isstruct(ld.pan_data) && ...
                isfield(ld.pan_data, 'combined_ds') && isfield(ld.pan_data.combined_ds, 'data') && ...
                is_dnd_array_(ld.pan_data.combined_ds.data)
            w = ld.pan_data.combined_ds.data;
            return;
        end
        fnames = fieldnames(ld);
        for idx = 1:numel(fnames)
            candidate = ld.(fnames{idx});
            if is_dnd_array_(candidate)
                w = candidate;
                return;
            end
        end
        error('MAT-file "%s" does not contain a valid wdisp/d2d dataset.', matFile);
    end

    function tf = is_dnd_array_(val)
        tf = ~isempty(val) && (isa(val, 'd2d'));
    end

    function cr = resolve_comb_ranges_from_text_(txt)
        s = strtrim(txt);
        if isempty(s) || strcmp(s, '[]') || strcmpi(s, 'none')
            cr = {};
            return;
        end
        if startsWith(s, 'from_config_file', 'IgnoreCase', true)
            cr = app_config.comb_ranges;
            return;
        end

        if startsWith(s, '{') || startsWith(s, '[')
            inner_s = s;
            if startsWith(inner_s, '{')
                if ~endsWith(inner_s, '}')
                    error('Invalid cell literal for comb_ranges: "%s".', s);
                end
                inner_s = strtrim(inner_s(2:end-1));
            end
            if isempty(inner_s)
                cr = {};
                return;
            end
            remainder = regexprep(inner_s, '\[[^\[\]]*\]', '');
            if ~isempty(regexprep(remainder, '[\s,;]', ''))
                error('Invalid comb_ranges format: "%s". Expected [min1,min2;max1,max2],[...].', s);
            end
            tokens = regexp(inner_s, '\[([^\[\]]*)\]', 'tokens');
            if isempty(tokens)
                cr = {};
                return;
            end
            cr = cell(1, numel(tokens));
            for idx = 1:numel(tokens)
                inner = strtrim(tokens{idx}{1});
                if isempty(inner)
                    cr{idx} = [];
                else
                    mat = str2num(inner); %#ok<ST2NM>
                    if isempty(mat) || ~isnumeric(mat) || ~ismatrix(mat) || size(mat, 1) ~= 2
                        error('Each entry in comb_ranges must be empty or a 2xN numeric matrix.');
                    end
                    cr{idx} = mat;
                end
            end
            return;
        end

        parts = strtrim(strsplit(s, ';'));
        parts = parts(~cellfun(@isempty, parts));
        if ~isempty(parts) && (isfile(parts{1}) || endsWith(parts{1}, '.mat', 'IgnoreCase', true))
            if isscalar(parts)
                if ~isfile(parts{1})
                    error('comb_ranges file not found: %s', parts{1});
                end
                cr = extract_comb_ranges_from_mat_(parts{1});
            else
                cr_cells = cell(1, numel(parts));
                for idx = 1:numel(parts)
                    if ~isfile(parts{idx})
                        error('comb_ranges file not found: %s', parts{idx});
                    end
                    one_cr = extract_comb_ranges_from_mat_(parts{idx});
                    if isempty(one_cr)
                        cr_cells{idx} = [];
                    else
                        cr_cells{idx} = one_cr{1};
                    end
                end
                cr = cr_cells;
            end
            validate_comb_ranges_(cr);
            return;
        end

        if isvarname(s) && evalin('base', sprintf('exist(''%s'', ''var'')', s))
            val = evalin('base', s);
            cr = coerce_comb_ranges_(val, s);
            validate_comb_ranges_(cr);
            return;
        end

        error('Could not resolve comb_ranges from "%s".', s);
    end

    function cr = extract_comb_ranges_from_mat_(matFile)
        ld = load(matFile);
        if isfield(ld, 'comb_ranges')
            cr = coerce_comb_ranges_(ld.comb_ranges, 'comb_ranges');
        elseif isfield(ld, 'ranges')
            cr = coerce_comb_ranges_(ld.ranges, 'ranges');
        elseif isfield(ld, 'pan_data') && isstruct(ld.pan_data) && isfield(ld.pan_data, 'data_ranges')
            cr = coerce_comb_ranges_(ld.pan_data.data_ranges, 'pan_data.data_ranges');
        elseif isfield(ld, 'data_ranges')
            cr = coerce_comb_ranges_(ld.data_ranges, 'data_ranges');
        else
            error('MAT-file "%s" does not contain comb_ranges, ranges, or data_ranges.', matFile);
        end
    end

    function cr = coerce_comb_ranges_(val, nameStr)
        if isempty(val)
            cr = {};
        elseif iscell(val)
            cr = val(:)';
        elseif isstruct(val) && isfield(val, 'data_ranges')
            cr = {val.data_ranges};
        elseif isnumeric(val) && size(val, 1) == 2
            cr = {val};
        else
            error('Variable "%s" must be empty, a cell array of 2xN matrices, a struct array with data_ranges, or a 2xN matrix.', nameStr);
        end
    end

    function validate_comb_ranges_(cr)
        for idx = 1:numel(cr)
            dr = cr{idx};
            if ~isempty(dr) && (~isnumeric(dr) || ~ismatrix(dr) || size(dr, 1) ~= 2)
                error('comb_ranges{%d} must be empty or a 2xN numeric matrix.', idx);
            end
        end
    end

    function lbls = parse_labels_text_(txt)
        s = strtrim(txt);
        if startsWith(s, '{') && endsWith(s, '}')
            s = strtrim(s(2:end-1));
        end
        if isempty(s)
            lbls = {};
            return;
        end
        parts = regexp(s, '[,;]', 'split');
        parts = cellfun(@(p)strtrim(regexprep(p, '^[''"]|[''"]$', '')), parts, 'UniformOutput', false);
        lbls = parts(~cellfun(@isempty, parts));
    end

    function df = resolve_disp_func_from_text_(txt)
        df = strtrim(txt);
        if isempty(df)
            df = default_disp_fcn;
        end
    end

    function s = format_wdisp_display_(w)
        if isempty(w)
            s = 'default';
        else
            s = sprintf('from_config_file (%dx%d %s)', size(w, 1), size(w, 2), class(w));
        end
    end

    function s = format_comb_ranges_display_(cr)
        if isempty(cr)
            s = '';
            return;
        end
        n_el = numel(cr);
        parts = cell(1, n_el);
        for idx = 1:n_el
            if iscell(cr)
                dr = cr{idx};
            elseif isstruct(cr) && isfield(cr, 'data_ranges')
                dr = cr(idx).data_ranges;
            else
                s = sprintf('from_config_file (%dx%d %s)', size(cr, 1), size(cr, 2), class(cr));
                return;
            end
            if isempty(dr)
                parts{idx} = '[]';
            elseif isnumeric(dr)
                n_rows = size(dr, 1);
                row_strs = cell(1, n_rows);
                for r = 1:n_rows
                    val_strs = arrayfun(@(v)sprintf('%.6g', v), dr(r, :), 'UniformOutput', false);
                    row_strs{r} = strjoin(val_strs, ',');
                end
                parts{idx} = ['[' strjoin(row_strs, ';') ']'];
            else
                s = sprintf('from_config_file (%dx%d %s)', size(cr, 1), size(cr, 2), class(cr));
                return;
            end
        end
        s = strjoin(parts, ',');
    end

%--------------------------------------------------------------
% Per-field GUI change callbacks (update app_config & save single field)
%--------------------------------------------------------------
    function onWdispChanged()
        try
            app_config.wdisp = resolve_wdisp_from_text_(cutsEdit.Value);
        catch ME
            uialert(fig, ME.message, 'DnD Cuts Error');
            return;
        end
        save_single_field_safe_('wdisp');
        plot_dirty = true;
        replot_current_state_(true);
    end

    function onCombRangesChanged()
        try
            app_config.comb_ranges = resolve_comb_ranges_from_text_(combRangesEdit.Value);
        catch ME
            uialert(fig, ME.message, 'Combine Ranges Error');
            return;
        end
        save_single_field_safe_('comb_ranges');
        plot_dirty = true;
        replot_current_state_(true);
    end

    function onLabelsChanged()
        app_config.labels = parse_labels_text_(labelsEdit.Value);
        save_single_field_safe_('labels');
        plot_dirty = true;
        replot_current_state_(true);
    end

    function onDispFuncChanged()
        app_config.dispFunc = resolve_disp_func_from_text_(overplotEdit.Value);
        overplotEdit.Value = app_config.dispFunc;
        save_single_field_safe_('dispFunc');
        replot_current_state_(false);
    end

    function onSlidersInitChanged(forceRegen)
        if nargin < 1
            forceRegen = false;
        end
        if ~forceRegen && strcmp(editBox.Value, app_config.sliders_init)
            return;
        end
        [~, ~, ok] = parse_text_input_(editBox, fig, restart_fileName);
        if ~ok
            return;
        end
        app_config.sliders_init = editBox.Value;
        save_single_field_safe_('sliders_init');
        GenerateSliders(editBox, false);
    end

    function save_single_field_safe_(fieldName)
        cfgFile = strtrim(configEdit.Value);
        if isempty(cfgFile)
            cfgFile = restart_fileName;
        else
            restart_fileName = cfgFile;
        end
        try
            save_config_field_(cfgFile, app_config, fieldName);
        catch ME
            uialert(fig, ...
                sprintf('Failed to save "%s" to "%s":\n%s', fieldName, cfgFile, ME.message), ...
                'Configuration Save Error');
        end
    end

    function replot_current_state_(forceReplot)
        [fg, pl_pannels] = resolve_and_plot_cuts(forceReplot);
        if isempty(fg) || ~isgraphics(fg)
            return;
        end
        if isstruct(editBox.UserData) && isfield(editBox.UserData, 'values') && ~isempty(editBox.UserData.values)
            param = editBox.UserData.values(2, :);
        else
            [~, values, ok] = parse_text_input_(editBox, fig, restart_fileName);
            if ~ok
                return;
            end
            param = values(2, :);
        end
        call_overplot_fcn(fg, pl_pannels, param);
    end

%--------------------------------------------------------------
% Configuration tab callbacks (browse / load / save)
%--------------------------------------------------------------
    function browseCutsFiles()
        startDir = root_path;
        cur = strtrim(cutsEdit.Value);
        firstEntry = strtrim(strtok(cur, ';'));
        if ~isempty(firstEntry) && isfolder(fileparts(firstEntry))
            startDir = fileparts(firstEntry);
        end
        [files, pathname] = uigetfile( ...
            {'*.mat', 'MAT-files (*.mat)'}, ...
            'Select DnD cuts MAT-file(s)', ...
            startDir, ...
            'MultiSelect', 'on');
        figure(fig);
        if isequal(files, 0)
            return;
        end
        if ischar(files)
            cutsEdit.Value = fullfile(pathname, files);
        else
            fullPaths = cellfun(@(f)fullfile(pathname, f), files, 'UniformOutput', false);
            cutsEdit.Value = strjoin(fullPaths, '; ');
        end
        onWdispChanged();
    end

    function browseWorkspaceCuts()
        vars = evalin('base', 'whos');
        if isempty(vars)
            uialert(fig, 'Base workspace is empty.', 'No DnD Cuts Found');
            return;
        end
        validMask = ismember({vars.class}, {'d2d', 'DnDBase', 'IX_dataset_2d', 'struct'});
        validNames = {vars(validMask).name};
        if isempty(validNames)
            uialert(fig, ...
                'No d2d or IX_dataset_2d arrays found in the base workspace.', ...
                'No DnD Cuts Found');
            return;
        end
        [idx, ok] = listdlg( ...
            'PromptString', 'Select DnD cuts variable:', ...
            'SelectionMode', 'single', ...
            'ListString', validNames);
        figure(fig);
        if ok
            cutsEdit.Value = validNames{idx};
            onWdispChanged();
        end
    end

    function browseCombRangesFile()
        startDir = root_path;
        cur = strtrim(combRangesEdit.Value);
        firstEntry = strtrim(strtok(cur, ';'));
        if ~isempty(firstEntry) && isfolder(fileparts(firstEntry))
            startDir = fileparts(firstEntry);
        end
        [files, pathname] = uigetfile( ...
            {'*.mat', 'MAT-files (*.mat)'}, ...
            'Select comb_ranges MAT-file(s)', ...
            startDir, ...
            'MultiSelect', 'on');
        figure(fig);
        if isequal(files, 0)
            return;
        end
        if ischar(files)
            combRangesEdit.Value = fullfile(pathname, files);
        else
            fullPaths = cellfun(@(f)fullfile(pathname, f), files, 'UniformOutput', false);
            combRangesEdit.Value = strjoin(fullPaths, '; ');
        end
        onCombRangesChanged();
    end

    function browseWorkspaceCombRanges()
        vars = evalin('base', 'whos');
        if isempty(vars)
            uialert(fig, 'Base workspace is empty.', 'No Variables Found');
            return;
        end
        validMask = ismember({vars.class}, {'struct', 'cell', 'double', 'single'});
        validNames = {vars(validMask).name};
        if isempty(validNames)
            uialert(fig, ...
                'No struct, cell, or numeric variables found in the base workspace.', ...
                'No Variables Found');
            return;
        end
        [idx, ok] = listdlg( ...
            'PromptString', 'Select comb_ranges variable:', ...
            'SelectionMode', 'single', ...
            'ListString', validNames);
        figure(fig);
        if ok
            combRangesEdit.Value = validNames{idx};
            onCombRangesChanged();
        end
    end

    function browseOverplotFunc()
        startDir = root_path;
        cur = strtrim(overplotEdit.Value);
        if ~isempty(cur)
            resolved = which(cur);
            if ~isempty(resolved)
                startDir = fileparts(resolved);
            elseif isfolder(fileparts(cur))
                startDir = fileparts(cur);
            end
        end
        [file, pathname] = uigetfile( ...
            {'*.m', 'MATLAB Function Files (*.m)'}, ...
            'Select function to overplot spaghetti plot', ...
            startDir);
        figure(fig);
        if isequal(file, 0)
            return;
        end
        [~, fname] = fileparts(file);
        if strcmpi(pathname, [root_path, filesep]) || ~isempty(which(fname))
            overplotEdit.Value = fname;
        else
            overplotEdit.Value = fullfile(pathname, file);
        end
        onDispFuncChanged();
    end

    function browseConfigFile()
        startDir = fileparts(strtrim(configEdit.Value));
        if isempty(startDir) || ~isfolder(startDir)
            startDir = root_path;
        end
        [file, pathname] = uigetfile( ...
            {'*.mat', 'Configuration MAT-files (*.mat)'}, ...
            'Select configuration file', ...
            startDir);
        figure(fig);
        if isequal(file, 0)
            return;
        end
        configEdit.Value = fullfile(pathname, file);
        loadSelectedConfig();
    end

    function saveAsConfigFile()
        curFile = strtrim(configEdit.Value);
        if isempty(curFile)
            curFile = restart_fileName;
        end
        [file, pathname] = uiputfile( ...
            {'*.mat', 'Configuration MAT-files (*.mat)'}, ...
            'Save configuration file as', ...
            curFile);
        figure(fig);
        if isequal(file, 0)
            return;
        end
        configEdit.Value = fullfile(pathname, file);
        applyAndSaveInit();
    end

    function loadSelectedConfig()
        cfgFile = strtrim(configEdit.Value);
        if isempty(cfgFile)
            uialert(fig, 'Please specify a configuration file path.', 'Invalid Input');
            return;
        end
        restart_fileName = cfgFile;
        if ~load_and_sync_config_(restart_fileName, false)
            return;
        end
        GenerateSliders(editBox, true);
    end

    function applyAndSaveInit()
        cfgFile = strtrim(configEdit.Value);
        if isempty(cfgFile)
            uialert(fig, 'Please specify a configuration file path.', 'Invalid Input');
            return;
        end
        restart_fileName = cfgFile;
        try
            sync_all_fields_from_gui_();
        catch ME
            uialert(fig, ME.message, 'Configuration Error');
            return;
        end
        if isstruct(editBox.UserData)
            editBox.UserData.restart_file = restart_fileName;
        end
        plot_dirty = true;
        GenerateSliders(editBox, true);
        try
            save_config_field_(restart_fileName, app_config);
        catch ME
            uialert(fig, ...
                sprintf('Failed to save configuration to "%s":\n%s', restart_fileName, ME.message), ...
                'Configuration Save Error');
        end
    end

%--------------------------------------------------------------
% Generate sliders and refresh spaghetti + dispersion plot
%--------------------------------------------------------------
    function GenerateSliders(editBox, forceReplot)
        if nargin < 2
            forceReplot = false;
        end
        [names, values, ok] = parse_text_input_(editBox, fig, restart_fileName);
        if ~ok
            return;
        end
        app_config.sliders_init = editBox.Value;
        createSliders(names, values);
        [fg, pl_pannels] = resolve_and_plot_cuts(forceReplot);
        if isempty(fg) || ~isgraphics(fg)
            return;
        end
        param = values(2, :);
        call_overplot_fcn(fg, pl_pannels, param);
    end

%--------------------------------------------------------------
% Create sliders according to values in editBox
%--------------------------------------------------------------
    function createSliders(names, values)
        for i = 1:numel(sliders)
            if isa(sliders(i), 'matlab.ui.control.Slider') && isstruct(sliders(i).UserData)
                delete(sliders(i).UserData.nameLabel);
                delete(sliders(i).UserData.valLabel);
            end
        end
        delete(sliders);

        n_sliders = size(values, 2);
        panelHeight = max(100, n_sliders * sliderSpacing + 30);

        figHeight = topAreaHeight + panelHeight + bottomMargin + tabHeaderHeight;
        figHeight = max(figHeight, minFigHeight);

        fig.Position(4) = figHeight;
        tabGroup.Position = [0 0 figWidth figHeight];

        innerH = figHeight - tabHeaderHeight;
        instrLabel.Position = [30 innerH-40 figWidth-60 22];
        editBox.Position = [30 innerH-75 figWidth-180 30];
        generateBtn.Position = [figWidth-135 innerH-75 105 30];

        sliderPanel.Position = [ ...
            panelMargin, ...
            bottomMargin, ...
            figWidth - 2*panelMargin, ...
            panelHeight];

        sliders = gobjects(n_sliders, 1);

        for k = 1:n_sliders
            y = panelHeight - 40 - (k-1)*sliderSpacing;

            value = values(2, k);
            sliderMin = values(1, k);
            sliderMax = values(3, k);

            nameLabel = uilabel(sliderPanel, ...
                'Position', [10 y-8 100 22], ...
                'Text', sprintf('%s', names{k}));

            sliders(k) = uislider(sliderPanel, ...
                'Position', [sliderX y sliderWidth 3], ...
                'Limits', [sliderMin sliderMax], ...
                'Value', value);

            valueLabel = uilabel(sliderPanel, ...
                'Position', [sliderX + sliderWidth + 10 y-8 60 22], ...
                'Text', sprintf('%.3g', value));

            sl_indo.number = k;
            sl_indo.nameLabel = nameLabel;
            sl_indo.valLabel = valueLabel;
            sliders(k).UserData = sl_indo;

            sliders(k).ValueChangedFcn = @(src,event)sliderChanged(src, event, editBox);
            sliders(k).ValueChangingFcn = @(src,event)sliderChanging(src, event, editBox);
        end
    end

%--------------------------------------------------------------
% DnD cuts resolution & spaghetti plotting (from app_config)
%--------------------------------------------------------------
    function [fg, dnd_pannels] = resolve_and_plot_cuts(forceReplot)
        fg = findobj('Tag', 'Spaghetty_Plot_forSliders');
        needsReplot = forceReplot || plot_dirty || isempty(fg) || ~all(isgraphics(fg));
        if ~needsReplot
            fg = fg(1);
            dnd_pannels = fg.UserData;
            return;
        end

        old_fg = fg;
        if isempty(app_config.wdisp)
            app_config.wdisp = default_spaghetti_wdisp_();
        end

        try
            [dnd_pannels, fg] = get_spaghetti_from_inputs_and_plot_it_(app_config);
            if ~isempty(old_fg)
                stale = old_fg(isgraphics(old_fg) & old_fg ~= fg);
                if ~isempty(stale)
                    delete(stale);
                end
            end
            fg.Tag = 'Spaghetty_Plot_forSliders';
            fg.UserData = dnd_pannels;
            plot_dirty = false;
        catch ME
            fg = [];
            dnd_pannels = [];
            uialert(fig, ...
                sprintf('Failed to plot DnD cuts:\n%s', ME.message), ...
                'DnD Cuts Error');
        end
    end

%--------------------------------------------------------------
% Overplot function resolution & invocation (from app_config)
%--------------------------------------------------------------
    function fh = resolve_overplot_handle()
        funcVal = app_config.dispFunc;
        if isa(funcVal, 'function_handle')
            fh = funcVal;
            return;
        end
        funcStr = strtrim(char(funcVal));
        if isempty(funcStr)
            funcStr = default_disp_fcn;
            app_config.dispFunc = funcStr;
            overplotEdit.Value = funcStr;
        end
        if startsWith(funcStr, '@(')
            fh = str2func(funcStr);
            return;
        end
        if startsWith(funcStr, '@')
            funcStr = strtrim(funcStr(2:end));
        end
        if isfile(funcStr) || endsWith(funcStr, '.m', 'IgnoreCase', true)
            [fdir, fname] = fileparts(funcStr);
            if ~isfile(funcStr)
                error('Dispersion function file not found: %s', funcStr);
            end
            if ~isempty(fdir)
                curWhich = which(fname);
                if isempty(curWhich) || ~strcmpi(fileparts(curWhich), fdir)
                    addpath(fdir);
                end
            end
            fh = str2func(fname);
        else
            if isempty(which(funcStr))
                error('Dispersion function "%s" was not found on the MATLAB path.', funcStr);
            end
            fh = str2func(funcStr);
        end
    end

    function call_overplot_fcn(fg, pl_pannels, param)
        try
            disp_fh = resolve_overplot_handle();
            build_and_show_dispersion_model_(fg, pl_pannels, param, disp_fh);
        catch ME
            uialert(fig, ...
                sprintf('Failed to run dispersion function "%s":\n%s', char(app_config.dispFunc), ME.message), ...
                'Dispersion Function Error');
        end
    end

%--------------------------------------------------------------
% Slider callbacks
%--------------------------------------------------------------
    function sliderChanging(src, new_value, editBox)
        if ~isnumeric(new_value)
            new_value = new_value.Value;
        end
        label = src.UserData.valLabel;
        n_slider = src.UserData.number;
        label.Text = sprintf('%.3g', new_value);

        [fg, pl_pannels] = resolve_and_plot_cuts(false);
        if isempty(fg) || ~isgraphics(fg)
            return;
        end

        values = editBox.UserData.values;
        values(2, n_slider) = new_value;
        editBox.UserData.values = values;
        param = values(2, :);
        call_overplot_fcn(fg, pl_pannels, param);
    end

    function sliderChanged(src, ~, editBox)
        sliderChanging(src, src.Value, editBox);
        change_and_save_editbox_values(editBox);
    end

    function change_and_save_editbox_values(editBox)
        res = editBox.UserData;
        if ~isstruct(res) || ~isfield(res, 'names') || isempty(res.names)
            return;
        end
        names = res.names;
        values = res.values;
        n_boxes = numel(names);
        sub_val = cell(1, n_boxes);
        for i = 1:n_boxes
            sub_val{i} = sprintf('%s:%.3g,%.3g,%.3g', names{i}, values(:, i));
        end
        textValue = strjoin(sub_val, '; ');
        editBox.Value = textValue;
        app_config.sliders_init = textValue;
        save_single_field_safe_('sliders_init');
    end
end
