indexSet = combvec(1:length(indexScan), 1, 1:length(cutoffRanges), 1:length(sensitivityRange))';

for i = 1:size(indexSet,1)
    ii= indexSet(i,1);
    r = indexSet(i,2);
    c = indexSet(i,3);
    s= indexSet(i,4);
    [movieSets_Refined{ii, r, c, s}, movieSets_RefinedWithConfidence{ii, r, c, s}] =  RefineMicrodomainLifetime(mdMovie{ii, r,c, s}, rollingNormMovieCollect_real{ii, selectedMetrics, r}, minStream);
    %eMicrodomainLifetime(mdMovie{ii, r,c, s}, rollingNormMovieCollect_real{ii, selectedMetrics, r}, minStream);
    movieSets_Refined_Score{ii, r, c, s} = (movieSets_Refined{ii, r, c, s} >1) .* mdMovieCompiled_Score{ii, r, c, s};

end

