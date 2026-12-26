function all_data = convert_spaghetti_from_pannels(dnd_data_in)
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
    projs = [...
        line_proj([1,0,0],[0,1,0],'type','aaa'), ... % GH
        line_proj([-1/2,1/2,0],[1/2,1/2,0],'type','aaa','offset',[1,0,0]), ... % HN
        line_proj([-1/2,-1/2,0],[1/2,-1/2,0],'type','aaa','offset',[1/2,1/2,0]), ... % NG
        line_proj([1/2,1/2,1/2],[1/2,1/2,-1/2],'type','aaa'), ... % GP
        line_proj([0,0,-1/2],[-1/2,-1/2,0],'type','aaa','offset',[1/2,1/2,1/2]) ... % PN
        ];    

    wdisp = repmat(d2d(),1,n_pannels);
    all_data = repmat(struct('combined_ds',[],'data_ranges',[]),1,n_pannels);
    for i=1:n_pannels
        ld = load(fullfile(pannels_folder,pannels{i}));
        all_data(i).combined_ds = ld.pan_data.combined_ds;
        all_data(i).data_ranges = ld.pan_data.data_ranges;
    end
    comb_ranges = cell(1,n_pannels);
    for i=1:n_pannels
        projs(i).alatt = 2.844;
        projs(i).angdeg = 90;        
        wdisp(i) = all_data(i).combined_ds.data;
        wdisp(i).proj = projs(i);
        comb_ranges{i} = all_data(i).data_ranges;
    end
    labels = {'G','H','N','G','P','N'};
end
save('spaghetti_old_pannels',"wdisp","labels","comb_ranges")
