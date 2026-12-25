function pl = sw_plot_from_proj_data_(pl_pannels,par,disp_fun)

if nargin < 3 || isempty(disp_fun)
    disp_fun = @disp_bcc_hfm;
elseif ischar(disp_fun) || (isstring(disp_fun) && isscalar(disp_fun))
    disp_fun = str2func(char(disp_fun));
end

n_pannels = numel(pl_pannels.dnd_pannels);
%rlu = [0,0,0;1,0,0;1/2,1/2,0;0,0,0;1/2,1/2,1/2;1/2,1/2,0]';
hp = cell(1,n_pannels);
xp = cell(1,n_pannels);
if ~exist('par','var')
    gap = 0;    %
    kB=8.6173324e-2;
    gamma = 10;
    T = 8;
    Seff =1;      %1.4489;
    J0 = 35;
    par = [Seff, gap, J0, 5.5, 10, 10.0, 0, 0];
end
%x_start = 0;
dnd_pan = pl_pannels.dnd_pannels;
ix_pan  = pl_pannels.pl_pannels;
for i=1:n_pannels
    pdnd = dnd_pan(i);
    pixd = ix_pan(i);

    if numel(pixd.x) == size(pixd.signal,1)
        x_path = pixd.x;
    else
        x_path = 0.5*(pixd.x(1:end-1)+pixd.x(2:end));
    end
    xp{i} = x_path;    
    %x_range = min_max(x_path);
    %xp{i} = x_path+x_start;
    %x_start = x_start+x_range(2);

    img_path = [0.5;0;0]*(pdnd.p{1}(1:end-1)+pdnd.p{1}(2:end));
    proj = pdnd.proj;
    hkl = proj.transform_img_to_hkl(img_path);

    %hkl = hkl_path_from_proj(Np,rlu,i+1);
    if nargout(disp_fun) == 1
        wdisp = disp_fun(hkl(1,:),hkl(2,:),hkl(3,:),par);
        if iscell(wdisp)
            hp{i} = wdisp{1};
        else
            hp{i} = reshape(wdisp(:,1), 1, []);
        end
    else
        [wdisp,idisp] = disp_fun(hkl(1,:),hkl(2,:),hkl(3,:),par);
        hp{i} = idisp{1} .*wdisp{1};
    end
    % en0 = wdisp{1};
    % en0sq =en0.^2;
    % g_sq = gamma*gamma;
    % sq = sqrt((en0sq-g_sq).*en0sq+g_sq*g_sq);
    % root_p = en0sq-2*g_sq+2*sq;
    % hp{i} = sqrt(3)*16*290.6*(4/pi)*abs(gamma.*en0).*idisp{1}.*...
    %     bose_times_eps(root_p/3,T)./(sqrt(root_p).*(en0sq+g_sq+sq).*(en0sq-g_sq+sq));
    %linD(i) = IX_dataset_1d(x,wdisp{1});
    %pl(linD(i));
    %keep_figure;
end

xxt=cat(2,xp{:});
hpt = cat(2,hp{:});
pl = plot(xxt,hpt);
end

function hkl = hkl_path_from_proj(Np,rlu,np)
%hkl_path_from_proj -- Generate hkl path along
%
%
u0 = rlu(:,np-1);
u1 = rlu(:,np);
vec = u1-u0;
vec = vec(:);
dVec = vec/(Np-1);
ii = 0:Np-1;
hkl = u0(:) + dVec*ii;
% hkl = zeros(3,Np);
% for i=1:Np
%     hkl(:,i) = u0+dVec*(i-1);
% end

end