function [collectedTS, updatedClustersImage, kList, kMax, locs, x, y] = InitializeUnits(workingMatrix, totalIntensityCutoff, percentageNonZero)
% 
% workingMatrix = workingMovieSet{1,1};
% totalIntensityCutoff = 1.5e4;
% percentageNonZero = 20;

collectedTS = [];
updatedClustersImage = zeros([size(workingMatrix,1), size(workingMatrix,2)]);

if percentageNonZero > -1
    myIndex = sum(workingMatrix > 0, 3) > (percentageNonZero/100 * size(workingMatrix,3));
else
myIndex = sum(workingMatrix,3) > totalIntensityCutoff;
end
[x,y] = find(myIndex);
locs = [x,y];

for i = 1:max(size(x))
    i;
    collectedTS(:,i) = squeeze(workingMatrix(x(i), y(i), :));
end
initialIDS = 1:max(size(x));
for a = 1:max(size(x))
    updatedClustersImage(x(a), y(a)) = a;
end

kList = initialIDS;
kMax = max(updatedClustersImage(:));

end