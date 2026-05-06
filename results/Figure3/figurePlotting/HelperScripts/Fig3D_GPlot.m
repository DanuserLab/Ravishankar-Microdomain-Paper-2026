% Figure 3D

f3_D =figure()

%f1_Cutoff =figure()
t= tiledlayout(3,4, 'TileSpacing', 'Compact', 'Padding', 'Compact')

for i = [1:3] %:selectedFrameRange
    selectedFrame = selectedFrameRange(i);

    nexttile()
    infoMovieFrame = rollingNormMovieCollect_real{cellIndex,5,1}(:,:,selectedFrame);
    imshow(infoMovieFrame, [0, 6], 'Colormap', inferno)
    if i == 1
    title('Coordination Movie', 'FontSize', myFontSize, 'FontWeight', 'Normal', 'FontName', 'Arial')
    end
    ylabel(append('Frame', string(selectedFrameRange(i))),'FontSize', myFontSize, 'FontWeight', 'Normal', 'FontName', 'Arial')
    if i==3
    hcb=colorbar('southoutside')
    hcbT = ylabel(hcb, 'Coordination Value');
    set(hcbT,'Rotation',0);
    end

    nexttile()
    segmentedFrame_prePrune = segmentedMovieNoCutoff{cellIndex,5,1,1}(:,:,selectedFrame)
    imshow(segmentedFrame_prePrune .* (segmentedFrame_prePrune >1) + (edge(fretFrame>0)), [0, 6], 'Colormap', infernoMod)
    if i == 1
    title(['Segmented Movie' newline, 'Before Pruning'], 'FontSize', myFontSize, 'Fontweight', 'Normal', 'FontName', 'Arial')
    end
    if i == 3
    hcb=colorbar('southoutside');
    hcbT = ylabel(hcb, 'Score', 'FontSize', myFontSize, 'Fontweight', 'Normal', 'FontName', 'Arial' );
    set(hcbT,'Rotation',0);

    end
    nexttile()
    %show microdomains scores and their distributions...
    allVals = find(cell2mat(mdTableNoCutoff{cellIndex,5, 1, 1}(:,3)) == selectedFrame);
    allScores = cell2mat(mdTableNoCutoff{cellIndex, 5, 1, 1}(allVals, 1));

    %scatter(1:length(allScores), sort(allScores, 'ascend'), 20, 'filled', 'MarkerFaceColor', colors')
    scatter(1:length(allScores), sort(allScores, 'ascend'), 20,sort(allScores, 'ascend') ,'filled')
    colormap(infernoMod)

    xlabel('Rank', 'FontSize', myFontSize, 'Fontweight', 'Normal', 'FontName', 'Arial')
    ylim([0 5])
    ylabel('Score', 'FontSize', myFontSize, 'Fontweight', 'Normal', 'FontName', 'Arial')
    yline(1, '--r')
    if i ==1
        title('Score Distribution', 'FontSize', myFontSize, 'FontWeight', 'Normal', 'FontName', 'Arial')
    end

    %segmented movie - after pruning

    nexttile()
    segmentedFrame_postPrune = segmentedMovie_Cutoff{cellIndex, 5, 1, sC}(:,:,selectedFrame);
    imshow(segmentedFrame_postPrune + edge(fretFrame>0), [0 6], 'Colormap', infernoMod)
    if i == 1
    title(['Segmented Movie', newline,  'After Pruning'], 'FontSize', myFontSize, 'FontWeight', 'Normal', 'FontName', 'Arial')
    end
    %colormap(infernoMod)
    if i == 3
    hcb=colorbar('southoutside');
    hcbT = ylabel(hcb, 'Score');
    set(hcbT,'Rotation',0);
    end
end

set(f3_D,'Color','w');
set(f3_D, 'Units', 'Points')
f3_D.Position = [1,1, sizePanelD(1), sizePanelD(2)];

set(gcf,'Color','w');
exportgraphics(f3_D,append(savePath,'/', 'Figure3D_G.pdf'),'Resolution',600)
