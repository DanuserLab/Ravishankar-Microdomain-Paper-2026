

%% Single Channel Statistics Figure: Donor + GTPase Collapsing
selectedStatistics = {mdCounts, 100 .* mdMicrodomainCoverage, mdMeanSize .* pixelToSqMicron, mdMeanLifetimes .* samplingInterval/60, mdInfoMean};
selectedLabel = {'Number of MD', '% Area Occupancy','Mean MD Size (µm^2)', 'Mean MD Lifetime (Minutes)', 'Mean MD Score'};

labelsCellFullCollapsed = labelsCell;
labelsCellFullCollapsed(labelsCell <= 3) = 1 %all donors go first.
labelsCellFullCollapsed(labelsCell >= 5 & labelsCell < 8) = 2; %gtpases
labelsCellFullCollapsed(labelsCell ==4) = 3; %asef.
labelsCellFullCollapsed(labelsCell == 8) = 4;

numGroupsFC = 4 %donor, gtpases, asef, vav.

for a = 1:length(selectedStatistics)
    pValInfo = 100 .* ones(numGroupsAll-3, numGroupAll-3);

    for i = 2:numGroupsFC
        for j = i:numGroupsFC
            statsTemp = selectedStatistics{a};
            [~, pValInfo(i,j)] = ttest2(statsTemp(labelsCellFullCollapsed ==i), statsTemp(labelsCellFullCollapsed==j));
        end
    end

    [ind] = find(pValInfo < .05);
    valsPass = pValInfo(ind);

    [groupsX, groupsY] = find(pValInfo < .05)
    groups = [groupsX, groupsY];

    groupsSet{a} = num2cell(groups,2);
    valsSet{a} = valsPass
end

%Panel Plot
combinedStats = figure()
tiledlayout(2,2, 'TileSpacing', 'loose')
%colors = rand(4, 3);
colorsSave = [  0.7519    0.6712    0.3908
    0.2287    0.7152    0.8161
    0.0642    0.6421    0.3174
    0.7673    0.4190    0.8145]

for i = 1:2
    nexttile()
    statsTemp = selectedStatistics{i};
    
    for k=1:4
        boxchart(k * ones(1, sum((labelsCellFullCollapsed == k))), statsTemp(labelsCellFullCollapsed == k), 'BoxFaceColor', colorsSave(k,:), 'MarkerStyle', 'none')
        hold on
    end


    hold on
    swarmchart(labelsCellFullCollapsed, statsTemp, dotSize, 'black', 'filled', 'XJitter', 'randn', 'XJitterWidth', .5)
    ylabel(selectedLabel{i}, 'FontSize', 7)
    %title(selectedLabel{i}, 'FontSize', 14)
    xticks(1:4)

    xticklabels({'Donor', 'GTPases', 'Asef', 'Vav2'})
    ax = gca; ax.XAxis.FontSize = 7;

    H=sigstar(groupsSet{i},[valsSet{i}]);

end

for i = [5,4]
    nexttile()
    statsTemp = selectedStatistics{i};
    %boxchart(labelsCellFullCollapsed(labelsCellFullCollapsed > 1), statsTemp(labelsCellFullCollapsed >1), 'MarkerStyle', 'none')

    for k= 2:4
        boxchart(k * ones(1, sum((labelsCellFullCollapsed == k))), statsTemp(labelsCellFullCollapsed == k), 'BoxFaceColor', colorsSave(k,:), 'MarkerStyle', 'none')
        hold on
    end


    hold on
    swarmchart(labelsCellFullCollapsed(labelsCellFullCollapsed >1), statsTemp(labelsCellFullCollapsed>1), dotSize, 'black', 'filled', 'XJitter', 'randn', 'XJitterWidth', .5)
    ylabel(selectedLabel{i}, 'FontSize', 7)
    %title(selectedLabel{i}, 'FontSize', 14)
    xticks(2:4)

    xticklabels({'GTPases', 'Asef', 'Vav2'})
    ax = gca; ax.XAxis.FontSize = 7;

    H=sigstar(groupsSet{i},[valsSet{i}]);

end


set(combinedStats, 'color', 'w')
set(gcf,'Color','white')
set(gcf, 'Units', 'points')
set(gcf, 'Position', [319.6800 79.2000 205.9200 211.6800])


exportgraphics(combinedStats,append(savePath,'/', 'figureC.pdf'),'Resolution',600)
