%% Single Channel Stats - Paired
dotSize = 5;
yLabelSize = 7;
xLabelSize = 7;
axisSize = 7;
combinedStats = figure()
t=tiledlayout(1,5)
selectedStatistics = {intensityRunningCollect};

selectedLabel = {'Signal Intenisty'};

% Find Pruning 
 statsMDNumber = selectedStatistics{1};
    statsForFilter = cellfun(@(x) mean(x(1:30), 'omitnan'), statsMDNumber);
   count = 1;
    statsRatio= [];
    labelsRatio = [];
    for ll = [1,3]
        statRatioToAdd = statsForFilter(labelsCell == ll+1)./statsForFilter(labelsCell == ll);
        statsRatio = [statsRatio,  statRatioToAdd];
        labelsRatio = [labelsRatio, repmat(count, [1, length(statRatioToAdd)])];
        count = count + 1;
    end
%toKeep = (statsRatio<500) .* (statsRatio > -1);
toKeep = statsRatio < 1000000;
% 6 is the weird outlier 

for i = 1
    nexttile()
    statsTemp = selectedStatistics{i};
    statsTemp = cellfun(@(x) mean(x(1:29), 'omitnan'), statsTemp);

    %statsTemp = [cellfun(@(x) mean(x(1:31), 'omitnan'), statsTemp), cellfun(@(x) mean(x(31:60), 'omitnan'), statsTemp)];
    %labelsCellU = [labelsCell, (labelsCell + 3)];
    count = 1;
    statsRatio= [];
    labelsRatio = [];
    for ll = [1,3]
        statRatioToAdd = statsTemp(labelsCell == ll+1)./statsTemp(labelsCell == ll);
        statsRatio = [statsRatio,  statRatioToAdd];
        labelsRatio = [labelsRatio, repmat(count, [1, length(statRatioToAdd)])];
        count = count + 1;
    end

    pValInfo = ones(2,2);
    for ii = 1:2
            [~, pValInfo(ii,ii)] = ttest(statsRatio(labelsRatio==ii)-1);
    end

    [ind] = find(pValInfo < .05);
    valsPass = pValInfo(ind);

    [groupsX, groupsY] = find(pValInfo < .05)
    groups = [groupsX, groupsY];

    groupsSet{i} = num2cell(groups,2);
    valsSet{i} = valsPass

    %prune outliers. -- currently nothing is pruned...
    labelsRatioU = labelsRatio(find(toKeep));
    statsRatioU = statsRatio(find(toKeep));

    for k=1:2
        boxchart(k * ones(1, sum((labelsRatioU == k))), statsRatioU(labelsRatioU == k), 'BoxFaceColor', colorSave(k,:), 'MarkerStyle', 'none', 'BoxWidth', .6)
        hold on
    end

    hold on
    swarmchart(labelsRatioU, statsRatioU, dotSize, 'black', 'filled', 'XJitter', 'randn', 'XJitterWidth', .5)
    ylabel(append('Ratio: ', selectedLabel{i}), 'FontSize', 8)
    %title(selectedLabel{i}, 'FontSize', 14)
    xticks(1:2)
    xticklabels({'Control', 'Optogenetic'})
    H=sigstar(groupsSet{i},[valsSet{i}]);

    statsRatioHolder{i} = statsRatio;
end

clear groupSet valSet
statToPlot = [controlOverlap, TrioOverlap];
labelToPlot = ([repmat(1, [length(controlOverlap), 1]); repmat(2, [length(TrioOverlap), 1])]);
%boxchart( [repmat(1, [length(controlOverlap), 1]); repmat(2, [length(TrioOverlap), 1])], [controlOverlap, TrioOverlap] ,'MarkerStyle', 'none')
[~, pValue] = ttest2(controlOverlap, TrioOverlap)
if pValue < .05
    groupSet{1} = [1,2];
    valSet{1} = pValue;
end
nexttile()

for k=1:2
    boxchart(k * ones(1, sum((labelToPlot == k))), statToPlot(labelToPlot  == k), 'BoxFaceColor', colorSave(k,:), 'MarkerStyle', 'none', 'BoxWidth', .6)
    hold on
end

hold on
swarmchart([repmat(1, [length(controlOverlap), 1]); repmat(2, [length(TrioOverlap), 1])],[controlOverlap, TrioOverlap], dotSize, 'black', 'filled', 'XJitter', 'randn', 'XJitterWidth', .5)
ylabel(append('Before/During Jaccard'), 'FontSize', yLabelSize)
%ylabel(append('Before/During Jaccard of Frames:', string(rangeLabels)), 'FontSize', yLabelSize)
%title(append('Jaccard Of Before After Frames) 'FontSize', 10)
xticks(1:2)
%ylim([0 .5])
H=sigstar(groupSet{1},valSet{1});
xticklabels({'Control', 'Optogenetic'})

ax = gca;
ax.XAxis.FontSize = axisSize

set(gcf,'Color','white')
%set(gcf, 'Position', get(0, 'Screensize'));

libraryName = {'Control', 'Trio', 'Vav'}
for ii = 1:2
    for j = 1:size(movieSetsCat{ii},1)
        myMovie = catpad(2, catpad(1, movieSetsCat{ii}{j,1}, rollingInfoCat{ii}{j,1}), catpad(1, movieSetsCat{ii}{j,2}, rollingInfoCat{ii}{j,2}));
        %saveastiff(uint16(myMovie), append(libraryName{ii}, 'Cell', string(j), '.tif'))
    end
end

for ii = 1:2
    for j = 1:size(movieSetsCat{ii},1)
        wMovie1 = movieSetsCat{ii}{j,1};
        wMovie2 = movieSetsCat{ii}{j,2};

        size1 = max(size(wMovie1,1), size(wMovie2,1));
        size2 = max(size(wMovie1,2), size(wMovie2,2));

    end
end

selectedStatistics = {mdNumberRunningCollect, mdAreaPercentRunningCollect, mdScoreMeanRunningCollect};

%selectedStatistics = {mdNumberRunningCollect, mdAreaPercentRunningCollect, mdScoreTotal};
selectedLabel = {'MD Number', 'MD Area', 'MD Score'};

% Find Pruning 
 statsMDNumber = selectedStatistics{1};
    statsForFilter = cellfun(@(x) mean(x(1:30), 'omitnan'), statsMDNumber);
   count = 1;
    statsRatio= [];
    labelsRatio = [];
    for ll = [1,3]
        statRatioToAdd = statsForFilter(labelsCell == ll+1)./statsForFilter(labelsCell == ll);
        statsRatio = [statsRatio,  statRatioToAdd];
        labelsRatio = [labelsRatio, repmat(count, [1, length(statRatioToAdd)])];
        count = count + 1;
    end

for i = 1:3
    nexttile()
    statsTemp = selectedStatistics{i};
    statsTemp = cellfun(@(x) mean(x(1:29), 'omitnan'), statsTemp);

    count = 1;
    statsRatio= [];
    labelsRatio = [];
    for ll = [1,3]
        statRatioToAdd = statsTemp(labelsCell == ll+1)./statsTemp(labelsCell == ll);
        statsRatio = [statsRatio,  statRatioToAdd];
        labelsRatio = [labelsRatio, repmat(count, [1, length(statRatioToAdd)])];
        count = count + 1;
    end

    pValInfo = ones(2,2);
    for ii = 1:2
            [~, pValInfo(ii,ii)] = ttest(statsRatio(labelsRatio==ii)-1);
    end

    [ind] = find(pValInfo < .05);
    valsPass = pValInfo(ind);

    [groupsX, groupsY] = find(pValInfo < .05)
    groups = [groupsX, groupsY];

    groupsSet{i} = num2cell(groups,2);
    valsSet{i} = valsPass

    %prune outliers. -- currently nothing is pruned...
    labelsRatioU = labelsRatio(find(toKeep));
    statsRatioU = statsRatio(find(toKeep));

    for k=1:2
        boxchart(k * ones(1, sum((labelsRatioU == k))), statsRatioU(labelsRatioU == k), 'BoxFaceColor', colorSave(k,:), 'MarkerStyle', 'none', 'BoxWidth', .6)
        hold on
    end

    hold on
    swarmchart(labelsRatioU, statsRatioU, dotSize, 'black', 'filled', 'XJitter', 'randn', 'XJitterWidth', .5)
    ylabel(append('Ratio: ', selectedLabel{i}), 'FontSize', yLabelSize)
    %title(selectedLabel{i}, 'FontSize', 14)
    xticks(1:2)
    xticklabels({'Control', 'Optogenetic'})
    ax = gca;
    ax.XAxis.FontSize = axisSize

    H=sigstar(groupsSet{i},[valsSet{i}]);

    statsRatioHolder{i} = statsRatio;
end

set(gcf,'Color','white')
set(gcf, 'Units', 'points')
set(gcf, 'Position', [231.1200 16.5600 509.0400 125.2800])


exportgraphics(combinedStats, append(saveFolder, 'pairedStats.pdf'), 'Resolution', 600)