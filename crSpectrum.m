function crSpectrum(prefixEdit, omitStart, OmitEnd, boolAbsorbersExcel, boolSubtractBackground)
% Version 1.0
% CREATE FINAL SPECTRUM
% This function loads previously exported tables containing numbers of
% track on each image, loads absober data from excel "Absorber... .xlsx" or
% from the body of this code, calculates the final spectrum (and it's
% uncertainity) and exports it in a graph and excel file.

% Estimated error of track searching in function crFind
findTracksErr = 0.02;

if boolAbsorbersExcel == 0

% Absorbers - write bellow if excel file with absober data not provided

absMid = [0
    4.4856
    9.7315
   14.2171
   19.4630
   25.6759
   30.9218
   35.4074
   40.6533
   46.8663
   52.1121
   56.5977
   61.8436
   68.0566
   73.3025
   77.7881
   83.0340];

absErrRel = [0
    1.5841
    1.1816
    1.3086
    1.1816
    1.3363
    1.2517
    1.2938
    1.2349
    1.3126
    1.2648
    1.2901
    1.2517
    1.3037
    1.2703
    1.2884
    1.2599];
end

% Load absorber data from enclosed excel file
if boolAbsorbersExcel == 1

info1 = dir;
for i = 3:length(info1)
    if (~info1(i).isdir && (startsWith(info1(i).name, 'Absorber') || startsWith(info1(i).name, 'absorber')) && endsWith(info1(i).name,'.xlsx'))
        absMid = xlsread(info1(i).name, 'A:A');
        absErrRel = xlsread(info1(i).name, 'B:B');
    end
end
end

if (~(boolAbsorbersExcel == 0) && ~(boolAbsorbersExcel == 1))
    disp('Source of absorbers data unknown, stopping execution :( ');
    return
end

% Data from SRIM containing particle range in absorber material
eneProtSrim = [0
    0.0100
    0.0110
    0.0120
    0.0130
    0.0140
    0.0150
    0.0160
    0.0170
    0.0180
    0.0200
    0.0225
    0.0250
    0.0275
    0.0300
    0.0325
    0.0350
    0.0375
    0.0400
    0.0450
    0.0500
    0.0550
    0.0600
    0.0650
    0.0700
    0.0800
    0.0900
    0.1000
    0.1100
    0.1200
    0.1300
    0.1400
    0.1500
    0.1600
    0.1700
    0.1800
    0.2000
    0.2250
    0.2500
    0.2750
    0.3000
    0.3250
    0.3500
    0.3750
    0.4000
    0.4500
    0.5000
    0.5500
    0.6000
    0.6500
    0.7000
    0.8000
    0.9000
    1.0000
    1.1000
    1.2000
    1.3000
    1.4000
    1.5000
    1.6000
    1.7000
    1.8000
    2.0000
    2.2500
    2.5000
    2.7500
    3.0000
    3.2500
    3.5000
    3.7500
    4.0000
    4.5000
    5.0000
    5.5000
    6.0000
    6.5000
    7.0000
    8.0000
    9.0000
   10.0000];


absSrim = [0
    0.1277
    0.1382
    0.1483
    0.1583
    0.1680
    0.1775
    0.1869
    0.1961
    0.2051
    0.2228
    0.2443
    0.2652
    0.2857
    0.3058
    0.3256
    0.3452
    0.3646
    0.3838
    0.4219
    0.4598
    0.4976
    0.5353
    0.5732
    0.6112
    0.6879
    0.7659
    0.8452
    0.9261
    1.0100
    1.0900
    1.1800
    1.2700
    1.3600
    1.4500
    1.5400
    1.7300
    1.9800
    2.2400
    2.5100
    2.8000
    3.0900
    3.3900
    3.7100
    4.0300
    4.7000
    5.4200
    6.1700
    6.9500
    7.7700
    8.6200
   10.4200
   12.3400
   14.3900
   16.5500
   18.8400
   21.2700
   23.8200
   26.4900
   29.2900
   32.2000
   35.2400
   41.6500
   50.3100
   59.6700
   69.7200
   80.4300
   91.8100
  103.8400
  116.5000
  129.8000
  158.2300
  189.1100
  222.3700
  257.9800
  295.9000
  336.0900
  423.0800
  518.8400
  623.1600];

% find the processed folder and load the data from excel
dirProcessed = join(['Processed ' prefixEdit],'');
cd(dirProcessed);
sheetProcessed = join(['AAA Output ' prefixEdit '.xlsx'],'');
tracks = xlsread(sheetProcessed, 'B:B');

% calculate the absorber thickness and interpolate the corresponding proton
% energy
absErrAbs = absMid.*(absErrRel./100);
absLow = absMid - absErrAbs;
absHigh = absMid + absErrAbs;
eneProtMid = interp1(absSrim,eneProtSrim,absMid,'linear');
eneProtLow = interp1(absSrim,eneProtSrim,absLow,'linear');
eneProtHigh = interp1(absSrim,eneProtSrim,absHigh,'linear');
eneProtErr = (abs(eneProtMid - eneProtLow) + abs(eneProtMid - eneProtHigh))/2;

% subtract the background if requested (number of tracks on the last
% processed photo)
if boolSubtractBackground == 1
    tracks = tracks - tracks(end);
end

% make tracks counts non-negative (only important if
% boolSubtractBackground == 1)
for i = 1:length(tracks)
    if tracks(i) < 0
        tracks(i) = 0;
    end
end

% Create arrays for final spectrum
EBinMids = [];
EBinHalfs = [];
dNdEs = [];
dNdEErrs = [];

% Calculate the spectrum and statistical uncertainity
for i = 1 + omitStart:length(tracks) - OmitEnd - 1
    dN = tracks(i) - tracks(i+1);
    dNErrA2 = tracks(i) + tracks(i+1);
    dNErrB2 = (tracks(i) * findTracksErr).^2 + (tracks(i+1) * findTracksErr).^2;
    dNErr2 = dNErrA2 + dNErrB2;
    EBinMid = (eneProtMid(i) + eneProtMid(i+1))/2;
    EBinMids = [EBinMids EBinMid];
    EBinHalf = abs(EBinMid - eneProtMid(i));
    EBinHalfs = [EBinHalfs EBinHalf];
    dE = eneProtMid(i+1) - eneProtMid(i);
    dNdE = dN/dE;
    dNdEs = [dNdEs dNdE];
    dEErr2 = eneProtErr(i).^2 + eneProtErr(i+1).^2;
    dNdEErr2 = (dNErr2/(dE.^2)) + ((abs(dN).^2)*dEErr2)/(dE.^4);
    dNdEErr = dNdEErr2.^(1/2);
    dNdEErrs = [dNdEErrs dNdEErr];
end

% read the name of the current folder (name of this spectrum)
folder = pwd;
slash = strfind(folder,'\');
currentFolder = folder(slash(end-1) + 1:slash(end)-1);
spectrumName = currentFolder(1:length(currentFolder));

cd ..;
cd(join(['Processed ' prefixEdit],''));

% Plot the spectrum in the form of a histogram
for j = 1:length(EBinMids)
    xpos = EBinMids(j) - EBinHalfs(j);
    ypos = min([0 dNdEs(j)]);
    wid = 2*EBinHalfs(j);
    hei = abs(dNdEs(j));
    rectangle('Position',[xpos ypos wid hei],'FaceColor',[0.3010 0.7450 0.9330],'EdgeColor',[0 0.4470 0.7410],'LineWidth',2);
    hold on;
end

% Plot error of spectral data and make the graph pretty, export
errorbar(EBinMids,dNdEs,dNdEErrs,"+", LineWidth = 2);
fontsize(gcf,14,'points');
ylabel('$\frac{\textrm{d}N}{\textrm{d}E}$ [rel. jednotky]', 'Interpreter', 'latex', 'FontSize', 20);
xlabel('$E_p$ [MeV]','Interpreter','latex','FontSize', 20);
graphName = join(['Spectrum ' spectrumName],'');
title(graphName, 'FontSize', 25);
hold on;
xticks(-1:0.2:5);
grid;
set(gcf, 'Position', get(0, 'Screensize'));
GraphImageName = join([graphName '.png'],'');
exportgraphics(gcf, GraphImageName, "Resolution", 300);

% Create and export excel table containing spectral data
EBinMids = EBinMids';
dNdEs = dNdEs';
EBinHalfs = EBinHalfs';
dNdEErrs = dNdEErrs';
tabSpectrum = table(EBinMids, dNdEs, EBinHalfs, dNdEErrs);
tabName = join(['AAA Spectrum ' prefixEdit ' data.xlsx'],'');
writetable(tabSpectrum, tabName);

cd ..;
disp('Executed successfully! :) ')

end