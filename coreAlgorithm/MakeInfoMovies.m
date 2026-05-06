
realIndex = find(matches((workingMovieSet(:,3)), 'real'));

for i = 1:length(realIndex)
    k = realIndex(i);
    cellIndex = workingMovieSet{k,4};
    metric = workingMovieSet{k,2};
    timePoint = workingMovieSet{k,7};
    bwLabel = workingMovieSet{k,8};
    downsampleIndex = workingMovieSet{k,9};
    infoImageCorrected_real{cellIndex, metric,timePoint, bwLabel, downsampleIndex} = infoImageCorrected{k};
    if isempty(infoImageCorrected_real{cellIndex, metric,timePoint,bwLabel,downsampleIndex}) == false
        upsampleImage{cellIndex, metric,timePoint,bwLabel,downsampleIndex} = imresize_PadBorder(infoImageCorrected_real{cellIndex,metric,timePoint,bwLabel,downsampleIndex}, [size(movieSet_Clip{cellIndex+startingIndexMovieSetDS}, 1), size(movieSet_Clip{cellIndex+startingIndexMovieSetDS}, 2)], 'bicubic', padMethod, 'nan');
    end
end


for cellIndex = 1:size(infoImageCorrected_real, 1)
    for k = 1:size(infoImageCorrected_real, 2)
        rollingInfoMovie = double(movieSet_Clip{cellIndex+startingIndexMovieSetDS}>0);
        rollingCountMovie = double(movieSet_Clip{cellIndex+startingIndexMovieSetDS}>0);
        for t = 1:size(infoImageCorrected_real,3)
            for s = 1:size(infoImageCorrected_real, 4)
                for d = 1:size(infoImageCorrected_real, 5)
                    if isempty(infoImageCorrected_real{cellIndex,k,t,s,d}) == false
                        intervalOfInterest = (t-floor((selectedTimeIntervals(s))/2)):(t+floor(selectedTimeIntervals(s)/2));
                        rollingInfoMovie(:,:,intervalOfInterest) = rollingInfoMovie(:,:,intervalOfInterest) + repmat(upsampleImage{cellIndex,k,t,s,d}, [1,1, length(intervalOfInterest)]);
                        rollingCountMovie(:,:,intervalOfInterest) = rollingCountMovie(:,:,intervalOfInterest) + repmat(imfill(upsampleImage{cellIndex,k,t,s,d} > 0, 'holes'), [1, 1, length(intervalOfInterest)]);
                        maxVal = max(upsampleImage{cellIndex,k,t,s,d}, [], 'all');
%                         
                    end

                end
            end
        end
        
        properDivider = rollingCountMovie - 1;
        properDivider(properDivider <= 1) = 1;
        rollingNormMovieCollect_real{cellIndex, k,1} = (rollingInfoMovie) .* (rollingCountMovie > 1) ./properDivider;       
    end
end


%clean workspace. 
clear upsampleImage
clear edgeTable




