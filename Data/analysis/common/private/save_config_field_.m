function save_config_field_(cfgFile, cfg, fieldName)
%SAVE_CONFIG_FIELD_ Save full configuration or update a single field in a .mat file.
%
%   save_config_field_(cfgFile, cfg)
%       Writes all fields of cfg as top-level variables in cfgFile.
%
%   save_config_field_(cfgFile, cfg, fieldName)
%       When cfgFile already exists and fieldName is non-empty, updates only
%       fieldName in cfgFile using '-append' so other variables are untouched.
%       When cfgFile does not exist, creates it with the full cfg structure.

if isempty(cfgFile)
    return;
end

cfgDir = fileparts(cfgFile);
if ~isempty(cfgDir) && ~isfolder(cfgDir)
    mkdir(cfgDir);
end

if nargin >= 3 && ~isempty(fieldName) && isfile(cfgFile)
    tmp_cfg = struct();
    tmp_cfg.(fieldName) = cfg.(fieldName);
    save(cfgFile, '-struct', 'tmp_cfg', fieldName, '-append');
else
    full_cfg = cfg;
    save(cfgFile, '-struct', 'full_cfg');
end
end
