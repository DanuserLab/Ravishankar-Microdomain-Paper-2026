
%% single channel statistics computation

% Single Channel Computation - Not Broken Up..
mdMovieSets = cellfun(@(x) x(:,1, 1, sensitivitySelection), mdMovieSetsStart, 'UniformOutput', false);
mdMovieScoreSets = cellfun(@(x) x(:,1, 1, sensitivitySelection), movieScoreStart, 'UniformOutput', false);

counter = 1;
for setVal = 1:length(mdMovieSets)
    for index = 1:length(mdMovieSets{setVal})
        mdsWorking = mdMovieSets{setVal}{index};
        mdsScores = mdMovieScoreSets{setVal}{index};
        numTimePoints = [];
        for mdID = 2:max(mdsWorking(:))
            numPixels = squeeze(sum(mdsWorking == mdID, 1:2));
            scorePerFrame = (mdsWorking == mdID) .* mdsScores;
            mdSizeByMean(mdID-1) = mean(numPixels(numPixels>0)); % md Size that we will use..
            mdScoreByMax(mdID-1) = max(scorePerFrame(:));
            if sum(numPixels(:)) >0
                numTimePoints(mdID-1) = length((numPixels(numPixels >0))); % this vector tells us the # of time points containing the md...
            end
        end

        numTimePoints = numTimePoints(numTimePoints > 0);
        allMDLifetimes{counter}= numTimePoints;
        mdMedianLifetimes(counter) = median(numTimePoints, 'omitnan');
        mdMeanLifetimes(counter) = mean(numTimePoints,  'omitnan');

        mdCounts(counter) = max(length(numTimePoints));

        allMDSize{counter} = mdSizeByMean;
        mdMedianSize(counter) = median(mdSizeByMean, 'omitnan'); % compute
        mdMeanSize(counter) = mean(mdSizeByMean, 'omitnan');

        mdScoreByMax = mdScoreByMax(2:end);
        mdInfoMedian(counter) = median(mdScoreByMax, 'omitnan');
        mdInfoMean(counter) = mean(mdScoreByMax, 'omitnan');
        allMDInfo{counter} = mdScoreByMax;

        mdMicrodomainCoverage(counter) = sum(mdsWorking>1, 'all')/sum(mdsWorking>0,'all');
        labelsCell(counter) = setVal;
        labelsCellAll{counter} = repmat(setVal, [length(mdScoreByMax), 1]);

        mdSizeByMean = [];
        mdScoreByMax =[];

 
        counter = counter + 1;
    end
end
