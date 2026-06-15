function crEdit(prefixOrig,prefixEdit,format,boolInvert)
% Version 1.0
% IMAGE PREPROCESSING

% This function selects all files with format 'formatOrig' and starting
% with 'prefixOrig', converts them into grayscale (inverts if requested)
% and saves into folder "Edit + 'prefixEdit'"

% Find the original images
info = dir;
fileNumbers = 3:length(info);
images = [];
for i = fileNumbers
    if (endsWith(info(i).name, format)) && (startsWith(info(i).name, prefixOrig)) && (~info(i).isdir)
        images = [images convertCharsToStrings(info(i).name)];
    end
end

% Create folder "Edit + 'prefixEdit'"
folderName = join(['Edit ',prefixEdit],'');
mkdir(folderName);

% Convert each image into grayscale (invert if requested) and save edited
% image in the previously created folder
for i = images
    img = imread(i);
    img = rgb2gray(img);
    if boolInvert == 1
        img = 255 - img;
    end
    nameEdit = join([prefixEdit,eraseBetween(i,1,strlength(prefixOrig))],'');
    imwrite(img,nameEdit);
    movefile(nameEdit,folderName);
end
disp('Executed successfully! :) ')
end