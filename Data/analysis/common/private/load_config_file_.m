function [sText, sCuts, sFunc] = load_config_file_(cfgFile)
% inputs: 
default_slider_text = [...
    ' Seff:0.1,2; gap:0,0,10; J0:10,30,50; J1:-30,10,30;' ...
    'J2:-10,-5,30; J3:-20,10,30; J4:-10,10,10; J5:-5,1,5'];
default_cuts_source = '';
default_disp_fcn = 'disp_bcc_hfm';

sText = default_slider_text;
sCuts = 'from_config_file';
sFunc = default_disp_fcn;
save_config = false;
if ~isempty(cfgFile) && isfile(cfgFile)
    ld = load(cfgFile);
    if isfield(ld, 'sliders_description') && ~isempty(ld.sliders_description)
        sText = char(ld.sliders_descriptions);
    else
        save_config = true;
        sliders_descriptions = sText;
    end
    if isfield(ld, 'wdisp')
        sCuts = char(ld.wdisp);
        if strcmp(strtrim(sCuts), 'from_config_file')
            sCuts = default_cuts_source;
        end
    else

    end
    if isfield(ld, 'dispFunc') && ~isempty(ld.dispFunc)
        sFunc = char(ld.dispFunc);
    end
end
end
