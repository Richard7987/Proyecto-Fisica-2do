%% SIMULACION 3D — MICROFONO LASER (posiciones corregidas)
%  Autor: Alejandro B. E. — Fisica 2do Semestre

clear; close all; clc;

fprintf('╔══════════════════════════════════════════════════════╗\n');
fprintf('║   SIMULACION 3D — Microfono Laser                   ║\n');
fprintf('╚══════════════════════════════════════════════════════╝\n\n');
fprintf('  Presiona Q para detener la animacion.\n\n');

%% ═══════════════════════════════════════════════════════
%  SEÑAL SIMULADA
%% ═══════════════════════════════════════════════════════
f1=440; f2=880; f3=660;
fs=8000; duracion=3.0;
t=(0:1/fs:duracion-1/fs)';
N=length(t);

audio_original = 0.5*sin(2*pi*f1*t) + 0.3*sin(2*pi*f2*t) + 0.2*sin(2*pi*f3*t);
audio_original = audio_original / max(abs(audio_original));

R_bpw34=0.3; P_laser=1e-3; mod_depth=0.15; Rf_TIA=10e3; Av_MAX=1;
P_luz  = P_laser*(1+mod_depth*audio_original);
I_foto = R_bpw34*P_luz + 1e-8*randn(N,1);
V_tia  = I_foto*Rf_TIA; V_tia=V_tia-mean(V_tia);
V_max  = max(-1.65,min(1.65,Av_MAX*V_tia));

Y=fft(V_max); mag_Y=abs(Y);
mascara=mag_Y>max(mag_Y)*0.08; mascara=mascara|flipud(mascara);
V_rec=real(ifft(Y.*mascara));
factor=(audio_original'*V_rec)/(V_rec'*V_rec+1e-12);
V_rec_escalado=V_rec*factor;
cc=corrcoef(audio_original,V_rec_escalado); rho=cc(1,2);

fprintf('  Frecuencias: %.0f + %.0f + %.0f Hz\n',f1,f2,f3);
fprintf('  Correlacion: %.4f\n\n',rho);

%% ═══════════════════════════════════════════════════════
%  LAYOUT (vista superior):
%
%  Y
%  ^
%  |   [Protoboard+ESP32+LM358+MAX9814+Jack]   [BPW34]   [CAJA]      [Laptop]
%  |   X=0..22                              X=30..35  X=44..66   X=72..83
%  └──────────────────────────────────────────────────────────────────────> X
%
%  El laser (sobre soporte Neiko) apunta desde X~27 en angulo 30° al vidrio (X=44)
%  La reflexion va hacia el BPW34 (X~31)
%% ═══════════════════════════════════════════════════════

bg=[0.04 0.04 0.06];

fig=figure('Name','Simulacion 3D — Microfono Laser',...
    'NumberTitle','off','Position',[20 20 1600 950],...
    'Color',bg,...
    'KeyPressFcn',@(s,e) setappdata(s,'salir',strcmp(e.Key,'q')));
setappdata(fig,'salir',false);

ax3d=subplot('Position',[0.01 0.32 0.65 0.66]);
set(ax3d,'Color',bg,'XColor',[0.5 0.5 0.5],...
    'YColor',[0.5 0.5 0.5],'ZColor',[0.5 0.5 0.5],'GridAlpha',0.12);
hold(ax3d,'on'); grid(ax3d,'on');
view(ax3d,38,26);
xlabel(ax3d,'X (cm)','Color',[0.55 0.55 0.55],'FontSize',8);
ylabel(ax3d,'Y (cm)','Color',[0.55 0.55 0.55],'FontSize',8);
zlabel(ax3d,'Z (cm)','Color',[0.55 0.55 0.55],'FontSize',8);
title(ax3d,'Montaje experimental — Microfono Laser',...
    'Color',[1 0.75 0.15],'FontWeight','bold','FontSize',13);
ax3d.GridColor=[0.14 0.14 0.14];
xlim(ax3d,[-3 90]); ylim(ax3d,[-5 38]); zlim(ax3d,[-1 36]);
lighting(ax3d,'gouraud');
light(ax3d,'Position',[90 80 80],'Style','infinite','Color',[1 1 1]);
light(ax3d,'Position',[0  0  40],'Style','infinite','Color',[0.3 0.3 0.4]);

    function dibujar_caja(ax,x0,y0,z0,Lx,Ly,Lz,col,al,ec)
        if nargin<10, ec=[0.55 0.55 0.55]; end
        verts=[x0 y0 z0; x0+Lx y0 z0; x0+Lx y0+Ly z0; x0 y0+Ly z0;
               x0 y0 z0+Lz; x0+Lx y0 z0+Lz; x0+Lx y0+Ly z0+Lz; x0 y0+Ly z0+Lz];
        faces=[1 2 6 5;2 3 7 6;3 4 8 7;4 1 5 8;1 2 3 4;5 6 7 8];
        patch(ax,'Vertices',verts,'Faces',faces,'FaceColor',col,'FaceAlpha',al,...
              'EdgeColor',ec,'LineWidth',0.8);
    end

    function etiqueta(ax,x,y,z,txt,col,sz)
        if nargin<7, sz=8.5; end
        text(ax,x,y,z,txt,'Color',col,'FontSize',sz,'FontWeight','bold',...
             'HorizontalAlignment','center','FontName','Helvetica');
    end

%% ─────────────────────────────────────────────────────────
%  COORDENADAS CLAVE
%% ─────────────────────────────────────────────────────────
% Caja insonorizada (centro-derecha)
Lc=22; Cx=44; Cy=5; Cz=0;

% Protoboard (izquierda, bien separada de la caja)
Px=0; Py=12; Pz=0; Pw=22; Pd=11; Ph=0.6;

% Soporte Neiko (entre protoboard y caja)
Nx=27; Ny=3; Nz=0;

% Laser (sobre el soporte)
laser_pos=[30, 6, 11];

% Punto de impacto en el vidrio (cara izquierda de la caja, x=Cx)
P_imp=[Cx, Cy+11, Cz+11];

% Laptop (derecha de la caja, bien separada)
LPx=72; LPy=8; LPz=0;

%% ─────────────────────────────────────────────────────────
%  CAJA INSONORIZADA
%% ─────────────────────────────────────────────────────────
dibujar_caja(ax3d,Cx,Cy,Cz,Lc,Lc,Lc,[0.28 0.20 0.12],0.16,[0.55 0.42 0.28]);
% Aristas
for xi=[Cx Cx+Lc]
    for yi=[Cy Cy+Lc]
        plot3(ax3d,[xi xi],[yi yi],[Cz Cz+Lc],...
             'Color',[0.55 0.42 0.28],'LineWidth',1.2);
    end
end
etiqueta(ax3d,Cx+Lc/2,Cy+Lc/2,Cz+Lc+2,'CAJA INSONORIZADA',[0.88 0.68 0.3],9);

% Vidrio (cara izquierda x=Cx)
[yv,zv]=meshgrid(linspace(Cy+0.5,Cy+Lc-0.5,14),linspace(Cz+0.5,Cz+Lc-0.5,14));
xv0=Cx*ones(size(yv));
h_vidrio=surf(ax3d,xv0,yv,zv,...
    'FaceColor',[0.5 0.82 1.0],'FaceAlpha',0.22,...
    'EdgeColor',[0.4 0.7 0.95],'EdgeAlpha',0.18);
etiqueta(ax3d,Cx-0.8,Cy+Lc/2,Cz+Lc+1,'Vidrio ~2mm',[0.5 0.9 1.0],8);

% Audifono (dentro de la caja)
th=linspace(0,2*pi,40);
for lado=[-1 1]
    yc=Cy+Lc/2+lado*5.5;
    fill3(ax3d,Cx+Lc/2-0.2+zeros(1,40),yc+3.5*cos(th),Cz+Lc/2+3.5*sin(th),...
          [0.18 0.18 0.18],'FaceAlpha',0.88,'EdgeColor',[0.45 0.45 0.45]);
    fill3(ax3d,Cx+Lc/2-0.1+zeros(1,40),yc+2*cos(th),Cz+Lc/2+2*sin(th),...
          [0.07 0.07 0.07],'FaceAlpha',0.95,'EdgeColor','none');
end
etiqueta(ax3d,Cx+Lc/2+4,Cy+Lc/2,Cz+Lc/2+8.5,'Audifono',[0.62 0.62 0.62],7.5);

%% ─────────────────────────────────────────────────────────
%  SOPORTE NEIKO
%% ─────────────────────────────────────────────────────────
% Base
dibujar_caja(ax3d,Nx-3,Ny-2,Nz,6,5,0.8,[0.22 0.22 0.22],0.95,[0.38 0.38 0.38]);
% Columna
[xc2,yc2,zc2]=cylinder(0.5,16);
surf(ax3d,xc2+Nx,yc2+Ny+0.5,zc2*10+Nz+0.8,...
     'FaceColor',[0.36 0.36 0.39],'EdgeColor','none','FaceAlpha',0.95);
% Brazo + articulacion
plot3(ax3d,[Nx Nx+3],[Ny+0.5 Ny+0.5],[Nz+10 Nz+10],...
     'Color',[0.42 0.42 0.44],'LineWidth',4);
[xs,ys,zs]=sphere(10);
surf(ax3d,xs*0.65+Nx+3,ys*0.65+Ny+0.5,zs*0.65+Nz+10,...
     'FaceColor',[0.5 0.5 0.52],'EdgeColor','none','FaceAlpha',0.9);
plot3(ax3d,[Nx+3 laser_pos(1)],[Ny+0.5 laser_pos(2)],[Nz+10 laser_pos(3)],...
     'Color',[0.42 0.42 0.44],'LineWidth',3);
etiqueta(ax3d,Nx,Ny-3.5,Nz+0.5,'Soporte Neiko',[0.58 0.58 0.58],7.5);

%% ─────────────────────────────────────────────────────────
%  LASER INDUSTRIAL D18x65mm
%% ─────────────────────────────────────────────────────────
[xl,yl,zl]=cylinder([0.95 0.9],24);
surf(ax3d,xl+laser_pos(1),yl+laser_pos(2),zl*7+laser_pos(3)-3.5,...
     'FaceColor',[0.72 0.72 0.76],'EdgeColor',[0.5 0.5 0.52],...
     'FaceAlpha',0.97,'EdgeAlpha',0.18);
% Anillo de enfoque
[xr,yr,zr]=cylinder([1.05 0.95],24);
surf(ax3d,xr+laser_pos(1),yr+laser_pos(2),zr*1.2+laser_pos(3)+3.2,...
     'FaceColor',[0.14 0.14 0.14],'EdgeColor','none','FaceAlpha',0.97);
% Lente roja + brillo
th_l=linspace(0,2*pi,30);
fill3(ax3d,0.65*cos(th_l)+laser_pos(1),0.65*sin(th_l)+laser_pos(2),...
      zeros(1,30)+laser_pos(3)+4.3,...
      [0.85 0.08 0.08],'FaceAlpha',0.9,'EdgeColor',[1 0.3 0.3],'LineWidth',0.8);
fill3(ax3d,0.18*cos(th_l)+laser_pos(1)-0.18,0.18*sin(th_l)+laser_pos(2)-0.18,...
      zeros(1,30)+laser_pos(3)+4.35,...
      [1 0.7 0.7],'FaceAlpha',0.55,'EdgeColor','none');

etiqueta(ax3d,laser_pos(1),laser_pos(2)-2.5,laser_pos(3)-4.5,...
    'Laser 650nm 5mW',[0.28 1.0 0.28],8.5);
etiqueta(ax3d,laser_pos(1),laser_pos(2)-2.5,laser_pos(3)-5.8,...
    'D18x65mm enfocable',[0.22 0.75 0.22],7);

% Cable laser → protoboard (dupont)
plot3(ax3d,[laser_pos(1) Px+Pw-2],...
          [laser_pos(2) Py+5],...
          [laser_pos(3)-3.5 Pz+Ph],...
     'Color',[1 0.5 0.1],'LineWidth',1.2,'LineStyle',':');

%% ─────────────────────────────────────────────────────────
%  HAZ LASER + GLOW + REFLEXION
%% ─────────────────────────────────────────────────────────
% Glow ancho
h_glow=plot3(ax3d,...
    [laser_pos(1) P_imp(1)],...
    [laser_pos(2) P_imp(2)],...
    [laser_pos(3) P_imp(3)],...
    '-','Color',[1 0.12 0.12],'LineWidth',9);
h_glow.Color(4)=0.07;

% Haz principal
h_haz_ida=plot3(ax3d,...
    [laser_pos(1) P_imp(1)],...
    [laser_pos(2) P_imp(2)],...
    [laser_pos(3) P_imp(3)],...
    'r-','LineWidth',2);

% Reflexion especular
v_inc=(P_imp-laser_pos)/norm(P_imp-laser_pos);
n_vid=[-1 0 0];
v_ref=v_inc-2*dot(v_inc,n_vid)*n_vid;
bpw34_pos=P_imp+13*v_ref;
% Forzar BPW34 fuera de la caja (x < Cx)
if bpw34_pos(1) >= Cx, bpw34_pos(1)=Cx-5; end

h_glow_ref=plot3(ax3d,...
    [P_imp(1) bpw34_pos(1)],...
    [P_imp(2) bpw34_pos(2)],...
    [P_imp(3) bpw34_pos(3)],...
    '-','Color',[1 0.3 0.3],'LineWidth',5);
h_glow_ref.Color(4)=0.09;

h_haz_ref=plot3(ax3d,...
    [P_imp(1) bpw34_pos(1)],...
    [P_imp(2) bpw34_pos(2)],...
    [P_imp(3) bpw34_pos(3)],...
    'r--','LineWidth',1.8);

% Punto de impacto
plot3(ax3d,P_imp(1),P_imp(2),P_imp(3),'o',...
    'MarkerSize',18,'MarkerFaceColor',[1 0.9 0.15],...
    'MarkerEdgeColor',[1 1 0.5],'LineWidth',1);
plot3(ax3d,P_imp(1),P_imp(2),P_imp(3),'*',...
    'MarkerSize',10,'Color',[1 1 0.25],'LineWidth',1.5);

%% ─────────────────────────────────────────────────────────
%  BPW34 + TUBO NEGRO  (claramente fuera de la caja)
%% ─────────────────────────────────────────────────────────
% Verificar que bpw34_pos este fuera de la caja
fprintf('  BPW34 pos: [%.1f, %.1f, %.1f] — caja inicia en X=%.0f\n',...
    bpw34_pos(1),bpw34_pos(2),bpw34_pos(3),Cx);

dibujar_caja(ax3d,bpw34_pos(1)-1.4,bpw34_pos(2)-1.4,bpw34_pos(3)-1.4,...
             2.8,2.8,2.8,[0.06 0.06 0.06],0.95,[0.28 0.28 0.28]);
% Ventana azul (cara apuntando al laser)
fill3(ax3d,...
    [bpw34_pos(1)+1.4 bpw34_pos(1)+1.4 bpw34_pos(1)+1.4 bpw34_pos(1)+1.4],...
    [bpw34_pos(2)-1.2 bpw34_pos(2)+1.2 bpw34_pos(2)+1.2 bpw34_pos(2)-1.2],...
    [bpw34_pos(3)-1.2 bpw34_pos(3)-1.2 bpw34_pos(3)+1.2 bpw34_pos(3)+1.2],...
    [0.18 0.55 1.0],'FaceAlpha',0.75,'EdgeColor',[0.3 0.65 1.0],'LineWidth',1);
% Tubo negro
[xt,yt,zt]=cylinder(1.6,20);
surf(ax3d,xt+bpw34_pos(1),yt+bpw34_pos(2),zt*5.5+bpw34_pos(3)-2.8,...
     'FaceColor',[0.06 0.06 0.06],'EdgeColor','none','FaceAlpha',0.58);

etiqueta(ax3d,bpw34_pos(1),bpw34_pos(2),bpw34_pos(3)+4.8,...
    'BPW34',[1.0 0.85 0.1],10.5);
etiqueta(ax3d,bpw34_pos(1),bpw34_pos(2),bpw34_pos(3)+3.4,...
    'Fotodiodo PIN',[0.78 0.65 0.08],7.5);

% Cable BPW34 → protoboard
plot3(ax3d,[bpw34_pos(1) Px+Pw-1],...
          [bpw34_pos(2) Py+7],...
          [bpw34_pos(3) Pz+Ph],...
     'Color',[1 0.62 0.1],'LineWidth',1.5,'LineStyle',':');

%% ─────────────────────────────────────────────────────────
%  PROTOBOARD 830 PUNTOS
%% ─────────────────────────────────────────────────────────
dibujar_caja(ax3d,Px,Py,Pz,Pw,Pd,Ph,[0.10 0.52 0.10],0.92,[0.08 0.42 0.08]);
% Puntos de la protoboard
for xi2=linspace(Px+1.5,Px+Pw-1.5,9)
    for yi2=linspace(Py+1.5,Py+Pd-1.5,5)
        plot3(ax3d,xi2,yi2,Pz+Ph+0.05,'.',...
             'Color',[0.07 0.33 0.07],'MarkerSize',3.5);
    end
end
% Railes
plot3(ax3d,[Px Px+Pw],[Py+0.7 Py+0.7],[Pz+Ph+0.1 Pz+Ph+0.1],...
     'Color',[0.95 0.22 0.22],'LineWidth',3.5);
plot3(ax3d,[Px Px+Pw],[Py+Pd-0.7 Py+Pd-0.7],[Pz+Ph+0.1 Pz+Ph+0.1],...
     'Color',[0.32 0.32 0.95],'LineWidth',3.5);
text(ax3d,Px-0.8,Py+0.7,Pz+Ph+0.6,'+5V',...
     'Color',[0.95 0.28 0.28],'FontSize',7.5,'FontWeight','bold');
text(ax3d,Px-0.8,Py+Pd-0.7,Pz+Ph+0.6,'GND',...
     'Color',[0.38 0.38 0.95],'FontSize',7.5,'FontWeight','bold');
etiqueta(ax3d,Px+Pw/2,Py-2.8,Pz+0.5,'Protoboard 830 pts',[0.32 0.82 0.32],8.5);

%% ─────────────────────────────────────────────────────────
%  ESP32 (fuente 5V)
%% ─────────────────────────────────────────────────────────
Ex=Px+1; Ey=Py+1.5; Ez=Pz+Ph;
dibujar_caja(ax3d,Ex,Ey,Ez,5.5,2.2,0.9,[0.08 0.28 0.52],0.95,[0.12 0.42 0.72]);
dibujar_caja(ax3d,Ex+1.5,Ey+0.4,Ez+0.9,2.2,1.3,0.5,[0.10 0.10 0.10],0.95,[0.28 0.28 0.28]);
dibujar_caja(ax3d,Ex-0.35,Ey+0.55,Ez+0.25,0.6,1.1,0.45,[0.28 0.28 0.28],0.9,[0.4 0.4 0.4]);
etiqueta(ax3d,Ex+2.75,Ey+1.1,Ez+1.9,'ESP32',[0.28 0.72 1.0],8.5);
etiqueta(ax3d,Ex+2.75,Ey+1.1,Ez+2.9,'Fuente 5V',[0.2 0.55 0.82],7);
% Cables a railes
plot3(ax3d,[Ex+1 Px+2],[Ey Py+0.7],[Ez Pz+Ph+0.15],...
     'Color',[0.95 0.22 0.22],'LineWidth',2);
plot3(ax3d,[Ex+4 Px+4],[Ey Py+Pd-0.7],[Ez Pz+Ph+0.15],...
     'Color',[0.32 0.32 0.95],'LineWidth',2);
% USB saliendo
plot3(ax3d,[Ex-0.35 Ex-4],[Ey+0.6 Ey+0.6],[Ez+0.45 Ez+0.45],...
     'Color',[0.52 0.52 0.52],'LineWidth',2.5);
text(ax3d,Ex-5,Ey+0.6,Ez+1,'USB','Color',[0.5 0.5 0.5],'FontSize',7,...
     'HorizontalAlignment','center');

%% ─────────────────────────────────────────────────────────
%  LM358 TIA
%% ─────────────────────────────────────────────────────────
Lx=Px+8; Ly=Py+1.8; Lz=Pz+Ph;
dibujar_caja(ax3d,Lx,Ly,Lz,2.8,3.4,1.2,[0.08 0.08 0.12],0.95,[0.22 0.22 0.32]);
for pi_i=1:4
    plot3(ax3d,[Lx-0.2 Lx],[Ly+0.4+pi_i*0.55 Ly+0.4+pi_i*0.55],[Lz+0.3 Lz+0.3],...
         'Color',[0.72 0.72 0.72],'LineWidth',0.9);
    plot3(ax3d,[Lx+2.8 Lx+3.0],[Ly+0.4+pi_i*0.55 Ly+0.4+pi_i*0.55],[Lz+0.3 Lz+0.3],...
         'Color',[0.72 0.72 0.72],'LineWidth',0.9);
end
etiqueta(ax3d,Lx+1.4,Ly+1.7,Lz+2.1,'LM358',[0.38 1.0 0.38],8.5);
etiqueta(ax3d,Lx+1.4,Ly+1.7,Lz+3.1,'TIA',[0.28 0.82 0.28],7.5);
plot3(ax3d,[Lx+1.4 Lx+1.4],[Ly Py+0.7],[Lz Pz+Ph+0.15],...
     'Color',[0.95 0.22 0.22],'LineWidth',1,'LineStyle',':');
plot3(ax3d,[Lx+1.4 Lx+1.4],[Ly+3.4 Py+Pd-0.7],[Lz Pz+Ph+0.15],...
     'Color',[0.32 0.32 0.95],'LineWidth',1,'LineStyle',':');

%% ─────────────────────────────────────────────────────────
%  MAX9814
%% ─────────────────────────────────────────────────────────
Mx=Px+13; My=Py+1.8; Mz=Pz+Ph;
dibujar_caja(ax3d,Mx,My,Mz,4.5,3.5,1.5,[0.40 0.08 0.52],0.92,[0.65 0.15 0.82]);
etiqueta(ax3d,Mx+2.25,My+1.75,Mz+2.3,'MAX9814',[0.9 0.5 1.0],8.5);
etiqueta(ax3d,Mx+2.25,My+1.75,Mz+3.3,'AGC 40dB',[0.72 0.35 0.88],7.5);
% Cable LM358 → MAX9814
plot3(ax3d,[Lx+2.8 Mx],[Ly+1.7 My+1.75],[Lz+0.6 Mz+0.6],...
     'Color',[1 0.62 0.1],'LineWidth',2,'LineStyle',':');

%% ─────────────────────────────────────────────────────────
%  MODULO JACK 3.5mm ShillehTek
%% ─────────────────────────────────────────────────────────
Jx=Px+Pw-3.8; Jy=Py+2.2; Jz=Pz+Ph;
dibujar_caja(ax3d,Jx,Jy,Jz,3.2,2.8,1.0,[0.08 0.38 0.12],0.95,[0.15 0.62 0.22]);
[xj2,yj2,zj2]=cylinder(0.68,16);
surf(ax3d,xj2*0.68+Jx+1.6,yj2*0.68+Jy-0.68,zj2*1.2+Jz+0.4,...
     'FaceColor',[0.28 0.28 0.28],'EdgeColor','none','FaceAlpha',0.9);
etiqueta(ax3d,Jx+1.6,Jy+1.4,Jz+2.2,'Jack 3.5mm',[0.32 0.88 0.45],8);
etiqueta(ax3d,Jx+1.6,Jy+1.4,Jz+3.2,'ShillehTek',[0.22 0.65 0.32],7);
% Cable MAX9814 → Jack
plot3(ax3d,[Mx+4.5 Jx],[My+1.75 Jy+1.4],[Mz+0.75 Jz+0.5],...
     'Color',[0.78 0.78 0.78],'LineWidth',1.8,'LineStyle',':');

%% ─────────────────────────────────────────────────────────
%  LAPTOP (derecha de la caja, bien separada)
%% ─────────────────────────────────────────────────────────
fill3(ax3d,[LPx LPx+11 LPx+11 LPx],...
          [LPy LPy LPy LPy],...
          [LPz LPz LPz+9 LPz+9],...
     [0.08 0.08 0.14],'EdgeColor',[0.45 0.45 0.5],'FaceAlpha',0.95,'LineWidth',1.2);
fill3(ax3d,[LPx+0.5 LPx+10.5 LPx+10.5 LPx+0.5],...
          [LPy-0.1 LPy-0.1 LPy-0.1 LPy-0.1],...
          [LPz+0.5 LPz+0.5 LPz+8.5 LPz+8.5],...
     [0.05 0.28 0.42],'EdgeColor','none','FaceAlpha',0.9);
text(ax3d,LPx+5.5,LPy-0.2,LPz+6.2,'>> MATLAB',...
     'Color',[0.28 0.92 0.48],'FontSize',7,'HorizontalAlignment','center',...
     'FontName','Courier New');
text(ax3d,LPx+5.5,LPy-0.2,LPz+5.0,'FFT / IFFT',...
     'Color',[0.22 0.72 0.38],'FontSize',6.5,'HorizontalAlignment','center',...
     'FontName','Courier New');
fill3(ax3d,[LPx LPx+11 LPx+11 LPx],...
          [LPy LPy LPy+5 LPy+5],...
          [LPz LPz LPz LPz],...
     [0.18 0.18 0.2],'EdgeColor',[0.45 0.45 0.5],'FaceAlpha',0.95,'LineWidth',1.2);
etiqueta(ax3d,LPx+5.5,LPy-3.5,LPz+4.5,'PC + MATLAB',[0.28 0.85 1.0],10);

% Cable jack → PC
plot3(ax3d,[Jx+1.6 LPx],...
          [Jy+1.4  LPy+2.5],...
          [Jz+0.5  LPz+0.5],...
     'Color',[0.12 0.12 0.12],'LineWidth',3.5);
plot3(ax3d,[Jx+1.6 LPx],...
          [Jy+1.4  LPy+2.5],...
          [Jz+0.5  LPz+0.5],...
     'Color',[0.38 0.38 0.38],'LineWidth',1.5);
text(ax3d,(Jx+1.6+LPx)/2,(Jy+1.4+LPy+2.5)/2-2.5,LPz+0.8,...
     'Cable 3.5mm UGREEN','Color',[0.42 0.42 0.42],...
     'FontSize',7,'HorizontalAlignment','center');

%% ─── LEYENDA ─────────────────────────────────────────────
legend(ax3d,[h_haz_ida,h_haz_ref],...
    {'Haz laser 650nm 5mW','Reflexion → BPW34'},...
    'Location','northeast','TextColor','w',...
    'Color',[0.08 0.08 0.10],'EdgeColor',[0.3 0.3 0.3],'FontSize',8.5);

%% ═══════════════════════════════════════════════════════
%  SUBPLOTS INFERIORES
%% ═══════════════════════════════════════════════════════
c_audio=[1.0 0.72 0.08]; c_foto=[1.0 0.38 0.28];
c_tia=[0.25 0.78 1.0];   c_rec=[0.35 1.0 0.35];

ax_audio=subplot('Position',[0.01  0.02 0.22 0.27]);
ax_ifoto=subplot('Position',[0.25  0.02 0.22 0.27]);
ax_tia  =subplot('Position',[0.49  0.02 0.22 0.27]);
ax_fft  =subplot('Position',[0.73  0.02 0.26 0.27]);

    function setup_ax2(ax,ttl,col,ylbl,bg)
        set(ax,'Color',bg,'XColor',[0.55 0.55 0.55],'YColor',[0.55 0.55 0.55],...
               'GridColor',[0.12 0.12 0.12],'FontSize',8,'LineWidth',0.8);
        grid(ax,'on'); box(ax,'off');
        title(ax,ttl,'Color',col,'FontWeight','bold','FontSize',9);
        xlabel(ax,'Tiempo (s)','Color',[0.5 0.5 0.5],'FontSize',8);
        ylabel(ax,ylbl,'Color',[0.5 0.5 0.5],'FontSize',8);
    end

setup_ax2(ax_audio,'① Audio en la caja',     c_audio,'Amplitud', bg);
setup_ax2(ax_ifoto,'② BPW34  I_{foto} (µA)', c_foto, 'µA',       bg);
setup_ax2(ax_tia,  '③ TIA → MAX9814 (mV)',   c_tia,  'mV',       bg);
setup_ax2(ax_fft,  '④ FFT — Espectro',        c_rec,  '|Y(f)|',   bg);

n_win=round(fs*0.012); t_win=t(1:n_win);
h_l_audio=plot(ax_audio,t_win,audio_original(1:n_win),'Color',c_audio,'LineWidth',1.4);
h_l_ifoto=plot(ax_ifoto,t_win,I_foto(1:n_win)*1e6,    'Color',c_foto, 'LineWidth',1.4);
h_l_tia  =plot(ax_tia,  t_win,V_tia(1:n_win)*1e3,     'Color',c_tia,  'LineWidth',1.4);

ylim(ax_audio,[-1.35 1.35]);
ylim(ax_ifoto,[min(I_foto)*1e6*1.05 max(I_foto)*1e6*1.05]);
ylim(ax_tia,  [min(V_tia)*1e3*1.1  max(V_tia)*1e3*1.1]);

f_vec=(0:floor(N/2))*fs/N;
mag=abs(Y(1:floor(N/2)+1))/N; mag(2:end-1)=2*mag(2:end-1);
area(ax_fft,f_vec,mag,'FaceColor',c_rec,'FaceAlpha',0.15,...
     'EdgeColor',c_rec,'LineWidth',1);
xlim(ax_fft,[0 1800]);
set(ax_fft,'Color',bg,'XColor',[0.55 0.55 0.55],'YColor',[0.55 0.55 0.55],...
    'GridColor',[0.12 0.12 0.12]);
grid(ax_fft,'on'); box(ax_fft,'off');
title(ax_fft,'④ FFT — Espectro','Color',c_rec,'FontWeight','bold','FontSize',9);
xlabel(ax_fft,'Frecuencia (Hz)','Color',[0.5 0.5 0.5],'FontSize',8);
hold(ax_fft,'on');
for fi=[f1 f2 f3]
    [~,idx_fi]=min(abs(f_vec-fi));
    stem(ax_fft,fi,mag(idx_fi),'Color',[1 1 1],'LineWidth',2,...
         'Marker','^','MarkerFaceColor','w','MarkerSize',7);
    text(ax_fft,fi,mag(idx_fi)*1.16,sprintf('%.0fHz',fi),...
         'Color','w','FontSize',7.5,'HorizontalAlignment','center',...
         'FontWeight','bold');
end

%% ═══════════════════════════════════════════════════════
%  ANIMACION
%% ═══════════════════════════════════════════════════════
fprintf('  Animacion iniciada — presiona Q para salir...\n\n');

paso=round(fs/30); n_frm=floor(N/paso); amp_v=0.22;

for k=1:n_frm
    if ~ishandle(fig)||getappdata(fig,'salir'), break; end
    i0=(k-1)*paso+1; idx=i0:min(i0+n_win-1,N);
    if length(idx)<n_win, break; end

    desp=amp_v*audio_original(i0);
    set(h_vidrio,'XData',(Cx+desp)*ones(size(yv)));

    P_imp_k=[Cx+desp, P_imp(2), P_imp(3)];
    set(h_haz_ida, 'XData',[laser_pos(1) P_imp_k(1)],...
                   'YData',[laser_pos(2) P_imp_k(2)],...
                   'ZData',[laser_pos(3) P_imp_k(3)]);
    set(h_glow,    'XData',[laser_pos(1) P_imp_k(1)],...
                   'YData',[laser_pos(2) P_imp_k(2)],...
                   'ZData',[laser_pos(3) P_imp_k(3)]);
    set(h_haz_ref, 'XData',[P_imp_k(1) bpw34_pos(1)],...
                   'YData',[P_imp_k(2) bpw34_pos(2)],...
                   'ZData',[P_imp_k(3) bpw34_pos(3)]);
    set(h_glow_ref,'XData',[P_imp_k(1) bpw34_pos(1)],...
                   'YData',[P_imp_k(2) bpw34_pos(2)],...
                   'ZData',[P_imp_k(3) bpw34_pos(3)]);

    tw=t(idx);
    set(h_l_audio,'XData',tw,'YData',audio_original(idx));
    set(h_l_ifoto,'XData',tw,'YData',I_foto(idx)*1e6);
    set(h_l_tia,  'XData',tw,'YData',V_tia(idx)*1e3);
    xlim(ax_audio,[tw(1) tw(end)]);
    xlim(ax_ifoto,[tw(1) tw(end)]);
    xlim(ax_tia,  [tw(1) tw(end)]);

    title(ax3d,sprintf('Montaje 3D  —  t = %.3f s  |  P_{laser} = %.5f W',...
          t(i0),P_luz(i0)),...
          'Color',[1 0.75 0.15],'FontWeight','bold','FontSize',12);
    drawnow limitrate;
end

%% ═══════════════════════════════════════════════════════
%  FIGURA FINAL
%% ═══════════════════════════════════════════════════════
fprintf('  Animacion terminada.\n\n');

figure('Name','Reconstruccion FFT','NumberTitle','off',...
       'Position',[60 60 1300 750],'Color',bg);

datos   ={audio_original, V_max, V_rec_escalado};
titulos ={'① Audio original dentro de la caja',...
          '② Senal capturada  (Jack 3.5mm → PC)',...
          sprintf('③ Senal reconstruida (IFFT)  —  correlacion: %.4f',rho)};
colores ={c_audio, c_tia, c_rec};
ylabels ={'Amplitud','V (V)','Amplitud'};

for si=1:3
    subplot(3,1,si);
    plot(t,datos{si},'Color',colores{si},'LineWidth',0.9);
    set(gca,'Color',bg,'XColor',[0.55 0.55 0.55],'YColor',[0.55 0.55 0.55],...
            'GridColor',[0.12 0.12 0.12]);
    grid on; box off;
    title(titulos{si},'Color',colores{si},'FontWeight','bold','FontSize',11);
    xlabel('Tiempo (s)','Color',[0.5 0.5 0.5]);
    ylabel(ylabels{si},'Color',[0.5 0.5 0.5]);
    xlim([0 duracion]);
end

V_play=V_rec_escalado/max(abs(V_rec_escalado)+1e-10);
fprintf('  Reproduciendo senal reconstruida...\n');
sound(V_play,fs);

fprintf('\n╔══════════════════════════════════════════════════════╗\n');
fprintf('║  Correlacion original / reconstruido: %.4f         ║\n',rho);
fprintf('╚══════════════════════════════════════════════════════╝\n');