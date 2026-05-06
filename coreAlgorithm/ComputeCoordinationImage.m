function [infoGraph, infoImageCorrected, updatedClusterImage, locs, edgeTable] = ComputeCoordinationImage(workingMovie, varargin) 

p = inputParser;


%key parameters
addRequired(p, 'workingMovie'); %the movie to be processed
addParameter(p, 'InfoMetric', 'dtw'); 
%the following metrics have been implemented:
%dtw (default)
%granger causality (slow!) 
%person correlation
%cross correlation
%frobenius norm (a 'null' metric')
addParameter(p, 'PercentageNonZero', -1) % percentage of the time series that must be active for it to be an active pixel.  
addParameter(p, 'NeighborCutoff', 1.1); % distance that defines a neighbor - 1.1 amounts to 4. 

%auxillary/experimental/testing parameters
addParameter(p, 'TotalIntensityCutoff', 0); %value that defines background; should be zero in most normal cases. 
addParameter(p, 'DetrendTimeSeries', 0); %optionally detrend time series
addParameter(p, 'ModelOrder', 1); % model order used if granger causality is used to compute coordination
addParameter(p, 'Condition', 0); % control whether conditional (1) or standard granger causality is used. 
addParameter(p, 'InterpolateZeros', 0) % optionally interpolate missing values
addParameter(p, 'ScalingParameter', 1) % scale coordination values by some constant. 

p.parse(workingMovie, varargin{:});
ipResults = p.Results;

totalIntensityCutoff = ipResults.TotalIntensityCutoff;
detrendTimeSeries = ipResults.DetrendTimeSeries;
modelOrder = ipResults.ModelOrder;
condition = ipResults.Condition;
neighborCutoff = ipResults.NeighborCutoff;
infoMetric = ipResults.InfoMetric;
percentageNonZero = ipResults.PercentageNonZero;
interpolateZeros = ipResults.InterpolateZeros;
scalingParameter = ipResults.ScalingParameter;

%Get the Coordination Vals
[~, edgeWeights, nodesA, nodesB, locs, updatedClusterImage, ~, ~] = ComputeCoordination(workingMovie, 'TotalIntensityCutoff', totalIntensityCutoff,'DetrendTimeSeries', detrendTimeSeries, 'Condition', condition, 'NeighborCutoff', neighborCutoff, 'InfoMetric', infoMetric, 'ModelOrder', modelOrder, 'PercentageNonZero', percentageNonZero, 'InterpolateZeros', interpolateZeros, 'ScalingParameter', scalingParameter);

infoGraph = graph(nodesA, nodesB, edgeWeights);
nodesCat = [nodesA, nodesB];
nodeMax = max(max(nodesCat));
H = simplify(infoGraph, 'sum');
edgeTable = adjacency(H, 'weighted');
imSize = size(updatedClusterImage);

%define information iamge. 
infoImage = zeros(size(updatedClusterImage));
randImage = zeros(size(updatedClusterImage));
counters = zeros(size(edgeWeights));
for ii = 1:size(edgeWeights,2)
     infoImage(locs(nodesB(ii),1), locs(nodesB(ii),2)) = infoImage(locs(nodesB(ii),1), locs(nodesB(ii),2))  + edgeWeights(ii);
     counters(nodesB(ii)) = counters(nodesB(ii)) + 1;
end

%define the info image to be the mean of all ingoing edges. 
infoImageCorrected = zeros(size(updatedClusterImage));
for jj = 1:size(edgeWeights,2)
     infoImageCorrected(locs(nodesB(jj),1), locs(nodesB(jj),2)) = infoImage(locs(nodesB(jj),1), locs(nodesB(jj),2))/counters(nodesB(jj));
end

nonInfValues= infoImageCorrected(isinf(infoImageCorrected) == 0);
infoImageCorrected(isinf(infoImageCorrected)) = max(nonInfValues);

infoImageCorrected(updatedClusterImage == 0) = nan; %set the non cluster values to be equal to 0. 

end
