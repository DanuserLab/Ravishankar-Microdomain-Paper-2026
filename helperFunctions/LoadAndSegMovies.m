function [movieSetDS, movieSetDS_Clip] = LoadAndSegMovies(folderGroup, detrendMovie,timeRange)


cellSet = [];
cellNum = [];
for i = 1:length(folderGroup)
cellSet = [cellSet; repmat(i,[length(dir(folderGroup{i}))-2, 1])]
cellNum = [cellNum, [1:(length(dir(folderGroup{i})) -2)]]
end

%read in movies...
for ii = 1:length(cellSet)
  %  hh = msgbox(append('working on Movie', string(ii)))
    i = cellSet(ii);
    index = cellNum(ii);
    valNorm = [];
    
    fileNames = dir(folderGroup{i});
    workingMovie = readtiff(append(folderGroup{i}, '/', fileNames(index+2).name));
    workingMovieTemp = arrayfun(@(x) imresize(workingMovie(:,:,x), 1), 1:size(workingMovie,3), 'UniformOutput', false);
    workingMovieTemp = cat(3,workingMovieTemp{:});
    workingMovieUpdated = workingMovieTemp;
    for i = 1:size(workingMovieTemp,3)
        tempFrame = workingMovieTemp(:,:,i);
        tempFrameVals = tempFrame(:);
        tempFrameVals = tempFrameVals(tempFrameVals > 0);
        zscoreVals = zscore(double(tempFrameVals));
        if isempty(tempFrameVals(find(zscoreVals < -2)))
            cutoff = 0;
        else
        cutoff = max(max(tempFrameVals(find(zscoreVals < -2))), 0);
        end
       % cutoff = prctile(zscore(tempFrameVals), 5);
        newFrame = double(tempFrame) .* double(imfill(tempFrame > cutoff, 'holes'));
        workingMovieUpdated(:,:,i) = newFrame;
    end
    %movieSetDS_Raw{ii} = double(workingMovieTemp);

    for i = 1:size(workingMovieUpdated,3)
    tempFrame = workingMovieUpdated(:,:,i);
    valNorm(i) = mean(tempFrame(tempFrame>0));
    end
    valNorm_Scale = valNorm./(valNorm(1));

    %trendLineMovie = squeeze(mean(workingMovieUpdated(workingMovieUpdated), 1:2));
    if detrendMovie == 1
        for i = 1:size(workingMovieUpdated,1)
            for j = 1:size(workingMovieUpdated,2)
                workingMovieUpdated(i,j,:) = squeeze(double(squeeze(workingMovieUpdated(i,j,:))))./double(valNorm_Scale');
            end
        end
    end
    
    workingMovieUpdated(workingMovieUpdated<0) = 0;
        

    if timeRange == - 1
        timeRange = 1:size(workingMovieUpdated,3);
    end
    movieSetDS{ii} = double(workingMovieUpdated(:,:,timeRange));


  
%     
%     multOfEight = 8 .* (1:50);
%     
%     size1 = multOfEight(find(multOfEight < size(movieSetDS{ii}, 1),1,  'last'));
%     size2 = multOfEight(find(multOfEight < size(movieSetDS{ii}, 2), 1, 'last'));
   % movieSetDS{ii} = double(workingMovieUpdated(1:size1, 1:size2,:));
    movieSetDS_Clip{ii} = ClippingMovie(movieSetDS{ii}, 0);

end