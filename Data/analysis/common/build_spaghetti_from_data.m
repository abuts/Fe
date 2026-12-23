function [pl_pannels,fg] = build_spaghetti_from_data(dnd_data_in)
% Build spaghetti plot from provided DnD cuts array (or default panel files).
if nargin < 1 || isempty(dnd_data_in)
    pannels_folder = 'e:\SHARE\Fe\Data\analysis\05_spagett_plot\spagh_pannels_data';

    % list of pannels to draw
    pannels = {'GH_100_data.mat',...
        'HN_010_0p50p50_data.mat',...
        'NG_110_data.mat',...
        'GP_0p50p50p5_data.mat',...
        'PN_0p50p50p5_0p50p50_data_T1.mat' };
    n_pannels = numel(pannels);

    dnd_data = repmat(d2d(),1,n_pannels);
    all_data = repmat(struct('combined_ds',[],'data_ranges',[]),1,n_pannels);
    for i=1:n_pannels
        ld = load(fullfile(pannels_folder,pannels{i}));
        all_data(i).combined_ds = ld.pan_data.combined_ds;
        all_data(i).data_ranges = ld.pan_data.data_ranges;
    end
    for i=1:n_pannels
        dnd_data(i) = all_data(i).combined_ds.data;
    end
    labels = {'G','H','N','G','P','N'};
    [pl_pannels,~,fg,ah] = spaghetti_plot(dnd_data,'labels',labels);
else
    dnd_data = dnd_data_in;
    all_data = [];
    [pl_pannels,~,fg,ah] = spaghetti_plot(dnd_data);
end

lz 0 1;
if ~isempty(all_data)
    n_pannels = numel(all_data);
    pan0 = zeros(1,n_pannels+1);
    all_x = cell(1,n_pannels);
    all_y = cell(1,n_pannels);
    for i=1:n_pannels
        x_range = min_max(0.5*(pl_pannels(i).x(1:end-1)+pl_pannels(i).x(2:end)));
        pan0(i+1) = pan0(i)+x_range(2);
        all_y{i} = all_data(i).data_ranges(2,:);
        all_x{i} = repmat([pan0(i);pan0(i+1)],1,numel(all_y{i}));
        all_y{i} = [all_y{i};all_y{i}];
    end
    ax = [all_x{:}]; ay = [all_y{:}];
    line(ah,ax,ay,'Color','red','LineStyle','--');
end
keep_figure;