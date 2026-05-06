function [refinedMovie, mdsWithConfidence, sizeCollectBefore, sizeCollectAfter] = RefineMicrodomainLifetime(mdsWorking, rollingMovieWorking, minSpace)

%retrive the confidence values for all the different domains... as well as
%their scores over time. 

sizeCollectBefore = [];
sizeCollectAfter = [];

allMDDetected = unique(mdsWorking);
allMDDetected = setdiff(allMDDetected, [0, 1]);
mdsWithConfidence = {};
if length(allMDDetected) > 0
    for jj = 1:length(allMDDetected)
        jj
        mdsWithConfidence{jj,1} = ((mdsWorking == allMDDetected(jj)));
        scoredPixels = (mdsWorking == allMDDetected(jj)) .* rollingMovieWorking;
        scoredPixels(scoredPixels == 0) = nan;
        mdsWithConfidence{jj,2} =  mean(scoredPixels(scoredPixels > 0), 'all', 'omitnan');
        scoreStream = mean(scoredPixels, 1:2, 'omitnan');
        mdsWithConfidence{jj,3} = squeeze(scoreStream(isnan(scoreStream) == 0));
        mdsWithConfidence{jj,4} = find(isnan(scoreStream) ==0);
    end
    mdsWithConfidence = sortrows(mdsWithConfidence, 2, 'descend');
end



%%  Refine Microdomain Lifetimes

for i = 1:size(mdsWithConfidence,1)
    
    mdsCollectUpdate = zeros(size(mdsWithConfidence{i,1}));
    sizeCollectBefore(i) = length(mdsWithConfidence{i,3});

    %find at most changes points
    ipt = findchangepts(mdsWithConfidence{i,3}, 'Statistic', 'mean', 'MaxNumChanges', 2, 'MinDistance', minSpace);

    % if changes points are found, refine the lifetime to lie within the
    % largest stretch
    if length(ipt) > 0
        mdTimeFrame = mdsWithConfidence{i,4};


        iptTemp = [1; ipt; length(mdsWithConfidence{i,3})];
        [~, maxStretch] = max(diff(iptTemp));
        prunedRange = iptTemp(maxStretch):iptTemp(maxStretch+1);
        prunedRangeUpdated = mdTimeFrame(prunedRange);
        mdsCollectUpdate(:,:,prunedRangeUpdated) = mdsWithConfidence{i,1}(:,:,prunedRangeUpdated);
        mdsWithConfidence{i,5} = mdsCollectUpdate;

        sizeCollectAfter(i) = length(prunedRange);

    else % if we don't find chagne points don't do anything
        mdsWithConfidence{i,5} =  mdsWithConfidence{i,1}; 
        sizeCollectAfter(i) = sizeCollectBefore(i);
    end
end

% Recompile movie using refined domains. 

refinedMovie = mdsWorking  >0;
for i = 1:size(mdsWithConfidence,1)
    refinedMovie = refinedMovie + (i .* mdsWithConfidence{i,5});
end

end



