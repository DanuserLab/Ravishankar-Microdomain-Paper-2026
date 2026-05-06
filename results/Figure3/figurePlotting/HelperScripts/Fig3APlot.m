t= tiledlayout(3,2, 'TileSpacing', 'None', 'Padding', 'None')

for i = [1:3]

    selectedFrame = selectedFrameRange(i);
    %starting movie
    %movieSet{1}
    nexttile()
    fretFrame = movieSet{cellIndex}(:,:,selectedFrame);
    imshow(fretFrame, [0, max(fretFrame(:))], 'Colormap', winterMod)
    ylabel(append('Frame', string(selectedFrameRange(i))), 'FontSize', myFontSize, 'FontWeight', 'Normal', 'FontName', 'Arial')
    %colormap(winterMod)
    if i == 3
    hcb=colorbar ('SouthOutside');
    hcbT = ylabel(hcb, 'Intensity', 'FontSize' , myFontSize, 'FontWeight', 'Normal', 'FontName', 'Arial');
    set(hcbT,'Rotation',0);
    end

    if i == 1
    title('Intensity Frame', 'FontSize', myFontSize, 'FontWeight', 'Normal', 'FontName', 'Arial')
    end
    %information movie

    nexttile()
    hiddenDomains = movieLabels{cellIndex}(:,:,selectedFrame);
    hiddenDomains = hiddenDomains  + edge(fretFrame >0, 'Canny');
    imshow(hiddenDomains, [0 10], 'Colormap', winterMod)

    if i == 3
    hcb=colorbar ('southoutside');
    hcbT = ylabel(hcb, 'Domain ID', 'FontSize', myFontSize, 'FontWeight', 'Normal', 'FontName', 'Arial');
    set(hcbT,'Rotation',0);
    end

    if i == 1
        title('Hidden Domain Location', 'FontSize', myFontSize,'FontWeight', 'Normal', 'FontName', 'Arial')
    end

    annotationLabel = {'BG', 'BG', 'MD', 'MD'}
    colorLabels = {'white', 'white', '#4DBEEE', '#4DBEEE'}
    for kk = [1:3]
    hold on;
    text(pixelSets{kk}(2), pixelSets{kk}(1), annotationLabel{kk}, 'Color', colorLabels{kk}, 'FontSize', 7, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'FontWeight' , 'bold', 'FontName', 'Arial');

    %rectangle('Position', [pixelSets{kk}(1)-10, pixelSets{kk}(2)-10, 20, 20], 'Curvature', [1, 1], 'EdgeColor', 'green', 'LineWidth', 2);
    end

end
set(gcf,'Color','w');
set(gcf, 'Units', 'Points')
set(gcf, 'Position', [1,1, sizePanelA(1), sizePanelA(2)])

exportgraphics(gcf,append(savePath,'/', 'Figure3A.pdf'),'Resolution',600)
