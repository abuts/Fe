function build_and_show_dispersion_model_(fg,pl_pannels,param,disp_fun)
% find spaghetti plot or build it from input parameters
% and add dispersion model to this spaghetti plot

if nargin < 4 || isempty(disp_fun)
    disp_fun = @disp_bcc_hfm;
end

figure(fg);
hold on;
pl = findobj(fg,'Tag','Dispersion_model_over_spaghetti');
if ~isempty(pl)
    if isgraphics(pl)
        delete(pl);
    end
end

ax = fg.CurrentAxes;
ax.Title.String = num2str(param(:)');

pl = sw_plot_from_proj_data_(pl_pannels,param,disp_fun);
pl.LineWidth = 2;
pl.Color = 'r';
pl.Tag = 'Dispersion_model_over_spaghetti';

end
