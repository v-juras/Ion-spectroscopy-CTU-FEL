function crEditSubf(prefixOrig,prefixEdit,format, boolInvert)
% Version 1.0
% Execute the function for all subfolders, details in enclosed
% documentation

boolAll = 1;
subFolders = [];
count = 1;

if boolAll == 1
    info = dir;
    fileNumbers = 3:length(info);
    allFolders = [];
    for k = fileNumbers
        if (info(k).isdir)
            allFolders = [allFolders convertCharsToStrings(info(k).name)];
        end
    end

    for l = allFolders
        cd(l);
        crEdit(prefixOrig,prefixEdit,format, boolInvert);
        disp(join(['(' l ': ' count '/' length(allFolders) ')'],''))
        count = count + 1;
        cd ..;
    end
else
    for l = subFolders
        cd(l);
        crEdit(prefixOrig,prefixEdit,format, boolInvert);
        disp(join(['(' l ': ' count '/' length(subFolders) ')'],''))
        count = count + 1;
        cd ..;
    end
end
disp('Executed successfully for all subfolders! :)')
end