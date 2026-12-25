function [sText, sCuts, sFunc] = load_config_file_(cfgFile)
% inputs: 
default_slider_text = ['gamma:10,20,100;' ...
    ' Seff:0.1,2; gap:0,0,10; J0:10,30,50; J1:-30,10,30;' ...
    'J2:-10,-5,30; J3:-20,10,30; J4:-10,10,10; J5:-5,1,5'];
default_cuts_source = '';
default_disp_fcn = 'disp_bcc_hfm';

sText = default_slider_text;
sCuts = default_cuts_source;
sFunc = default_disp_fcn;
if ~isempty(cfgFile) && isfile(cfgFile)
    ld = load(cfgFile);
    if isfield(ld, 'textValue') && ~isempty(ld.textValue)
        sText = char(ld.textValue);
    end
    if isfield(ld, 'dndCutsSource')
        sCuts = char(ld.dndCutsSource);
        if strcmp(strtrim(sCuts), 'build_spaghetti_from_data')
            sCuts = default_cuts_source;
        end
    end
    if isfield(ld, 'dispFunc') && ~isempty(ld.dispFunc)
        sFunc = char(ld.dispFunc);
    end
end
end
