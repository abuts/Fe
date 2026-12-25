function [names, values, ok] = parse_text_input_(editBox,fig,restart_fileName)
% function processes list of values placed in sliders input box and
% parses them preparing data in the form, suitable for using in
% generate sliders function.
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
