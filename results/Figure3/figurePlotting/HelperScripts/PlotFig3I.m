myFontSizeC = 6;
fChangePts = figure()

tiledlayout(5,2, 'TileSpacing', 'Compact')
for ii = 1:length(mdIndicesForRefinePlot)
    nexttile()
    [myPts] = findchangepts( movieSets_RefinedWithConfidence{cellIndex,1,sC,sS }{mdIndicesForRefinePlot(ii),3}, 'Statistic' ,'mean', 'MaxNumChanges', 2, 'MinDistance', 15);

% 
%  iptTemp = [1; myPts; length(movieSets_RefinedWithConfidence{cellIndex, 1,2,2}{ii,3})];
   %      [~, maxStretch] = max(diff(iptTemp));
   offset = min(movieSets_RefinedWithConfidence{cellIndex,1,sC, sS}{mdIndicesForRefinePlot(ii),4});
    %collectRange(ii) = range(myPts);
    plot(movieSets_RefinedWithConfidence{cellIndex,1,sC, sS}{mdIndicesForRefinePlot(ii),4}, movieSets_RefinedWithConfidence{cellIndex,1,sC, sS}{mdIndicesForRefinePlot(ii),3}, 'LineWidth', 2)
    if length(myPts) >0 
    xline(myPts(1)+offset, 'LineWidth', 2)
    if length(myPts)== 2
    xline(myPts(2) + offset, 'LineWidth', 2)
    end
    end
    xlabel('Frame', 'FontName', 'Arial','FontWeight','Normal', 'FontSize', myFontSizeC)
    %if ii == 1
    ylabel('Coordination',  'FontSize', myFontSizeC, 'FontName', 'Arial', 'FontWeight', 'Normal')
    %end
    title (append('Detected MD #', string(ii)), 'FontSize', myFontSizeC, 'FontWeight', 'Normal', 'FontName', 'Arial')
    
    %allPts = [1, myPts(1), 181]
    allPt = [1; myPts+offset; size(movieSets_RefinedWithConfidence{1,1,1,1}{1,1},3)];
    [~, anchor] = max(diff([1; myPts+offset; 181]))


    patch([allPt(anchor) allPt(anchor+1) allPt(anchor+1) allPt(anchor)], [min(ylim) min(ylim) max(ylim)*[1 1]], [0 0 1], 'FaceAlpha', .05, 'EdgeColor', 'none')

end

set(fChangePts,'Color','w');
set(fChangePts, 'Units', 'Points')
fChangePts.Position = [1,1, 200, 90];
fChangePts.Postiion = [1,1, 150, 250]

exportgraphics(fChangePts,append(savePath,'/', 'Fig3I.pdf'),'Resolution',600)