function vab = bloco_vf_gerador(Vpk,xvf)
% Vetor de tensao girante no plano alfa-beta.
theta = xvf(1);
vab = [Vpk*cos(theta);Vpk*sin(theta)];
end
