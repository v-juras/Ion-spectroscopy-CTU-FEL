function crGive(prefixOrig, prefixEdit, format, lineWidth, boolDeleteProcessedImages, boolDeleteChosen)
% Version 1.0
% FINAL IMAGE PROCESSING
% PrefixOrig is the prefix of the original images from the microscope,
% PrefixEdit is the prefix of the current edited set of images (same as in
% previous functions), Format is the format of the images (usually '.tif'),
% linewidth is the linewidth of circles drawn on the processed images
% (usually 0.2, can be different for lucidity) 
% This function searches for the chosen edited image (located in the
% subfolder 'Chosen' inside the 'Edit XXX' folder, loads the parameters for
% the imfindcircles function, processes the image again, calculates the
% number of tracks, their radii and locations on the image (in pixels and microns), then exports
% those data in excel files and in histogram (of the track radii), does
% this for all images in the set and then exports the number of tracks in
% each image of the set in one excel file. Also exports chosen detection
% parameters in separate excel file. All of this is exported into created
% folder "Processed XXX".


% Find the original images
info1 = dir;
fileNumbers = 3:length(info1);
imagesOrig = [];
for i = fileNumbers
    if (endsWith(info1(i).name, format)) && (startsWith(info1(i).name, prefixOrig)) && (~info1(i).isdir)
        imagesOrig = [imagesOrig convertCharsToStrings(info1(i).name)];
    end
end

% Variables of all processed images, for final tables
imageNames = [];
Tracks = [];
TrackDensity_cm2 = [];
RangeLow = [];
RangeHigh = [];
Sensitivity = [];

% Output directory
directory = join(['Processed ' prefixEdit],'');
mkdir(directory);

for i = imagesOrig
    
    % Load original image nad read parameters from metadata
    imgOrig = imread(i);
    infoImage = imfinfo(i);

    % Create additional arrays
    noStart = eraseBetween(i, 1, strlength(prefixOrig));
    noStartNoFormat = eraseBetween(noStart, strlength(noStart) - strlength(format) + 1, strlength(noStart));
    edit = join([prefixEdit, noStart],'');
    editNoFormat = eraseBetween(edit, strlength(edit) - strlength(format) + 1, strlength(edit));
    imageNames = [imageNames; noStartNoFormat];

    % Move to the folder with edited and processed images
    cd(join(['Edit ', prefixEdit], ''));
    
    % Search the files there
    info2 = dir;
    fileNumbers2 = 3:length(info2);
    
    % Find the folder with the processed images, load the corresponding
    % edited image and go to the folder with the Chosen processed image
    for j = fileNumbers2
        if (info2(j).isdir) && (startsWith(info2(j).name, editNoFormat))
            folderName = info2(j).name;
        end
    end
    imgEdit = imread(edit);
    folderName = join([folderName, '/', 'Chosen'],'');
    cd(folderName);

    % Load the name of the Chosen processed image
    info3 = dir;
    fileNumbers3 = 3:length(info3);
    for j = fileNumbers3
        if (~info3(j).isdir && startsWith(info3(j).name, editNoFormat))
            nameChosen = info3(j).name;
        end    
    end

    % read the processing parameters of the Chosen image and go back to
    % root folder
    index1 = strfind(nameChosen, '[');
    index2 = strfind(nameChosen, ';');
    index3 = strfind(nameChosen, ']');
    L = str2num(nameChosen(index1 + 1 : index2(1) - 1));
    H = str2num(nameChosen(index2(1) + 2 : index2(2) - 1));
    S = str2num(nameChosen(index2(2) + 2 : index3 - 1));
    RangeLow = [RangeLow; L];
    RangeHigh = [RangeHigh; H];
    Sensitivity = [Sensitivity; S];
    cd ..;

    % Delete all processed images but the chosen one in the folder
    if boolDeleteProcessedImages == 1
        info4 = dir;
        for l = 3:length(info4)
            if ~info4(l).isdir
                delete(info4(l).name);
            end
        end
    end
    cd ..;

    % Run imfindcircles with Chosen parameters, load the true size from
    % image metadata
    [centers_px,radius_px] = imfindcircles(imgEdit, [L H], Sensitivity = S);
    if (convertCharsToStrings(infoImage.ResolutionUnit) == "Centimeter")
        width_cm = infoImage.Width/infoImage.XResolution;
        height_cm = infoImage.Height/infoImage.YResolution;
        radius_um = (radius_px/infoImage.XResolution) * 10000;
        centers_um = (centers_px/infoImage.XResolution) * 10000;
    elseif (convertCharsToStrings(infoImage.ResolutionUnit) == "Inch")
        width_cm = (infoImage.Width/infoImage.XResolution) * 2.54;
        height_cm = (infoImage.Height/infoImage.YResolution) * 2.54;
        radius_um = (radius_px/infoImage.XResolution) * 10000 * 2.54;
        centers_um = (centers_px/infoImage.XResolution) * 10000 * 2.54;
    else
        disp('Unknown resolution unit, centimeters assumed.');
        width_cm = infoImage.Width/infoImage.XResolution;
        height_cm = infoImage.Height/infoImage.YResolution;
        radius_um = (radius_px/infoImage.XResolution) * 10000;
        centers_um = (centers_px/infoImage.XResolution) * 10000;
    end

    % Calculate real image area, track density, create tables with track
    % Radii [um] and positions [pixels], 2nd with Radii [px] and centers
    % [px], sort them ascending according to the radii and calculate number
    % of tracks 
    width_um = num2str(round(width_cm * 10000));
    height_um = num2str(round(height_cm * 10000));
    area_cm = width_cm * height_cm;
    density = length(radius_px)/area_cm;
    den = sprintf('%.3e', density);
    tab_um = table(radius_um,centers_um);
    tab_um = sortrows(tab_um);
    tab_px = table(radius_px,centers_px);
    tab_px = sortrows(tab_px);
    tracks = length(radius_px);
    TrackDensity_cm2 = [TrackDensity_cm2; density];
    cd ..;

    % Create images and tables, export them
    imageName = join([prefixOrig, prefixEdit, noStartNoFormat, ' [', num2str(tracks), '; ', den, ' - cm2; ', width_um, ' x ', height_um, ' um]', format], '');
    sheetName = join([prefixOrig, prefixEdit, noStartNoFormat,  ' radii, position.xlsx'], '');
    histogramName = join(['Histogram ', prefixEdit, noStartNoFormat, ' radii [um]', format], '');
    histogramTitle = join([prefixOrig, prefixEdit, noStartNoFormat, ' radii [', num2str(tracks), '; ', den, ' - cm2',']'], '');
    writetable(tab_um,sheetName,'Sheet','um');
    writetable(tab_px,sheetName,'Sheet','px');
    imshow(imgOrig);
    hold on;
    viscircles(centers_px,radius_px,'LineWidth',lineWidth);
    exportgraphics(gcf,imageName,"Resolution",300);
    hold off;
    if tracks > 0
        histogramBins = 0:(ceil(max(radius_um))/20):ceil(max(radius_um));
        histogram(radius_um, histogramBins);
        hold on;
        xlabel('r [$\mu$m]',Interpreter='latex',FontSize=20);
        ylabel('trace count [$\#$]',Interpreter='latex',FontSize=20);
        title(histogramTitle,FontSize=16);
        saveas(gcf, histogramName);
    end
    hold off;
    movefile(imageName,directory);
    movefile(sheetName,directory);
    if tracks > 0
        movefile(histogramName,directory);
    end
    Tracks = [Tracks; tracks];
end

%Final tables with number of tracks and chosen processing parameters
tabSet = table(imageNames, Tracks, TrackDensity_cm2);
tabParam = table(imageNames, RangeLow, RangeHigh, Sensitivity);
outputName = join(['AAA Output ' prefixEdit '.xlsx'],'');
writetable(tabSet,outputName);
ChosenParamsName = join(['AAA Chosen Parameters ' prefixEdit '.xlsx'],'');
writetable(tabParam,ChosenParamsName);
movefile(outputName, directory);
movefile(ChosenParamsName, directory);

% delete all files with the processed and chosen images
if boolDeleteChosen == 1
    cd(join(['Edit ', prefixEdit], ''));
    info5 = dir;
    for k = 3:length(info5)
        if info5(k).isdir
            delete(join([info5(k).name '/Chosen/*'],''));
            rmdir(join([info5(k).name '/Chosen'],''));
            delete(join([info5(k).name '/*'],''));
            rmdir(info5(k).name);
        end
    end
    cd ..;
end

disp('Executed successfully! :) ')
end