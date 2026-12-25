function [pannels,fg] = get_spaghetti_from_inputs_and_plot_it_(data_in)
% Build spaghetti plot from provided DnD cuts array, file containing this
% array with some additional parameters.
if nargin < 1 || isempty(dnd_data_in)
    projs = [...
        line_proj([1,0,0],[0,1,0]), ... % GH
        line_proj([-1/2,1/2,0],[1/2,1/2,0],'offset',[1,0,0]),... %HN
        line_proj([-1/2,-1/2,0],[1/2,-1/2,0],'offset',[1/2,1/2,0]),... %NG
        line_proj([1/2,1/2,1/2],[1/2,1/2,-1/2]),... % GP
        line_proj([0,0,-1/2],[-1/2,-1/2,0],'offset',[1/2,1/2,1/2])... %PN
        ];
    n_projs = numel(projs);
    dnd_pannels = repmat(d2d(),1,n_projs );
    for i=1:n_projs
        pr = projs(i);
        pr.alatt = 2.84;
        pr.angdeg = 90;
        ax = pr.get_proj_axes_block(cell(1,4),{[0,0.02,1],[-0.1,0.1],[-0.1,0.1],[0,4,500]});
        d2dn = d2d(ax,pr);
        %d2dn = sqw_eval(sqw(d2dn),default_param);
        dnd_pannels(i) = d2dn;
    end
    comb_ranges = [];
    argi = {'labels',{'G','H','N','G','P','N'}};
elseif isfile(data_in) && endsWith(data_in, '.mat', 'IgnoreCase', true)
    ld = load(data_in);
    [dnd_pannels,comb_ranges,argi] = process_spagetti_arguments(ld);
elseif isstruct(data_in)
    [dnd_pannels,comb_ranges,argi] = process_spagetti_arguments(data_in);
elseif isa(data_in,"d2d")
    dnd_pannels = data_in;
    comb_ranges= [];
else

end
[pl_pannels,~,fg,ah] = spaghetti_plot(dnd_pannels,argi{:});
pannels = struct();
pannels.dnd_pannels = dnd_pannels;
pannels.pl_pannels  = pl_pannels;

lz 0 1;
if ~isempty(comb_ranges)
    n_pannels = numel(all_data);
    pan0 = zeros(1,n_pannels+1);
    all_x = cell(1,n_pannels);
    all_y = cell(1,n_pannels);
    for i=1:n_pannels
        x_range = min_max(0.5*(dnd_pannels(i).x(1:end-1)+dnd_pannels(i).x(2:end)));
        pan0(i+1) = pan0(i)+x_range(2);
        all_y{i} = comb_ranges(i).data_ranges(2,:);
        all_x{i} = repmat([pan0(i);pan0(i+1)],1,numel(all_y{i}));
        all_y{i} = [all_y{i};all_y{i}];
    end
    ax = [all_x{:}]; ay = [all_y{:}];
    line(ah,ax,ay,'Color','red','LineStyle','--');
end
keep_figure;
end

function [dnd_pannels,comb_ranges,argi] = process_spagetti_arguments(input_strct)
if ~isfield(input_strct,'wdisp')
    error('HORACE:disp_line:invalid_argument', ...
        'input structure or file does not have field "wdisp" in it');
end
dnd_pannels = input_strct.wdisp;
if isfield(input_strct,'labels')
    argi = {'labels',input_strct.labels};
end
if isfield(input_strct,'comb_ranges')
    comb_ranges = input_struct.comb_ranges;
end
end