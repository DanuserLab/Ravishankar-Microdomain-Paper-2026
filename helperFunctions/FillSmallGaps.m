function [missingFilled] = FillSmallGaps(startingMovie, gap)

startingMovie(startingMovie ==0) = nan;
for i = 1:size(startingMovie,1)
    for j = 1:size(startingMovie,2)
        missingFilled(i, j,:) = fillmissing(squeeze(startingMovie(i,j,:)), 'spline' ,'MaxGap', gap, 'EndValues','none');
    end
end
end
