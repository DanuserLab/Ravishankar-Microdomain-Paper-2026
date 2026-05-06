function [workingMovieSet, workingMovieSetLabels] = ComputeWorkingMovieSet_DS(workingMovies, metricIndex, timeStart,timeInterval, timeAnchor, timeLabel, dsLevels, interpMethod, missingGapMax, pyramid, padMethod)
% 
% workingMovies = movieSet_Clip(indexScan)
% % metricIndex = selectedMetrics, timeStart, timeInterval, timeAnchor, pNonZero, dsLevels, 'bicubic', gapFill, pyramidParam , padMethod
% metricIndex = selectedMetrics
% timeLabel = bwLabel, 
% interpMethod = 'bicubic'
% missingGapMax = gapFill
% pyramid = pyramidSetting


workingMovieSet = {};
workingMovieSetLabels = ["clippedMovie", "metric", "realOrShuffled", "originalMoveNumber", "timeIndex", "ShuffleNumber", "timeAnchor", "timeLabel", "downsample"];

for ii = 1:length(workingMovies)
    ii
    workingMovieOriginal = FillSmallGaps(workingMovies{ii}, missingGapMax);

    for d = 1:length(dsLevels)
        if pyramid == 1

        workingMovieTemp = arrayfun(@(x) imresize_PadBorder_Pyramid(workingMovieOriginal(:,:,x), dsLevels(d), interpMethod, padMethod), 1:size(workingMovieOriginal,3), 'UniformOutput', false);
        workingMovieOri_DS = cat(3,workingMovieTemp{:});

        else

        workingMovieTemp = arrayfun(@(x) imresize_PadBorder(workingMovieOriginal(:,:,x), dsLevels(d), interpMethod, padMethod, 'zero'), 1:size(workingMovieOriginal,3), 'UniformOutput', false);
        workingMovieOri_DS = cat(3,workingMovieTemp{:});
        end

        
        for t = 1:length(timeInterval)
            workingMovie = workingMovieOri_DS(:,:,timeStart(t):(timeStart(t)+timeInterval(t)));
            workingMovie(isnan(workingMovie)) = 0;

            for k = metricIndex
                workingMovieSet{end+1,1} = workingMovie;
                workingMovieSet{end,2} = k;
                workingMovieSet{end,3} = 'real';
                workingMovieSet{end,4} = ii; %movie ID
                workingMovieSet{end,5} = t; %for each, bandwidth, index
                workingMovieSet{end,6} = 1; %old placeholder for shuffle number. 
                workingMovieSet{end,7} = timeAnchor(t);
                workingMovieSet{end,8} = timeLabel(t);
                workingMovieSet{end,9} = d;
                
            end
        end

    end
end