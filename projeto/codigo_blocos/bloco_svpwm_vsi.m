function [vab,vabc,duty,mi] = bloco_svpwm_vsi(vab_ref,P)
% SVPWM medio por injecao de sequencia zero (sem pulsos de chaveamento).
va = vab_ref(1);
vb = -0.5*vab_ref(1)+sqrt(3)*0.5*vab_ref(2);
vc = -0.5*vab_ref(1)-sqrt(3)*0.5*vab_ref(2);
mx = max(va,max(vb,vc)); mn = min(va,min(vb,vc));
span = mx-mn;
lim_span = P.inversor.indice_modulacao_max*P.inversor.Vdc_V;
escala = min(1,lim_span/max(span,1e-12));
va = va*escala; vb = vb*escala; vc = vc*escala;
v0 = -0.5*(max(va,max(vb,vc))+min(va,min(vb,vc)));
vla = va+v0; vlb = vb+v0; vlc = vc+v0;
duty = [0.5+vla/P.inversor.Vdc_V;0.5+vlb/P.inversor.Vdc_V; ...
    0.5+vlc/P.inversor.Vdc_V];
duty = min(max(duty,0),1);
vla = (duty(1)-0.5)*P.inversor.Vdc_V;
vlb = (duty(2)-0.5)*P.inversor.Vdc_V;
vlc = (duty(3)-0.5)*P.inversor.Vdc_V;
vn = (vla+vlb+vlc)/3;
vabc = [vla-vn;vlb-vn;vlc-vn];
vab = [vabc(1);(vabc(1)+2*vabc(2))/sqrt(3)];
mi = sqrt(3)*hypot(vab(1),vab(2))/P.inversor.Vdc_V;
end
