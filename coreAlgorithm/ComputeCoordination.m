function [infoMetric_pValue, infoMetric_Mag, nA, nB, locs, updatedClustersImage, collectedTS, timeSeriesToEvaluate] = ComputeCoordination(workingMatrix, varargin)

%% parameter handling
%workingMatrix - matrix; video which computation is performed on
%totalIntensityCutoff - double; that defines intensity tresholding. we keep
       % all pixels whose sum of intensity over time is greater than the given
        %threshold
%model order - double; defines number of lags. If -1 then we select lags
   %for each time series based on BIC
%condition - logical; if we should condition the information flow results
   %based on neighbors
%neighborCutoff - defines the cutoff in pixel space for defining neighbors

p = inputParser;

addRequired(p, 'workingMatrix');
addParameter(p, 'TotalIntensityCutoff', 0);
addParameter(p, 'DetrendTimeSeries', 1);
addParameter(p, 'ModelOrder', 1);
addParameter(p, 'Condition', 0);
addParameter(p, 'NeighborCutoff', 1.1);
addParameter(p, 'InfoMetric', 'dtw')
addParameter(p, 'PercentageNonZero', 99.99)
addParameter(p, 'InterpolateZeros', 0)
addParameter(p, 'ScalingParameter', 1)

p.parse(workingMatrix, varargin{:});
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

%% define spatiotemporal units.. which in this case are just pixels :)
%this initializes units. right now these are just pixels. Can also be
%adopted to process in blocs. 
[collectedTS, updatedClustersImage, ~, ~, locs, ~, ~] = InitializeUnits(workingMatrix, totalIntensityCutoff, percentageNonZero);

%% defining evaluation time series 
timeSeriesToEvaluate = collectedTS;

if interpolateZeros > 0
    timeSeriesToEvaluate(timeSeriesToEvaluate == 0) = NaN;
    timeSeriesToEvaluate = fillmissing(timeSeriesToEvaluate, 'spline');
end
timeSeriesToEvaluate =  detrend(collectedTS, detrendTimeSeries); %if 1, then we we will remove linear trend; else we will demean. 


%% Finding information flow
% disp('defining pixelwise neighbors')
neighborMatRaw = squareform(pdist(locs));
neighborMatRaw(neighborMatRaw == 0) = 1e5; % avoid self loops
neighborMat = sparse((neighborMatRaw < neighborCutoff));


%% define time series coordination

[nA, nB] = find(neighborMat);
numComparison = length(nA);
infoMetric_pValue = zeros(size(numComparison));
infoMetric_Mag = zeros(size(numComparison));

switch infoMetric

    case {'dynamicTimeWarping', 'dtw'}
        for k = 1:numComparison
            aa = nA(k);
            bb = nB(k);
            dtwDistance = dtw(zscore(timeSeriesToEvaluate(:,aa)), zscore(timeSeriesToEvaluate(:,bb)));
            infoMetric_pValue(k) = dtwDistance;
            infoMetric_Mag(k) =  dtwDistance;
        end
        
        %what we had most recently...
        
        collectedVals = zeros([500,1]);
        for i = 1:500 % we can save a lot of time by precomputing these for select time series...
            ts1 = zscore(randn(length(timeSeriesToEvaluate(:,1)), 1));
            ts2 = zscore(randn(length(timeSeriesToEvaluate(:,1)), 1));

            collectedVals(i) = dtw(ts1, ts2);
        end
        % 
        zTransform = (infoMetric_Mag - mean(collectedVals(:)))./std(collectedVals(:)); % used to be var!
        infoMetric_Mag = max(-zTransform, 0);

  case {'dynamicTimeWarping_AR1', 'dtw_AR1'}
        for k = 1:numComparison
            aa = nA(k);
            bb = nB(k);
            dtwDistance = dtw(zscore(timeSeriesToEvaluate(:,aa)), zscore(timeSeriesToEvaluate(:,bb)));
            infoMetric_pValue(k) = dtwDistance;
            infoMetric_Mag(k) =  dtwDistance;
        end
        
        %what we had most recently...
        Mdl = arima('Constant',0,'AR',{0.5},'Variance',1);
        collectedVals = zeros([500,1]);
        for i = 1:500 % could also precompute 
            YM = simulate(Mdl,length(timeSeriesToEvaluate(:,1)),'NumPaths',2);

            collectedVals(i) = dtw(zscore(YM(:,1)), zscore(YM(:,2)));
        end
        % 
        zTransform = (infoMetric_Mag - mean(collectedVals(:)))./std(collectedVals(:)); 
        infoMetric_Mag = max(-zTransform, 0);
    case {'gc', 'granger causality', 'granger'}
        direction = 1;
        switch condition
            case 1
                %parpool(36)
                for i = 1:numComparison
                  
                    aa = nA(i);
                    bb = nB(i);
                    
                    neighborsB = find(neighborMat(bb,:) >0);
                    neighbors = [neighborsB];
                    conditionIndex = setdiff(neighbors, [aa,bb]);
                    timeSeriesToCondition = timeSeriesToEvaluate(:,conditionIndex);
                    
                    
                    [~, pValue, fStat] = gctest(timeSeriesToEvaluate(:,aa), timeSeriesToEvaluate(:,bb), timeSeriesToCondition, 'NumLags', modelOrder);
                    infoMetric_pValue(i) = pValue;
                    infoMetric_Mag(i) = fStat;
                end
            case 0
                for k = 1:numComparison
                    aa = nA(k);
                    bb = nB(k);
                    %if sum(timeSeriesToEvaluate(:,aa)- timeSeriesToEvaluate(:,bb), 'all') == 0
                        
                        %disp('warning synchronus time series - consider downsampling')
                        %fStat = 2;
                    %else
                    [~, pValue, fStat] = gctest(timeSeriesToEvaluate(:,aa), timeSeriesToEvaluate(:,bb), 'NumLags', modelOrder);
                    infoMetric_pValue(k) = pValue;
                    infoMetric_Mag(k) = fStat;
                    
                end
                
        end
    case {'correlation', 'corr'}
        direction = 1;
        for k = 1:numComparison
            aa = nA(k);
            bb = nB(k);
            [corrValue] = corr(timeSeriesToEvaluate(:,aa), timeSeriesToEvaluate(:,bb));
            infoMetric_pValue(k) = (corrValue);
            infoMetric_Mag(k) = (corrValue);
        end
        
        for i = 1:500
            ts1 = zscore(rand(length(timeSeriesToEvaluate(:,1)), 1));
            ts2 = zscore(rand(length(timeSeriesToEvaluate(:,1)), 1));
            collectedVals(i) = (corr(ts1, ts2));
        end
        
        zTransform = (infoMetric_Mag - mean(collectedVals(:)))./std(collectedVals(:));
        infoMetric_Mag = max(0, zTransform); 

    case {'correlationSpearman', 'corrSpearman'}
        direction = 1;
        for k = 1:numComparison
            aa = nA(k);
            bb = nB(k);
            [corrValue] = corr(timeSeriesToEvaluate(:,aa), timeSeriesToEvaluate(:,bb), 'Spearman');
            infoMetric_pValue(k) = (corrValue);
            infoMetric_Mag(k) = (corrValue);
        end

        for i = 1:500
            ts1 = zscore(rand(length(timeSeriesToEvaluate(:,1)), 1));
            ts2 = zscore(rand(length(timeSeriesToEvaluate(:,1)), 1));
            collectedVals(i) = (corr(ts1, ts2, 'Spearman'));
        end

        zTransform = (infoMetric_Mag - mean(collectedVals(:)))./std(collectedVals(:));
        infoMetric_Mag = max(0, zTransform);
    case {'crossCorr', 'xcorr'}
        direction = 1;
        for k = 1:numComparison
            aa = nA(k);
            bb = nB(k);
            [corrValue] = crosscorr(timeSeriesToEvaluate(:,aa), timeSeriesToEvaluate(:,bb));
            infoMetric_pValue(k) = max((corrValue));
            infoMetric_Mag(k) = max((corrValue));
        end
        
        for i = 1:500
            ts1 = zscore(randn(length(timeSeriesToEvaluate(:,1)), 1));
            ts2 = zscore(randn(length(timeSeriesToEvaluate(:,1)), 1));
            [corrValueS, ~] = crosscorr(ts1, ts2);

            collectedVals(i) = max(corrValueS);
        end
        
        zTransform = (infoMetric_Mag - mean(collectedVals(:)))./std(collectedVals(:));
        infoMetric_Mag = max(0, zTransform); 
         

    case {'cheb', 'l_Inf'}
        %direction = -1 % the greater this number the less the coordination
        for k = 1:numComparison
            aa = nA(k);
            bb = nB(k);
            infoMetric_Mag(k) = norm(zscore(timeSeriesToEvaluate(:,aa)) - zscore(timeSeriesToEvaluate(:,bb)), 'inf');

        end
%         
        for i = 1:500
            ts1 = zscore(rand(length(timeSeriesToEvaluate(:,1)), 1));
            ts2 = zscore(rand(length(timeSeriesToEvaluate(:,1)), 1));
            collectedVals(i) = norm(ts1- ts2, 'inf');
        end
        
        zTransform = (infoMetric_Mag - mean(collectedVals(:)))./std(collectedVals(:));
        infoMetric_Mag = max(0, -zTransform);    


    
        
end
        




