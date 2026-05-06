allFolders = split(genpath(sourceFolder), ":");
%allFolders = allFolders(1:4)
%count the number of slahes
slashCount = cellfun(@(x) count(x, '/'), allFolders);
folderGroups= allFolders(find(slashCount == max(slashCount))); % find all terminal folders...in theory this should work?

[movieSet, movieSet_Clip] = LoadAndSegMovies({folderGroups{folderSelect}},1, myTimeRange);

folderGroup = {folderGroups{folderSelect}};
startingIndexMovieSetDS = min(indexScan) - 1;

saveLabel = replace(replace(folderGroups{folderSelect}, sourceFolder, ''), '/', '_');
% if splitFolders > 0
%     saveLabel = append(saveLabel,  '_', 'pt', string(splitFolders));
% end

numFrames = min(cellfun(@(x) size(x,3), movieSet));




