%% Compute Stats
clear labelsCell

count = 1;
for setVal = 1:length(mdMovieSetsStart)
    for index = 1:length(mdMovieSetsStart{setVal})
        mdsWorking = mdMovieSetsStart{setVal}{index, 1, sC, sS};
        mdsScores = movieScoreStart{setVal}{index,1, sC, sS};
        numTimePoints = [];
        rollingInfoMovie = rollingInfoSetsStart{setVal}{index, 5};
        for mdID = 2:max(mdsWorking(:))
            numPixels = squeeze(sum(mdsWorking == mdID, 1:2));
            scorePerFrame = (mdsWorking == mdID) .* mdsScores;
            %mdSizeByMedian(mdID) = median(numPixels(numPixels>0));
   
            %mdSizeByMax(mdID) = max(numPixels(numPixels>0));
            if sum(numPixels(:)) >0
                numTimePoints(mdID) = length((numPixels(numPixels >0))); % this vector tells us the # of time points containing the md...
                         mdSizeByMean(mdID) = mean(numPixels(numPixels>0)); % md Size that we will use..
            mdScoreByMax(mdID) = max(scorePerFrame(:));
            end
        end

        numTimePoints = numTimePoints(numTimePoints > 0);

        allMDLifetimes{count}= numTimePoints;
        mdMedianLifetimes(count) = median(numTimePoints, 'omitnan');
        mdMeanLifetimes(count) = mean(numTimePoints,  'omitnan');
        mdLifetimeFlux(count) = var(numTimePoints,1);

        mdCounts(count) = max(length(numTimePoints)); % number of different mds... hopefully robust to

        mdMedianSize(count) = median(mdSizeByMean, 'omitnan'); % compute
        mdMeanSize(count) = mean(mdSizeByMean, 'omitnan');
        mdSizeFlux(count) = var(mdSizeByMean, 1, 'omitnan');

        mdInfoMedian(count) = median(mdScoreByMax(mdScoreByMax>0), 'omitnan');
        mdInfoMean(count) = mean(mdScoreByMax(mdScoreByMax>0), 'omitnan');
        mdInfoFlux(count) = var(mdScoreByMax(mdScoreByMax>0), 1, 'omitnan')

        mdMicrodomainCoverage(count) = sum(mdsWorking>1, 'all')/sum(mdsWorking>0,'all');
        labelsCell(count) = setVal;


        % sloppy - but here we are - compute the number of domains at each
        % timepoint

        for t  = 1:30 %size(mdsWorking,3)
            scoreFrame = mdsScores(:,:,t);
            mdNumberRunning(t) = bwconncomp(mdsWorking(:,:,t) > 1).NumObjects;
            mdAreaPercentRunning(t) = sum(mdsWorking(:,:,t) > 1)/sum(mdsWorking(:,:,t)> 0);
            medianScore(t) = median(unique(scoreFrame(scoreFrame> 1)), 'omitnan');
            meanScore(t) = mean(unique(scoreFrame(scoreFrame>1)), 'omitnan');
            medianSize(t) = median(cellfun(@length, (bwconncomp(mdsWorking(:,:,t) > 1).PixelIdxList)));
            meanSize(t) = mean(cellfun(@length, (bwconncomp(mdsWorking(:,:,t) > 1).PixelIdxList)));
            medianScoreWeighted(t) = median(scoreFrame(scoreFrame> 1), 'omitnan');
            meanScoreWeighted(t) = mean(scoreFrame(scoreFrame> 1), 'omitnan');
            meanCoordinationOverall(t) = mean(rollingInfoMovie(rollingInfoMovie >0));

        end
        mdNumberRunningVar(count) = var(mdNumberRunning(mdNumberRunning>0));
        mdNumberRunningMedian(count) = median(mdNumberRunning);
        mdAreaPercentRunningVar(count) = var(mdAreaPercentRunning(mdAreaPercentRunning > 0));

        mdNumberRunningCollect{count} = mdNumberRunning;
        mdAreaPercentRunningCollect{count} = mdAreaPercentRunning;
        mdScoreMedianRunningCollect{count} = medianScore;
        mdScoreMeanRunningCollect{count} = meanScore;
        mdSizeMedianRunningCollect{count} = medianSize;
        mdSizeMeanRunningCollect{count} = meanSize;
        mdScoreMeanWeightRunningCollect{count} = meanScoreWeighted;
        mdScoreMedianWeightRunningCollect{count} = medianScoreWeighted;

        mdScoreTotal{count} = meanCoordinationOverall;

        clear mdNumberRunning mdAreaPercentRunning median meanScore medianSize meanSize meanScoreWeighted medianScoreWeighted meanCoordinationOverall
        count = count + 1;
    end
end