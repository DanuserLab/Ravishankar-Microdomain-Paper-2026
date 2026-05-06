
function [newMovie, xRangeMin, xRangeHigh, yRangeMin, yRangeHigh] = ClippingMovie(startingMovie, totalIntensityCutoff)
startingMovie(isnan(startingMovie)) = 0;

sumMovie = sum(startingMovie,3);
[xRange, yRange] = find(sumMovie > totalIntensityCutoff);


xRangeMin = max(min(xRange),6);
yRangeMin = max(min(yRange),6);

xRangeHigh = min(max(xRange), size(startingMovie,1)-5);
yRangeHigh = min(max(yRange), size(startingMovie,2)-5);
newMovie = startingMovie((xRangeMin - 5):(xRangeHigh +5), (yRangeMin -5):(yRangeHigh + 5),:);
end