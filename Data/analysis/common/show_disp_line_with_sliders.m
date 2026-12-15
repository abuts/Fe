function show_disp_line_with_sliders()
%--------------------------------------------------------------
% Layout parameters
%--------------------------------------------------------------
figWidth = 640;         % Main window width
minFigHeight = 320;     % Minimum main window height (fits initialization tab)

tabHeaderHeight = 30;   % Approximate height of uitabgroup header bar
panelMargin = 20;       % Margin around slider panel
sliderSpacing = 50;     % Vertical distance between sliders
sliderWidth = 370;      % Slider length
sliderX = 150;          % Slider horizontal position

topAreaHeight = 90;     % Textbox + Generate button area inside Sliders tab
bottomMargin = 20;

root_path = fileparts(mfilename('fullpath'));
restart_fileName = fullfile(root_path, 'show_disp_line_wit_sliders_settings.mat');

default_slider_text = ['gamma:10,20,100;' ...
    ' Seff:0.1,2; gap:0,0,10; J0:10,30,50; J1:-30,10,30;' ...
    'J2:-10,-5,30; J3:-20,10,30; J4:-10,10,10; J5:-5,1,5'];
default_cuts_source = 'build_spaghetti_from_data';
default_overplot_fcn = 'build_and_show_dispersion_model';

[init_settings, init_cuts_source, init_overplot_fcn] = load_config_file(restart_fileName);
active_cuts_source = '';

%--------------------------------------------------------------
% Main figure and tab group
%--------------------------------------------------------------
fig = uifigure( ...
    'Name', 'Variable Slider GUI', ...
    'Position', [100 100 figWidth minFigHeight]);

tabGroup = uitabgroup(fig, ...
    'Position', [0 0 figWidth minFigHeight]);

slidersTab = uitab(tabGroup, 'Title', 'Sliders');
initTab = uitab(tabGroup, 'Title', 'initialization');

%--------------------------------------------------------------
% Tab 1: Sliders
%--------------------------------------------------------------
tabInnerHeight = minFigHeight - tabHeaderHeight;

instrLabel = uilabel(slidersTab, ...
    'Position', [30 tabInnerHeight-40 figWidth-60 22], ...
    'Text', 'Enter set of values in the form Name1:min1,max;Name2:min2,max2;... separated by semicolon');

editBox = uieditfield(slidersTab, 'text', ...
    'Position', [30 tabInnerHeight-75 figWidth-180 30], ...
    'Value', init_settings);

generateBtn = uibutton(slidersTab, ...
    'Position', [figWidth-135 tabInnerHeight-75 105 30], ...
    'Text', 'Generate', ...
    'ButtonPushedFcn', @(~,~)GenerateSliders(editBox, false));

sliderPanel = uipanel(slidersTab, ...
    'Position', [panelMargin bottomMargin figWidth-2*panelMargin 100], ...
    'Title', 'Sliders');

sliders = gobjects(0);

%--------------------------------------------------------------
% Tab 2: initialization
%--------------------------------------------------------------
initGrid = uigridlayout(initTab, [8, 3], ...
    'Padding', [20 20 20 20], ...
    'RowSpacing', 8, ...
    'ColumnSpacing', 8, ...
    'RowHeight', {20, 30, 20, 30, 20, 30, 36, '1x'}, ...
    'ColumnWidth', {'1x', 100, 100});

cutsLabel = uilabel(initGrid, ...
    'Text', '1) DnD cuts array (workspace variable, expression, or .mat file(s)):');
cutsLabel.Layout.Row = 1;
cutsLabel.Layout.Column = [1 3];

cutsEdit = uieditfield(initGrid, 'text', ...
    'Value', init_cuts_source, ...
    'Tooltip', 'Enter workspace d2d/IX_dataset_2d variable name, .mat file path(s) separated by ";", or build_spaghetti_from_data');
cutsEdit.Layout.Row = 2;
cutsEdit.Layout.Column = 1;

cutsBrowseBtn = uibutton(initGrid, ...
    'Text', 'Browse .mat...', ...
    'ButtonPushedFcn', @(~,~)browseCutsFiles());
cutsBrowseBtn.Layout.Row = 2;
cutsBrowseBtn.Layout.Column = 2;

cutsWsBtn = uibutton(initGrid, ...
    'Text', 'Workspace...', ...
    'ButtonPushedFcn', @(~,~)browseWorkspaceCuts());
cutsWsBtn.Layout.Row = 2;
cutsWsBtn.Layout.Column = 3;

overplotLabel = uilabel(initGrid, ...
    'Text', '2) Function to overplot spaghetti plot (name, @handle, or .m file):');
overplotLabel.Layout.Row = 3;
overplotLabel.Layout.Column = [1 3];

overplotEdit = uieditfield(initGrid, 'text', ...
    'Value', init_overplot_fcn, ...
    'Tooltip', 'Function accepting (fg, pl_pannels, param) or (pl_pannels, param)');
overplotEdit.Layout.Row = 4;
overplotEdit.Layout.Column = [1 2];

overplotBrowseBtn = uibutton(initGrid, ...
    'Text', 'Browse .m...', ...
    'ButtonPushedFcn', @(~,~)browseOverplotFunc());
overplotBrowseBtn.Layout.Row = 4;
overplotBrowseBtn.Layout.Column = 3;

configLabel = uilabel(initGrid, ...
    'Text', '3) Configuration file (.mat) for initial settings:');
configLabel.Layout.Row = 5;
configLabel.Layout.Column = [1 3];

configEdit = uieditfield(initGrid, 'text', ...
    'Value', restart_fileName, ...
    'Tooltip', 'MAT-file storing slider settings, DnD cuts source, and overplot function');
configEdit.Layout.Row = 6;
configEdit.Layout.Column = 1;

configBrowseBtn = uibutton(initGrid, ...
    'Text', 'Browse...', ...
    'ButtonPushedFcn', @(~,~)browseConfigFile());
configBrowseBtn.Layout.Row = 6;
configBrowseBtn.Layout.Column = 2;

configSaveAsBtn = uibutton(initGrid, ...
    'Text', 'Save As...', ...
    'ButtonPushedFcn', @(~,~)saveAsConfigFile());
configSaveAsBtn.Layout.Row = 6;
configSaveAsBtn.Layout.Column = 3;

loadConfigBtn = uibutton(initGrid, ...
    'Text', 'Load Config', ...
    'ButtonPushedFcn', @(~,~)loadSelectedConfig());
loadConfigBtn.Layout.Row = 7;
loadConfigBtn.Layout.Column = 2;

applySaveBtn = uibutton(initGrid, ...
    'Text', 'Apply & Save', ...
    'ButtonPushedFcn', @(~,~)applyAndSaveInit());
applySaveBtn.Layout.Row = 7;
applySaveBtn.Layout.Column = 3;

% Create initial sliders and plot
GenerateSliders(editBox, false);

%--------------------------------------------------------------
% Initialization tab callbacks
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
    end

    function browseWorkspaceCuts()
        vars = evalin('base', 'whos');
        if isempty(vars)
            uialert(fig, 'Base workspace is empty.', 'No DnD Cuts Found');
            return;
        end
        validMask = ismember({vars.class}, {'d2d', 'IX_dataset_2d'});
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
        if isempty(cfgFile) || ~isfile(cfgFile)
            uialert(fig, ...
                sprintf('Configuration file not found:\n%s', cfgFile), ...
                'File Not Found');
            return;
        end
        restart_fileName = cfgFile;
        [sText, sCuts, sFunc] = load_config_file(restart_fileName);
        editBox.Value = sText;
        cutsEdit.Value = sCuts;
        overplotEdit.Value = sFunc;
        GenerateSliders(editBox, true);
    end

    function applyAndSaveInit()
        cfgFile = strtrim(configEdit.Value);
        if isempty(cfgFile)
            uialert(fig, 'Please specify a configuration file path.', 'Invalid Input');
            return;
        end
        restart_fileName = cfgFile;
        if isstruct(editBox.UserData)
            editBox.UserData.restart_file = restart_fileName;
        end
        GenerateSliders(editBox, true);
        change_and_save_editbox_values(editBox);
    end

    function [sText, sCuts, sFunc] = load_config_file(cfgFile)
        sText = default_slider_text;
        sCuts = default_cuts_source;
        sFunc = default_overplot_fcn;
        if ~isempty(cfgFile) && isfile(cfgFile)
            ld = load(cfgFile);
            if isfield(ld, 'textValue') && ~isempty(ld.textValue)
                sText = char(ld.textValue);
            end
            if isfield(ld, 'dndCutsSource') && ~isempty(ld.dndCutsSource)
                sCuts = char(ld.dndCutsSource);
            end
            if isfield(ld, 'overplotFunc') && ~isempty(ld.overplotFunc)
                sFunc = char(ld.overplotFunc);
            end
        end
    end

%--------------------------------------------------------------
% Callback for Generate button
%--------------------------------------------------------------
    function GenerateSliders(editBox, forceReplot)
        if nargin < 2
            forceReplot = false;
        end
        [names, values, ok] = parse_text_input(editBox);
        if ~ok
            return;
        end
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
        % Delete old sliders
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

    function [names, values, ok] = parse_text_input(editBox)
        ok = false;
        names = {};
        values = [];
        text = editBox.Value;
        blocks = strsplit(text, ';');
        n_sliders = numel(blocks);
        if n_sliders == 1 && isempty(strtrim(blocks{1}))
            uialert(fig, ...
                'Please enter at least one numeric value.', ...
                'Invalid input');
            return;
        end
        names = cell(1, n_sliders);
        values = zeros(3, n_sliders);
        valid_blocks = true(1, n_sliders);
        for i = 1:numel(blocks)
            blk = strtrim(blocks{i});
            if isempty(blk)
                valid_blocks(i) = false;
                continue;
            end
            block_info = strsplit(blk, ':');
            if numel(block_info) ~= 2
                uialert(fig, ...
                    sprintf('Problem with slider N%d ("%s"): expected Name:min,val,max', i, blk), ...
                    'Invalid input');
                return;
            end
            names{i} = regexprep(block_info{1}, '^\s+|\s+$', '');
            val_s = strsplit(block_info{2}, {',', ' '});
            valid = cellfun(@(x)~isempty(x), val_s);
            val_d = str2double(val_s(valid));
            if isempty(val_d) || any(isnan(val_d))
                uialert(fig, ...
                    sprintf('Problem with slider N%d, name %s: non-numeric values.', i, names{i}), ...
                    'Invalid input');
                return;
            end
            min_val = val_d(1);
            max_val = val_d(end);
            if numel(val_d) == 2
                mid_val = 0.5*(min_val + max_val);
            elseif numel(val_d) == 3
                mid_val = val_d(2);
            else
                uialert(fig, ...
                    sprintf('Problem with slider N%d, name %s\n%s', ...
                    i, names{i}, ...
                    'Initial slider values must be two or three numbers separated by spaces or commas'), ...
                    'Invalid input');
                return;
            end
            if min_val >= max_val
                uialert(fig, ...
                    sprintf('Max slider value %g should be larger than min slider value %g', ...
                    max_val, min_val), ...
                    'Invalid input');
                return;
            end
            values(1, i) = min_val;
            values(2, i) = mid_val;
            values(3, i) = max_val;
        end
        names = names(valid_blocks);
        values = values(:, valid_blocks);
        result.names = names;
        result.values = values;
        result.restart_file = restart_fileName;
        editBox.UserData = result;
        ok = true;
    end

%--------------------------------------------------------------
% DnD cuts resolution & spaghetti plotting
%--------------------------------------------------------------
    function [fg, pl_pannels] = resolve_and_plot_cuts(forceReplot)
        fg = findobj('Tag', 'Fe_Spaghetty_Plot');
        src = strtrim(cutsEdit.Value);
        if isempty(src)
            src = default_cuts_source;
            cutsEdit.Value = src;
        end

        if ~forceReplot && ~isempty(fg) && all(isgraphics(fg)) && strcmp(src, active_cuts_source)
            fg = fg(1);
            pl_pannels = fg.UserData;
            return;
        end

        if ~isempty(fg) && any(isgraphics(fg))
            delete(fg(isgraphics(fg)));
        end

        if strcmp(src, default_cuts_source) || strcmp(src, ['@', default_cuts_source])
            [fg, pl_pannels] = build_or_show_spaghetty();
            active_cuts_source = src;
            return;
        end

        try
            dnd_data = load_dnd_cuts_from_source(src);
            [pl_pannels, ~, fg] = spaghetti_plot(dnd_data);
            fg.Tag = 'Fe_Spaghetty_Plot';
            fg.UserData = pl_pannels;
            fg.Name = 'Fe Dispersion search area';
            active_cuts_source = src;
        catch ME
            fg = [];
            pl_pannels = [];
            uialert(fig, ...
                sprintf('Failed to load or plot DnD cuts from "%s":\n%s', src, ME.message), ...
                'DnD Cuts Error');
        end
    end

    function dnd_data = load_dnd_cuts_from_source(src)
        parts = strtrim(strsplit(src, ';'));
        parts = parts(~cellfun(@isempty, parts));
        if numel(parts) > 1 || isfile(parts{1}) || endsWith(parts{1}, '.mat', 'IgnoreCase', true)
            cut_cells = {};
            for idx = 1:numel(parts)
                fpath = parts{idx};
                if ~isfile(fpath)
                    error('DnD cuts file not found: %s', fpath);
                end
                ld = load(fpath);
                extracted = extract_dnd_from_struct(ld);
                if isempty(extracted)
                    error('No d2d or IX_dataset_2d array found in file: %s', fpath);
                end
                cut_cells{end+1} = reshape(extracted, 1, []); %#ok<AGROW>
            end
            dnd_data = [cut_cells{:}];
        else
            dnd_data = evalin('base', src);
            if isempty(dnd_data) || ~(isa(dnd_data, 'd2d') || isa(dnd_data, 'IX_dataset_2d'))
                error('Expression "%s" must evaluate to a non-empty d2d or IX_dataset_2d array.', src);
            end
        end
    end

    function cuts = extract_dnd_from_struct(ld)
        cuts = [];
        fnames = fieldnames(ld);
        for idx = 1:numel(fnames)
            val = ld.(fnames{idx});
            if ~isempty(val) && (isa(val, 'd2d') || isa(val, 'IX_dataset_2d'))
                cuts = val;
                return;
            elseif isstruct(val) && isfield(val, 'combined_ds') && ...
                    isfield(val.combined_ds, 'data') && ...
                    (isa(val.combined_ds.data, 'd2d') || isa(val.combined_ds.data, 'IX_dataset_2d'))
                cuts = val.combined_ds.data;
                return;
            end
        end
    end

%--------------------------------------------------------------
% Overplot function resolution & invocation
%--------------------------------------------------------------
    function fh = resolve_overplot_handle()
        funcStr = strtrim(overplotEdit.Value);
        if isempty(funcStr)
            funcStr = default_overplot_fcn;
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
                error('Overplot function file not found: %s', funcStr);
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
                error('Overplot function "%s" was not found on the MATLAB path.', funcStr);
            end
            fh = str2func(funcStr);
        end
    end

    function call_overplot_fcn(fg, pl_pannels, param)
        try
            fh = resolve_overplot_handle();
            n_args = nargin(fh);
            if n_args == 3
                fh(fg, pl_pannels, param);
            elseif n_args == 2
                overplot_with_two_arg_fcn(fh, fg, pl_pannels, param);
            else
                try
                    fh(fg, pl_pannels, param);
                catch ME
                    if strcmp(ME.identifier, 'MATLAB:TooManyInputs') || ...
                            strcmp(ME.identifier, 'MATLAB:narginchk:tooManyInputs')
                        overplot_with_two_arg_fcn(fh, fg, pl_pannels, param);
                    else
                        rethrow(ME);
                    end
                end
            end
        catch ME
            uialert(fig, ...
                sprintf('Failed to run overplot function "%s":\n%s', overplotEdit.Value, ME.message), ...
                'Overplot Function Error');
        end
    end

    function overplot_with_two_arg_fcn(fh, fg, pl_pannels, param)
        figure(fg);
        hold on;
        pl = findobj(fg, 'Tag', 'Fe_Dispersion_model');
        if ~isempty(pl) && any(isgraphics(pl))
            delete(pl(isgraphics(pl)));
        end
        ax = fg.CurrentAxes;
        if ~isempty(ax) && isgraphics(ax)
            ax.Title.String = num2str(param(:)');
        end
        pl = fh(pl_pannels, param);
        if ~isempty(pl) && all(isgraphics(pl))
            set(pl, 'LineWidth', 2, 'Color', 'r', 'Tag', 'Fe_Dispersion_model');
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
        dndCutsSource = strtrim(cutsEdit.Value);
        overplotFunc = strtrim(overplotEdit.Value);
        cfgFile = strtrim(configEdit.Value);
        if isempty(cfgFile)
            cfgFile = res.restart_file;
        end
        save(cfgFile, 'textValue', 'dndCutsSource', 'overplotFunc');
    end
end
