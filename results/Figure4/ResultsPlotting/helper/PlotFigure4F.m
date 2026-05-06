
%% Overlap Computation and analysis..
collectedSetsOverlap = {mdMoviesAll{3:4}, mdMoviesAll{5:6}, mdMoviesAll{9:10}, mdMoviesAll{11:12}, mdMoviesAll{13:14}}
labelsOverlapPlot = [];
counter = 0;
jaccardVals_All = {};

for i = 1:2:(numGroupPairs * 2)
    i
    counter =  counter + 1;
    set1 = collectedSetsOverlap{i}(:,1,1, sensitivitySelection);
    set2 = collectedSetsOverlap{i+1}(:,1,1, sensitivitySelection);
    jaccardVals = [];
    for c = 1:length(set1)
        movie1 = set1{c};
        movie2 = set2{c};

        movie1T = movie1(1:min(size(movie1, 1), size(movie2, 1)), 1:min(size(movie1,2), size(movie2,2)), :);
        movie2T = movie2(1:min(size(movie1, 1), size(movie2,1)), 1:min(size(movie1,2), size(movie2,2)), :);

        %jaccardVals(c) = jaccard(movie1T>1, movie2T>1);

        jaccardVals{c,1} = jaccard(movie1T>1, movie2T>1);
        for eSelect = 1:length(edgeDilationLevels)
        [edgePruned1, eMovie1] = MakeEdgeMovie(movie1T, edgeDilationLevels(eSelect));
        [edgePruned2, eMovie2] = MakeEdgeMovie(movie2T, edgeDilationLevels(eSelect));

        jaccardVals{c,1+eSelect} = jaccard(edgePruned1>0, edgePruned2>0);
        end
        

    end
    labelsOverlapPlot = [labelsOverlapPlot; repmat(counter, [size(jaccardVals,1) 1])];
    jaccardVals_All{counter} = jaccardVals;
    jaccardVals = {};
 
end

% plotting overlap

f = figure()
%f.Position = [   355   180   495   421];
toPlot = tiledlayout(3,1, 'TileSpacing', 'Loose')

for kk = 1:3

    pValInfoOverlap = 5 .* ones(numGroupPairs, numGroupPairs);

    for i = 1:(numGroupPairs - 1)
        for j = i:(numGroupPairs)
            [~, pValInfoOverlap(i,j)] = ttest2(cell2mat(jaccardVals_All{i}(:,kk)), cell2mat(jaccardVals_All{j}(:,kk)));
            %[~, pValInfoOverlap_Full(i,j)] = ttest2(jaccardCollectOverlap_Full{i}, jaccardCollectOverlap_Full{j});

        end
    end


    [ind] = find(pValInfoOverlap < .05);
    valsPass = pValInfoOverlap(ind);

    [groupsX, groupsY] = find(pValInfoOverlap < .05)
    groups = [groupsX, groupsY];

    groupsSetOverlap = num2cell(groups,2);
    valsSetOverlap = valsPass;

    nexttile()

    %% Overlap Plot
    %statsTemp =  cell2mat(jaccardCollectOverlap_Full)
    statsTemp = cellfun(@(x) x(:,kk), jaccardVals_All, 'UniformOutput', false);
    statsTemp = cell2mat(vertcat(statsTemp{:}));
    %boxchart(labelsOverlapPlot', cell2mat(jaccardCollectOverlap), 'MarkerStyle', 'none')
    for k=1:numGroupPairs
        boxchart(k * ones(1, sum((labelsOverlapPlot == k))), statsTemp(labelsOverlapPlot == k), 'BoxFaceColor', colorsAllOverlap(k,:), 'MarkerStyle', 'none')
        hold on
    end

    hold on
    swarmchart(labelsOverlapPlot, statsTemp, dotSize, 'black', 'filled', 'XJitter', 'randn', 'XJitterWidth', .5)

    xticks(1:numGroupPairs)
    ylabel(yLabelSet{kk}, 'FontSize', 7, 'FontName', 'Arial')
    set(gca,'XTickLabel',{'Cdc42/Asef', 'Cdc42/Rac', 'Rac/Asef', 'Rac/Vav2', 'RhoA/Vav2'},'FontName','Arial','Fontsize',6)

    %xticklabels({'Cdc42/Asef', 'Cdc42/Rac', 'Rac/Asef', 'Rac/Vav2', 'RhoA/Vav2'})
    if kk == 3
        xlabel('Combination', 'FontSize', 8, 'FontName', 'Arial')
    end
    set(gcf,'Color','white')
    %set(gcf, 'Position', get(0, 'Screensize'));
    H=sigstar(groupsSetOverlap,valsSetOverlap)

    ax = gca; ax.XAxis.FontSize = 7;


end
  
set(gcf,'Color','white')
set(gcf, 'Position',  [360 112 280 295])
exportgraphics(toPlot,append(savePath,'/', 'panelF.pdf'),'Resolution',600)



%% Visualize the edges...
fEdge = figure()
tiledlayout(3,1)
set1 = collectedSetsOverlap{1}(:,1,1, sensitivitySelection);
myMovie1 = set1{1};
[~, edgeLevel1] = MakeEdgeMovie(myMovie1, edgeDilationLevels(1));
[~, edgeLevel2] = MakeEdgeMovie(myMovie1, edgeDilationLevels(2));
collect = {myMovie1, edgeLevel1, edgeLevel2};

tiledlayout(3,1)
for i =1:3
    nexttile()
    imshow(collect{i}(:,:,45))
end

set(fEdge,'Color','white')
exportgraphics(fEdge,append(savePath,'/', 'edgeVis_figure4F.pdf'),'Resolution',600)









