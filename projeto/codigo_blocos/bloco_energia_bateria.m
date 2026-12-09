function [en,estado_next] = bloco_energia_bateria(Pbat,estado,P)
% Integracao de energia. O estado e realimentado por Unit Delay no modelo.
E=estado(1); Eregen=estado(2); Edesc=estado(3);
dE = Pbat*P.sim.Ts_s/3600;
E = E+dE;
if dE >= 0
    Edesc = Edesc+dE;
else
    Eregen = Eregen-dE;
end
SOC = P.bateria.SOC_inicial-E/P.derivados.capacidade_Wh;
en = zeros(4,1);
en(1)=E; en(2)=SOC; en(3)=Eregen; en(4)=Edesc;
estado_next = [E;Eregen;Edesc];
end
