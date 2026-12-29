function weight = mag_ff_estimate_iron (qh,qk,ql,ffpar)
% Spectral weight for domain averaged body centred cubic Heisenberg ferromagnet
%
%   >> weight = sqw_iron (qh,qk,ql,en,par,ion)
%


% magnetic form factor


ssqr = (((2*pi/2.845))^2/(16*pi^2))*(qh.^2 + qk.^2 + ql.^2);  % assumes iron lattice parameter = 2.845 Ang
%ffpar = [0.0706, 35.008, 0.3589, 15.358, 0.5819, 5.561, -0.0114, 0.1398];
weight = ffpar(8)*(ffpar(1)*exp(-abs(ffpar(2))*ssqr)+ffpar(3)*exp(-abs(ffpar(4))*ssqr)+ffpar(5)*exp(-abs(ffpar(6))*ssqr)+ffpar(7)).^2;


