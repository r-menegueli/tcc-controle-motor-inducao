function diag = bloco_vf_diagnostico(iabc,xvf,Vpk)
% Clarke/Park usados apenas para diagnostico do controle V/f.
ia = iabc(1); ib = iabc(2);
ialpha = ia;
ibeta = (ia+2*ib)/sqrt(3);
c = cos(xvf(1)); s = sin(xvf(1));
id = c*ialpha+s*ibeta;
iq = -s*ialpha+c*ibeta;
fluxo = Vpk/max(abs(xvf(2)),1);
diag = [xvf(3);xvf(1);id;iq;0;0;fluxo;xvf(4);0;0;Vpk;xvf(5)];
end
