function [fg,pl_pannels]  = build_or_show_spaghetti_(dnd_data_in,force_replot)
% Build spaghetti plot if it is not present and show it to the users
% setting source information for this plot as the UserData field of the
% plot.
%
% If spaghetty plot is already present, get access to it and 
% return source information from UserData field

if nargin < 1
    dnd_data_in = [];
end
if nargin < 2 || isempty(force_replot)
    force_replot = false;
end

fg = findobj('Tag','Spaghetty_Plot_withSliders');
if force_replot && ~isempty(fg) && any(isgraphics(fg))
    delete(fg(isgraphics(fg)));
    fg = [];
end

if ~isempty(fg) && isgraphics(fg)
    pl_pannels = fg.UserData;
else
    [pl_pannels,fg] = get_spaghetti_from_inputs_and_plot_it_(dnd_data_in);
    fg.Tag = 'Spaghetty_Plot_withSliders';
    fg.UserData = pl_pannels;
    fg.Name = 'Dispersion search area';
end
end