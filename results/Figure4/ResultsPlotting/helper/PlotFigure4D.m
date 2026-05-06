%% Edge Analysis: Computation 
% takes at least 30 minutes to complete. 

mdMovieSets_Label = mdMovieSets
counter = 1;
for setVal = 1:length(mdMovieSets_Label)
    setVal
    for index = 1:length(mdMovieSets_Label{setVal})
        index
        mdsWorking = mdMovieSets_Label{setVal}{index};
        % mdsScores = mdMovieScoreSets{setVal}{index};
        numTimePoints = [];
        if max(mdsWorking(:) > 2)
        for mdID = 2:max(mdsWorking(:))
            framesOfInterest = find(squeeze(sum(mdsWorking == mdID, 1:2)));


            [distanceSet, curvatureSet, protScore] = arrayfun(@(x) FindDistanceFromEdge(mdsWorking(:,:,x), mdID), framesOfInterest);
            microdomainEdgeScore(mdID) = median(distanceSet(:));
            microdomainCurvatureLabel(mdID) = median(curvatureSet(:));
        end
        microdomainsEdgeSet{counter} = microdomainEdgeScore;
        microdomainsCurvatureSet{counter} = microdomainCurvatureLabel;
        microdomainsMedianValue(counter) = median(microdomainEdgeScore(:));
        edgeValsLabels(counter) = setVal;
        counter = counter+1;
        clear microdomainEdgeScore microdomainCurvatureLabel
    end
    end
end

%% Edge Analysis: Plot 1
f  = figure()
f.Position =   [355   351   406   250];

boxchart(edgeValsLabels, microdomainsMedianValue, 'MarkerStyle', 'none')

hold on
swarmchart(edgeValsLabels,  microdomainsMedianValue, dotSize, 'black', 'filled', 'XJitter', 'randn', 'XJitterWidth', .5)
ylabel('Median Distance of Microdomains from Cell Edge')
xlabel('Protein')
xticks(1:length(allLabels))
xticklabels(allLabels)
set(gcf, 'Color', 'white')


for c = 1:length(microdomainsEdgeSet)
    percentAtEdge(c) = sum(microdomainsEdgeSet{c}<pixelCutoff, 'all')./sum(microdomainsEdgeSet{c}>-1, 'all');
end

%% Plot Edge Microdomain Occupancy
f  = figure()
%f.Position =   [355   351   406   250];

colorsAllRand = rand(8,3)
%lSelect = allLabels

statsTemp = percentAtEdge;
for k= 4:8
    boxchart(k * ones(1, sum((edgeValsLabels == k))), 100.* statsTemp(edgeValsLabels == k), 'BoxFaceColor', colorsAllRand(k,:), 'MarkerStyle', 'none')
    hold on
end

%boxchart(edgeValsLabels(edgeValsLabels>3), 100 .* percentAtEdge(edgeValsLabels>3), 'MarkerStyle', 'none')
hold on
swarmchart(edgeValsLabels(edgeValsLabels>3),  100 .* percentAtEdge(edgeValsLabels>3), dotSize, 'black', 'filled', 'XJitter', 'randn', 'XJitterWidth', .5)
xticks(4:8)
ylabel('Percent of Edge Microdomains', 'FontSize', 7, 'FontName', 'Arial')
%xticklabels({'', ' Asef in Cdc42/Asef', '', 'Cdc42 in Cdc42/Asef',  '', 'Asef in Rac/Asef', '',  'Rac in Rac/Asef',})
xticklabels({'Asef', 'Cdc42', 'Rac', 'RhoA', 'Vav2'}')
set(gcf, 'Color', 'white')


pValInfoOverlap = 5 .* ones(length(allLabels))
for i = 4:(length(allLabels) -1)
    for j = i:length(allLabels)
        [~, pValInfoOverlap(i,j)] = ttest2(percentAtEdge(edgeValsLabels==i), percentAtEdge(edgeValsLabels ==j))
    end
end
ax = gca; 
ax.XAxis.FontSize = 7; ax.YAxis.FontSize = 7;

[ind] = find(pValInfoOverlap < .05);
valsPass = pValInfoOverlap(ind);

[groupsX, groupsY] = find(pValInfoOverlap < .05)
groups = [groupsX, groupsY];


groupsSetOverlap = num2cell(groups,2);
valsSetOverlap = valsPass

H=sigstar(groupsSetOverlap, valsSetOverlap)
f.Position = [460 159 318 181]
exportgraphics(f ,append(savePath,'/', 'panelD.pdf'),'Resolution',600)

