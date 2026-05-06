for i = 1:length(indexScan)
    for k = selectedMetrics
        for r = 1:size(rollingNormMovieCollect_real,3)
            for s = 1:length(sensitivityRange)
                [mdTableNoCutoff{i,k,r, s}, segmentedMovieNoCutoff{i,k, r, s}] = SegmentInformationMovie2(rollingNormMovieCollect_real{i,k, r}, minMDSize, maxMDSize, 4, sensitivityRange(s), movMedianParam);

                for c = 1:length(cutoffRanges)
                    tempTable = mdTableNoCutoff{i,k, r, s};
                    tempMovie = segmentedMovieNoCutoff{i,k, r, s};
                    if isempty(tempTable) == 0
                        mdTableCutoff{i,k, r, c, s} = tempTable(find(cell2mat(tempTable(:,1)) > cutoffRanges(c)),:);
                        segmentedMovie_Cutoff{i,k, r, c, s} = (tempMovie .* (tempMovie > (cutoffRanges(c)+1)));
                    end
                end
            end
        end
    end
end
