
%% Single Channel Statistics Figure: No Collapsing

% compute ttests of the stats between groups. 
selectedStatistics = {mdCounts, 100 .* mdMicrodomainCoverage, mdMeanLifetimes .* samplingInterval/60, mdInfoMean};
selectedLabel = {'Number of MD', '% Area Occupancy', 'Mean MD Lifetime (Minutes)', 'Mean MD Score'};

for a = 1:length(selectedStatistics)
    pValInfo = 100 .* ones(numGroupsAll, numGroupAll);

    for i = 4:(numGroupsAll - 1) % start at four as we are skipping the donors. 
        for j = i:numGroupsAll
            statsTemp = selectedStatistics{a};
            [~, pValInfo(i,j)] = ttest2(statsTemp(labelsCell ==i), statsTemp(labelsCell==j));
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
tiledlayout(2,2, 'TileSpacing', 'tight')
for i = 1:length(selectedStatistics)
    nexttile()
    statsTemp = selectedStatistics{i};
    boxchart(labelsCell, statsTemp, 'MarkerStyle', 'none')
    hold on
    swarmchart(labelsCell, statsTemp, dotSize, 'black', 'filled', 'XJitter', 'randn', 'XJitterWidth', .5)
    ylabel(selectedLabel{i}, 'FontSize', 9)
    xticks(1:9)

    xticklabels({'Asef Donor', 'Cdc42 Donor', 'Rac Donor', 'Asef', 'Cdc42', 'Rac', 'RhoA', 'Vav2'})

    H=sigstar(groupsSet{i},[valsSet{i}]);

end

set(combinedStats, 'color', 'w')
set(gcf,'Color','white')
set(gcf, 'Position', get(0, 'Screensize'));



%% Single Channel Statistics Figure: Donor Collapsing
selectedStatistics = {mdCounts, 100 .* mdMicrodomainCoverage, mdMeanLifetimes .* samplingInterval/60, mdInfoMean};
selectedLabel = {'Number of MD', '% Area Occupancy', 'Mean MD Lifetime (Minutes)', 'Mean MD Score'};

labelsCellDonorCollapsed = labelsCell-2;
labelsCellDonorCollapsed(labelsCellDonorCollapsed <= 1) = 1
numGroupsDC = numGroupsAll -3;

for a = 1:length(selectedStatistics)
    pValInfo = 100 .* ones(numGroupsAll-3, numGroupAll-3);

    for i = 2:numGroupsDC
        for j = i:numGroupsDC
            statsTemp = selectedStatistics{a};
            [~, pValInfo(i,j)] = ttest2(statsTemp(labelsCellDonorCollapsed ==i), statsTemp(labelsCellDonorCollapsed==j));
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
tiledlayout(2,2, 'TileSpacing', 'tight')

for i = 1:2 %length(selectedStatistics)
    nexttile()
    statsTemp = selectedStatistics{i};
    boxchart(labelsCellDonorCollapsed, statsTemp, 'MarkerStyle', 'none')
    hold on
    swarmchart(labelsCellDonorCollapsed, statsTemp, dotSize, 'black', 'filled', 'XJitter', 'randn', 'XJitterWidth', .5)
    ylabel(selectedLabel{i}, 'FontSize', 9)
    %title(selectedLabel{i}, 'FontSize', 14)
    xticks(1:6)

    xticklabels({'Donor', 'Asef', 'Cdc42', 'Rac', 'RhoA', 'Vav2'})

    H=sigstar(groupsSet{i},[valsSet{i}]);

end

for i = 3:4 %length(selectedStatistics)
    nexttile()
    statsTemp = selectedStatistics{i};
    boxchart(labelsCellDonorCollapsed(labelsCellDonorCollapsed>1), statsTemp(labelsCellDonorCollapsed>1), 'MarkerStyle', 'none')
    hold on
    swarmchart(labelsCellDonorCollapsed(labelsCellDonorCollapsed>1), statsTemp(labelsCellDonorCollapsed>1), dotSize, 'black', 'filled', 'XJitter', 'randn', 'XJitterWidth', .5)
    ylabel(selectedLabel{i}, 'FontSize', 9)
    %title(selectedLabel{i}, 'FontSize', 14)
    xticks(2:6)

    xticklabels({'Asef', 'Cdc42', 'Rac', 'RhoA', 'Vav2'})

    H=sigstar(groupsSet{i},[valsSet{i}]);

end

set(combinedStats, 'color', 'w')
set(gcf,'Color','white')
set(gcf, 'Position', get(0, 'Screensize'));
exportgraphics(combinedStats,append(savePath,'/', 'allSingleChannel_Supplement.pdf'),'Resolution',600)
