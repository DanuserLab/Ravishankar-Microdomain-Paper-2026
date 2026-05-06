allFolders = split(genpath(sourceFolder), ":");
slashCount = cellfun(@(x) count(x, '/'), allFolders);  %count the number of slahes
folderGroups= allFolders(find(slashCount == max(slashCount))); % find all terminal folders

[movieSet, movieSet_Clip] = LoadAndSegMovies({folderGroups{folderSelect}},1, myTimeRange);

folderGroup = {folderGroups{folderSelect}};


if splitFolders == 0
indexScan = 1:length(movieSet);

elseif splitFolders == 1
        indexScan = 1:(floor((length(movieSet)/2)));
elseif splitFolders == 2
    indexScan = floor((length(movieSet)/2)) + 1:(length(movieSet));
end

%very sloppy..but this will basically override the above..
if thirds == 1
checkPoints = [0, floor(1/3 * length(movieSet)), floor(2/3 * length(movieSet)), length(movieSet_Clip)];
indexScan = (checkPoints(splitFolders)+1):checkPoints(splitFolders+1);
end

if fourths == 1
checkPoints = [0, floor(1/4 * length(movieSet)), floor(1/2 * length(movieSet)),floor(3/4* length(movieSet)), length(movieSet_Clip)];
indexScan = (checkPoints(splitFolders)+1):checkPoints(splitFolders+1);
end

if exist('oneByOne')
    if oneByOne == 1
        indexScan = splitFolders;
    end
end

startingIndexMovieSetDS = min(indexScan) - 1;

saveLabel = replace(replace(folderGroups{folderSelect}, sourceFolder, ''), '/', '_');
if splitFolders > 0
    if splitFolders < 10
            saveLabel = append(saveLabel,  '_', 'pt0', string(splitFolders));
    else
    saveLabel = append(saveLabel,  '_', 'pt', string(splitFolders));
    end
end

numFrames = min(cellfun(@(x) size(x,3), movieSet));