function pot = bloco_potencias(vab,mit,veh,P)
% Potencias eletrica, mecanica, bateria e perdas estimadas.
Pac = 1.5*(vab(1)*mit(9)+vab(2)*mit(10));
Pmec = mit(4)*veh(2);
Irms = sqrt((mit(1)^2+mit(2)^2+mit(3)^2)/3);
Ipico = max(abs(mit(1)),max(abs(mit(2)),abs(mit(3))));
ativo = double(abs(Pac)>1 || Irms>0.1);
Pinv = ativo*P.inversor.perda_fixa_W + ...
    P.inversor.fracao_perda_conducao*abs(Pac) + ...
    P.inversor.fracao_perda_chaveamento*abs(Pac);
Pcore = P.inversor.fracao_perda_nucleo_estimada*abs(Pac);
Paux = P.bateria.potencia_auxiliar_W;
Pbat = Pac+Pinv+Pcore+Paux;
Pdump = 0;
if ~P.bateria.regeneracao_habilitada && Pbat < 0
    Pdump = -Pbat;
    Pbat = 0;
elseif Pbat < -P.bateria.potencia_max_carga_W
    Pdump = -Pbat-P.bateria.potencia_max_carga_W;
    Pbat = -P.bateria.potencia_max_carga_W;
end
Ptotal = mit(5)+mit(6)+Pinv+Pcore+veh(12)+veh(14)+Paux+Pdump;
if Pbat > 1 && Pmec >= 0
    eff = min(1,max(0,Pmec/Pbat));
elseif Pbat < -1 && Pmec < 0
    eff = min(1,max(0,(-Pbat)/max(-Pmec,1)));
else
    eff = 0;
end
pot = zeros(13,1);
pot(1)=Pac; pot(2)=Pmec; pot(3)=Pbat; pot(4)=mit(5);
pot(5)=mit(6); pot(6)=Pinv; pot(7)=Pcore; pot(8)=veh(12);
pot(9)=Ptotal; pot(10)=eff; pot(11)=Irms; pot(12)=Ipico;
pot(13)=veh(14);
end
