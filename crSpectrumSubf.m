function crSpectrumSubf(prefixEdit, omitStart, OmitEnd, boolAbsorbersExcel, boolSubtractBackground)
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
        crSpectrum(prefixEdit, omitStart, OmitEnd, boolAbsorbersExcel, boolSubtractBackground);
        disp(join(['(' l ': ' count '/' length(allFolders) ')'],''))
        count = count + 1;
        cd ..;
        close;
    end
else
    for l = subFolders
        cd(l);
        crSpectrum(prefixEdit, omitStart, OmitEnd, boolAbsorbersExcel, boolSubtractBackground);
        disp(join(['(' l ': ' count '/' length(subFolders) ')'],''))
        count = count + 1;
        cd ..;
        close;
    end
end
disp('Executed successfully for all subfolders! :)')
end