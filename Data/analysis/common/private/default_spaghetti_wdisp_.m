function dnd_pannels = default_spaghetti_wdisp_()
%DEFAULT_SPAGHETTI_WDISP_ Build the default 5-panel bcc Fe d2d array.
projs = [...
    line_proj([1,0,0],[0,1,0]), ... % GH
    line_proj([-1/2,1/2,0],[1/2,1/2,0],'offset',[1,0,0]), ... % HN
    line_proj([-1/2,-1/2,0],[1/2,-1/2,0],'offset',[1/2,1/2,0]), ... % NG
    line_proj([1/2,1/2,1/2],[1/2,1/2,-1/2]), ... % GP
    line_proj([0,0,-1/2],[-1/2,-1/2,0],'offset',[1/2,1/2,1/2]) ... % PN
    ];
n_projs = numel(projs);
dnd_pannels = repmat(d2d(), 1, n_projs);
for i = 1:n_projs
    pr = projs(i);
    pr.alatt = 2.84;
    pr.angdeg = 90;
    ax = pr.get_proj_axes_block(cell(1,4), {[0,0.02,1],[-0.1,0.1],[-0.1,0.1],[0,4,500]});
    dnd_pannels(i) = d2d(ax, pr);
end
end
