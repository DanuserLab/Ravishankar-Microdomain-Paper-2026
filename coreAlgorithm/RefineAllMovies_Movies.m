indexSet = combvec(1:length(indexScan), 1, 1:length(cutoffRanges), 1:length(sensitivityRange))';

for i = 1:size(indexSet,1)
    ii= indexSet(i,1);
    r = indexSet(i,2);
    c = indexSet(i,3);
    s= indexSet(i,4);
    [movieSets_Refined_Mean{cellIndex, r, c, s}, movieSets_RefinedWithConfidence_Mean{cellIndex, r, c, s}] =  RefineMicrodomainLifetime(mdMovie{cellIndex, r,c, s}, rollingNormMovieCollect_real{cellIndex, selectedMetrics, r}, minStream);
    movieSets_Refined_Score_Mean{cellIndex, r, c, s} = (movieSets_Refined_Mean{cellIndex, r, c, s} >1) .* mdMovieCompiled_Score{cellIndex, r, c, s};

end

