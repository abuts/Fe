function [fit_par,fit_obj] = run_fit_method_comparison(cuts_list,init_fg,free_sw_param,bg_param,bfree,simulate)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here

kk = tobyfit(cuts_list{:});
kk = kk.set_local_foreground;
kk = kk.set_fun(@sqw_iron_gj_par);

kk = kk.set_pin(init_fg);
kk = kk.set_free(free_sw_param);
kk = kk.set_bind( ...
    {[3,2],[3,1],1},{[3,3],[3,1],1}, ...
    {[4,2],[4,1],1},{[4,3],[4,1],1}, ...
    {[6,2],[6,1],1},{[6,3],[6,1],1}, ...
    {[7,2],[7,1],1},{[7,3],[7,1],1}, ...
    {[8,2],[8,1],1},{[8,3],[8,1],1}, ...
    {[9,2],[9,1],1},{[9,3],[9,1],1});


kk = kk.set_bfun (@exp_bg2D); % set_bfun sets the background functions

kk = kk.set_bpin (bg_param);  % initial background constant and gradient
kk = kk.set_bfree ({bfree,bfree,bfree});

kk = kk.set_options('list',2);

if simulate
    [fit_obj,fit_par] = kk.simulate();
else
    [fit_obj,fit_par] = kk.fit();    
end



end