
clear groupSet valSet
statToPlot = [controlOverlap, TrioOverlap];
labelToPlot = ([repmat(1, [length(controlOverlap), 1]); repmat(2, [length(TrioOverlap), 1])]);
[~, pValue] = ttest2(controlOverlap, TrioOverlap)
if pValue < .05
    groupSet{1} = [1,2];
    valSet{1} = pValue;
end

for k=1:2
    boxchart(k * ones(1, sum((labelToPlot == k))), statToPlot(labelToPlot  == k), 'BoxFaceColor', colorSave(k,:), 'MarkerStyle', 'none')
    hold on
end

hold on
swarmchart([repmat(1, [length(controlOverlap), 1]); repmat(2, [length(TrioOverlap), 1])],[controlOverlap, TrioOverlap], dotSize, 'black', 'filled', 'XJitter', 'randn', 'XJitterWidth', .5)
ylabel(append('Before/During Jaccard of Frames:', string(rangeLabels)), 'FontSize', 10)
%title(append('Jaccard Of Before After Frames) 'FontSize', 10)
xticks(1:2)
%ylim([0 .5])
H=sigstar(groupSet{1},valSet{1});

xticklabels({'Control',  'Trio'})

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

%% Save Overlaps

exportgraphics(gca, append(saveFolder, 'boxplotOverlap.pdf'), 'Resolution', 600)
