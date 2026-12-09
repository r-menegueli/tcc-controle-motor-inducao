function [veh,estado_next] = bloco_dinamica_veicular(Te,inclinacao_rad,torque_extra,estado,P)
% Dinamica longitudinal com carga refletida ao eixo do motor.
v=estado(1); distancia=estado(2);
m = P.veiculo.massa_kg; g = P.veiculo.g_m_s2;
r = P.veiculo.raio_roda_m; G = P.transmissao.relacao;
eta = P.transmissao.rendimento;
omega_m = G*v/r;
Tef = Te-P.motor.atrito_Nms*omega_m;
if Tef >= 0
    Ftracao = Tef*G*eta/r;
else
    Ftracao = Tef*G/(eta*r);
end
Frol = m*g*P.veiculo.Crr*cos(inclinacao_rad)*tanh(v/0.10);
Faero = 0.5*P.veiculo.rho_ar_kg_m3*P.veiculo.Cd* ...
    P.veiculo.area_frontal_m2*v*abs(v);
Faclive = m*g*sin(inclinacao_rad);
Fextra = torque_extra*G*eta/r;
a = (Ftracao-Frol-Faero-Faclive-Fextra)/P.derivados.massa_equivalente_kg;
if v <= 0 && a < 0
    a = 0;
end
v = max(0,v+P.sim.Ts_s*a);
distancia = distancia+P.sim.Ts_s*v;
omega_m = G*v/r;
Finercia = P.derivados.massa_equivalente_kg*a;
Ftotal = Frol+Faero+Faclive+Fextra+Finercia;
if Ftotal >= 0
    Tload = Ftotal*r/(G*eta);
else
    Tload = Ftotal*eta*r/G;
end
Pmotor_eixo = Tef*omega_m;
Proda = Ftracao*v;
if Pmotor_eixo >= 0
    Ptrans = max(0,abs(Pmotor_eixo)-abs(Proda));
else
    Ptrans = max(0,abs(Proda)-abs(Pmotor_eixo));
end
Patrito_motor = P.motor.atrito_Nms*omega_m^2;
veh = zeros(14,1);
veh(1)=v; veh(2)=omega_m; veh(3)=a; veh(4)=distancia;
veh(5)=Tload; veh(6)=Frol; veh(7)=Faero; veh(8)=Faclive;
veh(9)=Finercia; veh(10)=Ftotal; veh(11)=Ftracao;
veh(12)=Ptrans; veh(13)=Fextra; veh(14)=Patrito_motor;
estado_next=[v;distancia];
end
