%% testing if early stopping helps :)
savePath = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_March/PlotsForFigure/Figure3_28'
mkdir(savePath)
runsToLoad = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_March/3_28/dtwSimNoEarlyStopping'
cd(runsToLoad)
listing = dir('*_APStats*')

apValuesCollect = {};

numTimeIntervals  = 4
numBandwidthLevels = 3;
numSamples = 18;
numSubSamples = 3;
numParts = 6;
%load in the a

% %should really automate this :)
% bandwidthLevels = [repmat(1, [1, numTimeIntervals * numSamples]), repmat(2, [1, numTimeIntervals * numSamples]), repmat(3, [1, numTimeIntervals * numSamples])];
% timeIntervalsLevels = repmat([repmat(1, [numSamples,1]); repmat(2, [numSamples,1]); repmat(3, [numSamples,1]); repmat(4, [numSamples,1])], [numBandwidthLevels,1]);
% sampleLevels = [repmat((1:numSamples), [1,numTimeIntervals]), repmat((1:numSamples), [1,numTimeIntervals]), repmat((1:numSamples), [1,numTimeIntervals])];


metricLevels = repmat([repmat(1, [1, numTimeIntervals * numBandwidthLevels]), repmat(2, [1, numTimeIntervals * numBandwidthLevels]), repmat(3, [1, numTimeIntervals * numBandwidthLevels])], [1, numParts]);
timeIntervalLevels = repmat([(repmat(1, [1, numSubSamples])), repmat(2, [1, numSubSamples]), repmat(3, [1, numSubSamples]), repmat(4, [1, numSubSamples])], [1,numBandwidthLevels * numParts]);
%timeIntervalsLevels = repmat([repmat(1, [numSamples,1]); repmat(2, [numSamples,1]); repmat(3, [numSamples,1]); repmat(4, [numSamples,1])], [numBandwidthLevels,1]);
sampleLevels = [repmat(repmat((1:3), [1,4]), [1,3]), repmat(repmat((4:6), [1,4]), [1,3]), repmat(repmat((7:9), [1,4]), [1,3]), repmat(repmat((10:12), [1,4]), [1,3]), repmat(repmat((13:15), [1,4]), [1,3]), repmat(repmat((16:18), [1,4]), [1,3])]


iouCutoffRange = [.5:.05:.95]
cutoffRanges = [.8, 1, 1.2];

lengthRange = [0, .1, .2];
timeRange = [2, 3, 4, 5]; %50, 90, 175];
numSamples = 18;
estimationValuesAP = [0:.1:1]
r=1;
selectedCutoff = 1;
mode = 5; % switch between 1 and 5...

minMDLength = 10000;


for kk = 1:length(listing)
    kk


    apValuesTemp = (load(listing(kk).name));

    apValuesCollect = cat(1, apValuesCollect, apValuesTemp.apValuesCollect);

end

apValuesCollect = cat(1, apValuesCollect{:});


ap50 = apValuesCollect(:,:,1,1);
ap50_5_95 = mean(apValuesCollect, 3);
ap75 = apValuesCollect(:,:,6);

% plot the data of interest
%selectedCutoff = 3;

lengthRange = [11, 25, 51, 101];

%selectedCutoffChoice
tiledlayout(1,3)

for selectedCutoff = 1:3
    myFig = figure()

    toPlot = ap50(:,selectedCutoff);

    for ii = 1:length(toPlot)
        i2 = metricLevels(ii);
        i1 = timeIntervalLevels(ii);
        i3 = sampleLevels(ii);
        f1ScoreReshape(i1, i2,i3) = toPlot(ii);
    end


    %cutoffRanges = [3]
    legendLabels = {};
    metricLabel = {'Corr' ,'DTW', 'DTW: No Refinement'};
    %f1 = figure()
    %nexttile()
    count = 1;
    for n2 = 2:3

        myMean = mean(f1ScoreReshape(:,n2,:),3);
        myStd = std(f1ScoreReshape(:,n2,:), 0, 3);
        errorbar(lengthRange, myMean, myStd/sqrt(size(f1ScoreReshape,3)), myStd/sqrt(size(f1ScoreReshape,3)), 'LineWidth', 2);

        hold on
        xlabel('Microdomain Duration')
        % ylabel(append ('AP_{50:5:95, Cutoff 3}'))
        ylabel('AP_{50}')

        legendLabels{count} = metricLabel{n2};
        count = count + 1;
        %title
        %title(append('Treshold_', string(threshChop)), 'Interpreter', 'None')

    end
    legend(legendLabels, 'Interpreter', 'none', 'Location', 'east')
    set(myFig,'Color','w');
    %title(append('Cutoff Range', string(cutoffRanges(selectedCutoff))))
    myFig.Position = [100, 100, 360, 258];
    %exportgraphics(myFig,append(savePath,'/', 'selectCutoff' , string(selectedCutoff), 'AP_EarlyStopping.pdf'),'Resolution',600)

end

selectedCutoffChoice =2
myFig = figure()
tiledlayout(1,3)

for selectedCutoff = 1:3
    toPlot = ap50(:,selectedCutoff);
    toPlot = cat(1, ap50(1:20,2), ap50(21:40,1), ap50(41:end,2))
    for ii = 1:length(toPlot)
        i2 = bandwidthLevels(ii);
        i1 = timeIntervalsLevels(ii);
        i3 = sampleLevels(ii);
        f1ScoreReshape(i1, i2,i3) = toPlot(ii);
    end


    %cutoffRanges = [3]
    legendLabels = {};
    metricLabel = {'Correlation', 'DTW', 'DTW-Early Stopping'}
    %f1 = figure()
    nexttile()
    count = 1;
    for n2 = 2:3

        myMean = mean(f1ScoreReshape(:,n2,:),3);
        myStd = std(f1ScoreReshape(:,n2,:), 0, 3);
        errorbar(lengthRange, myMean, myStd/sqrt(numSamples), myStd/sqrt(numSamples), 'LineWidth', 2)

        hold on
        xlabel('MD Radius')
        % ylabel(append ('AP_{50:5:95, Cutoff 3}'))
        ylabel('AP_{75}')

        legendLabels{count} = metricLabel{n2};
        count = count + 1;
        %title
        %title(append('Treshold_', string(threshChop)), 'Interpreter', 'None')

    end
    legend(legendLabels, 'Interpreter', 'none', 'Location', 'eastoutside')
    set(myFig,'Color','w');

    %title(append('Hidden Microdomain Simulation'))
    %set(f1,'Color','w');
end



tiledlayout(4,3)
%cellSelect = 1;
for cellSelect = 1:16
    nexttile()
    hist(sizeCollectAfter_All{cellSelect,2,1}{1})
    title(append('sizeLevel', string(timeIntervalsLevels(cellSelect))))
    sgtitle(append('Cell', string(cellSelect), 'New pruning'))

end



tiledlayout(4,4)
cellSelect = 1;
for tt = 1:3
    nexttile()
    hist(sizeCollectAfter_All{cellSelect,2,tt}{1})
    sgtitle(append('Cell', string(cellSelect), 'New pruning'))

end

cellInterest= 12;
tiledlayout(3,3)
%threshChop = 20;
for ii = 1:9
    nexttile()
    %subplot(3,3,ii)
    [ipt] = findchangepts(mdsWithConfidenceCollect{cellInterest,c}{ii,3}, 'Statistic', 'mean', 'MaxNumChanges', 2, 'MinDistance', 15)
    plot(mdsWithConfidenceCollect{cellInterest,c}{ii,3})
    for jj = 1:length(ipt)
    xline(ipt(jj))

    end
end



%% Looking at performance by movie...


tiledlayout(3,1)
nexttile()

plot(squeeze(mean(f1ScoreReshape, 1:2)))
nexttile()
hist(squeeze(mean(f1ScoreReshape, 1:2)), 20)
title('Histogram of Mean Scores by Movie')

nexttile()

hist(squeeze(max(f1ScoreReshape, [], 1:2)), 20)
title('Histogram of Max Scores by Movie')
set(gcf, 'Color', 'White')








