indexSet = combvec(1:length(indexScan), 1, 1:length(cutoffRanges), 1:length(sensitivityRange))';

for i = 1:size(indexSet,1)
    ii= indexSet(i,1);
    rr = indexSet(i,2);
    c = indexSet(i,3);
    s= indexSet(i,4);
    if isempty(mdTableCutoff{ii,selectedMetrics, r, c, s}) == false
    [mdMovie{ii, r, c, s}, mdMovieCompiled_Score{ii, r, c, s}] = StichMD(mdTableCutoff{ii,selectedMetrics, r, c, s}, movieSet_Clip{ii+startingIndexMovieSetDS}, minJaccardSpatial, minStream);
    end
end
