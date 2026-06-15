function crFind(prefixOrig, prefixEdit, format, rangeLow, rangeHigh, rangeSensitivity, boolInMicrons, lineWidth)
% Version 1.0
% TRACKS DETECTION
% This function runs the Hough Transform (imfindcircles function) -
% searching for tracks on the preprocessed image. "PrefixOrig" is the
% prefix of the original images (from microscope) - can be "" (empty
% array). "Prefix Edit" is the chosen prefix of the edited images. Can not
% be an empty array. "Format" is obviously format of the images. Passed as
% an array. (Char or string). Must be the same for the original and
% processed image, usually '.tif'. "RangeLow" and "RangeHigh" can be
% scalars or arrays and represent the lower and upper limits of size of
% the searched tracks. Can be passed in pixels - then they must be integers.
% Set "BoolInMicrons" to 0 then. Can also be passed in micrometers and have
% any numeric value. Rescaling to pixels is done using original image
% metadata. Set "BoolInMicrons" to 1 in this case."RangeSensitivity" can be any number
% between 0 and 1, represents sensitivity of the track detection. Default
% value 0.85, usually 0.91 - 0.97. Values over 0.98 give bad results. The
% code runs all combinations of "RangeLow", "RangeHigh" and "Sensitivity".
% "LineWidth" represents the thickness of circles on the detected tracks.
% Default value is 0.2, but can be changed for lucidity.

% Measure time and number of iterations
tic
iterations = 0;

% Find the original images
info = dir;
fileNumbers = 3:length(info);
imagesOrig = [];
for i = fileNumbers
    if (endsWith(info(i).name, format)) && (startsWith(info(i).name, prefixOrig)) && (~info(i).isdir)
        imagesOrig = [imagesOrig convertCharsToStrings(info(i).name)];
    end
end

%Change unit according to boolInMicrons
if boolInMicrons == 1
    unit = 'um';
else
    unit = 'px';
end

% Start the loop for each image
for i = imagesOrig

    % Create additional names used in naming folders and processed images
    noStart = eraseBetween(i, 1, strlength(prefixOrig));
    noStartNoFormat = eraseBetween(noStart, strlength(noStart) - strlength(format) + 1, strlength(noStart));
    edit = join([prefixEdit, noStart],'');
    editNoFormat = eraseBetween(edit, strlength(edit) - strlength(format) + 1, strlength(edit));

    % Create the folder according to the "imfindcircles" parameters and
    % folder "Chosen" inside of it
    if length(rangeLow) == 1
        folderName1 = num2str(rangeLow);
    else
        folderName1 = join([num2str(min(rangeLow)), '-', num2str(max(rangeLow))], '');
    end
    if length(rangeHigh) == 1
        folderName2 = num2str(rangeHigh);
    else
        folderName2 = join([num2str(min(rangeHigh)), '-', num2str(max(rangeHigh))], '');
    end
    if length(rangeSensitivity) == 1
        folderName3 = num2str(rangeSensitivity);
    else
        folderName3 = join([pad(num2str(min(rangeSensitivity)), 4, 'right', '0'), '-', pad(num2str(max(rangeSensitivity)), 4, 'right', '0')], '');
    end
    folderName = join(['Edit ', prefixEdit,'/', editNoFormat, ' [', folderName1, ' ', unit, '; ', folderName2, ' ', unit, '; ', folderName3, ']'], '');
    mkdir(folderName);
    folderChosen = join([folderName, '/Chosen'],'');
    mkdir(folderChosen);

    % Check rescaling pixels into microns if needed
    if boolInMicrons == 1
        info = imfinfo(i);
        if info.XResolution ~= info.YResolution
            disp("X-Resolution is not matching Y-Resolution, using X-Resolution for rescaling microns into pixels")
        end
    end

    % Run imfindcircles with the chosen parameters
    for H = rangeHigh
        for L = rangeLow
            if H <= L
                disp(join(["RangeHigh (" H ") is lower/equal to RangeLow (" L "), skipping this iteration. (" i ')'], ''));
                break
            end
            for S = rangeSensitivity
                % Load original and edited images
                img = imread(i);
                folder0Name = join(['Edit ',prefixEdit],'');
                cd(folder0Name);
                ImgEdit = imread(join([prefixEdit, noStart], ''));
                cd ..;

                % Rescale the microns into pixels
                if boolInMicrons == 1
                    if (convertCharsToStrings(info.ResolutionUnit) == "Centimeter")
                        Lnew = round((L*info.XResolution)/10000);
                        Hnew = round((H*info.XResolution)/10000);
                    elseif (convertCharsToStrings(info.ResolutionUnit) == "Inch")
                        Lnew = round((L*info.XResolution)/25400);
                        Hnew = round((H*info.XResolution)/25400);
                    else
                        disp('Unknown resolution unit, centimeters assumed.');
                        Lnew = round((L*info.XResolution)/10000);
                        Hnew = round((H*info.XResolution)/10000);
                    end
                else
                    Lnew = L;
                    Hnew = H;
                end
                % Run the circle detecion and save the processed image
                [c,r] = imfindcircles(ImgEdit, [Lnew Hnew], Sensitivity = S);
                imshow(img);
                hold on;
                viscircles(c,r,'LineWidth',lineWidth);
                imageResult = join([prefixEdit, noStartNoFormat, ' [', num2str(Lnew), '; ', num2str(Hnew), '; ', pad(num2str(S), 4, 'right', '0'), ']', ' (', num2str(length(r)), ')', format], '');
                exportgraphics(gcf,imageResult,"Resolution",300);
                hold off;
                movefile(imageResult, folderName);
                iterations = iterations + 1;
            end
        end
    end

end

time = toc;
message = join(['Code executed successfully in ', num2str(time), ' s. Duration of a single iteration was ', num2str(time/iterations), ' s. :)']);
disp(message);

end