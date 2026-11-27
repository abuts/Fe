function weight=exp_bg2D(~,en,p,par)
% Linear background function
%
%   >> y = exp_bg2D (x,y,p)
%
% Input:
% =======
%   x   Array of x-axis values at which to evaluate function
%
% Output:
% ========
%   y   Array of calculated y-axis values

% xp = en;
% z = p(1)*exp(-abs(p(2)).*xp);
%par = varargin{1};
x = par.x;
y = par.signal;
if numel(x) == numel(y)+1
    x  = 0.5*(x(1:end-1)+x(2:end));
end
weight =interp1(x,y,en,'linear','extrap');
