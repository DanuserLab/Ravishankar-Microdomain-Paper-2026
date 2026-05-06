statsTemp = cellfun(@(x) x(:,1), jaccardVals_All, 'UniformOutput', false);
jacActual = cellfun(@(x) median(cell2mat(x)), statsTemp);

myVals = shuffledMovieSet;

f = figure()
%f.Position = [311   100   857   220];
t = tiledlayout(1,5)
for i = 1:5
    nexttile()
   % hist(median(jaccardTest,1), 5)
    shuffleValuesToPlot = squeeze(median(myVals(i,1:numCells_Pair(i),:), 'omitNan'))'
    histogram(shuffleValuesToPlot, 10, 'FaceColor', '[.9, .9, .9]', 'FaceAlpha', 1, 'BinWidth', .02)
    %h.FaceColor = 'black'
    title(overlapPairs{i}, 'FontWeight', 'Normal', 'FontSize', myFontSize, 'FontName', 'Arial')
    hold on
    xline(jacActual(i), '--b', append('Observed Jaccard'), 'FontSize', 6, 'FontName', 'Arial', 'LineWidth', 2)

    xlim([.0 .3])

end    
xlabel(t, append('Jaccard'), 'FontSize', myFontSize, 'FontName', 'Arial')
ylabel(t,'Count', 'FontSize', myFontSize, 'FontName', 'Arial')
set(f, 'Color', 'White')
f.Units = 'points'
f.Position = [136   171 400 113.76]

%f.Position

exportgraphics(f ,append(savePath,'/', 'tileE.pdf'),'Resolution',600)

