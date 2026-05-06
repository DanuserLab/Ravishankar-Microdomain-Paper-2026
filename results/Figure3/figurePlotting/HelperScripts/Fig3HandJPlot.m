
%% Final Results Part
%segmented domain

for jj = 1:10
    tempFrame =  sum(movieSets_RefinedWithConfidence{cellIndex,1,sC,sS }{mdIndicesForRefinePlot(jj),1},3)>0;
    regCentroid{jj} = regionprops(tempFrame,'centroid').Centroid;
    %label(regCentroid(1), regCentroid(2), 'jj')
end

colormapOverlap = [0,0,0;  0, 0, 1; 1, 1,0; 0, 1,1];

f3_H = figure()
t2 = tiledlayout(3,2, 'TileSpacing', 'Compact', 'Padding', 'Compact')
offset1 = -4;
offset2 = -6;
fontSizeTextLabel = 6

for ii = [1:3]
    selectedFrame = selectedFrameRange(ii)

    mdIllustrated = mdMovie{cellIndex,1,sC}(:,:,selectedFrame);
    nexttile()

    tempFrame1 = (mdIllustrated>1) ;
    tempFrame2 = 2 .* (movieLabels{cellIndex}(:,:,selectedFrame)>1);
    tempFrame1 + tempFrame2;
    imshow(tempFrame1 +tempFrame2 + edge(fretFrame>0), [0, 4], 'Colormap', colormapOverlap)
    ylabel(append('Frame', string(selectedFrameRange(ii))), 'FontSize', myFontSize, 'FontName', 'Arial', 'FontWeight', 'Normal')

    for kk = 1:10
    text(regCentroid{kk}(1)+offset1, regCentroid{kk}(2)+offset2, string(kk), 'Color', 'White', 'FontSize', fontSizeTextLabel)    
    end

    if ii ==3
    x0 = get(gca,'xlim') ;
    y0 = get(gca,'ylim') ;
    %colormap(colormapOverlap)
    hold on
    scatter(0,0,10,'s','MarkerEdgeColor', "y",'MarkerFaceColor','y')
    hold on
    scatter(0,0,10,'s','MarkerEdgeColor','blue','MarkerFaceColor','blue')
    hold on
    scatter(0,0,10,'s','MarkerEdgeColor', "cyan",'MarkerFaceColor', "cyan")
    % set the mits
    axis([x0 y0])
    % add the legend
    legend('Ground Truth Only','Predicted Only', 'Overlap',  'Location', 'southoutside', 'FontSize', myFontSize-1, 'FontName', 'Arial') %make the labels a bit smaller :)
    end

    if ii == 1

        title(['Overlay of', newline,  'Buried/Detected Domains'], 'FontSize', myFontSize, 'FontWeight','Normal', 'FontName', 'Arial')
    end

    nexttile()

    fretFrame = movieSet{cellIndex}(:,:,selectedFrame);

    tempFrame1 = ((movieSets_Refined{cellIndex, 1, sC}(:,:,selectedFrame) > 1)) ;
    tempFrame2 = 2 .* (movieLabels{cellIndex}(:,:,selectedFrame)>1);
    imshow(tempFrame1 +tempFrame2 + edge(fretFrame>0), [0, 4], 'Colormap', colormapOverlap)
    
    if ii == 3
    x0 = get(gca,'xlim') ;
    y0 = get(gca,'ylim') ;
    %colormap(colormapOverlap)
    hold on
    scatter(0,0,10,'s','MarkerEdgeColor', "y",'MarkerFaceColor','y')
    hold on
    scatter(0,0,10,'s','MarkerEdgeColor','blue','MarkerFaceColor','blue')
    hold on
    scatter(0,0,10,'s','MarkerEdgeColor', "cyan",'MarkerFaceColor', "cyan")
    % set the mits
    axis([x0 y0])
    % add the legend
    legend('Ground Truth Only','Predicted Only', 'Overlap',  'Location', 'southoutside', 'FontSize', myFontSize-1 )
    end

    for kk = 1:10
        testFrame = tempFrame1  + tempFrame2;
        if testFrame(round(regCentroid{kk}(2)), round(regCentroid{kk}(1))) > 0
            disp('yes')
            text(regCentroid{kk}(1)+offset1, regCentroid{kk}(2)+offset2, string(kk), 'Color',  'White','FontSize', fontSizeTextLabel)    %h, {'Predicted Only', 'Ground Truth Only', 'Overlap'})
        end
    end


    if ii == 1

        title(['Overlay of', newline,  'Buried/Refined Domains'], 'FontSize', myFontSize, 'FontWeight','Normal', 'FontName', 'Arial')
    end
    set(f3_H,'Color','w');
end

%% addendum - here we want to add the labels per reviewer request. 

set(f3_H,'Color','w');
set(f3_H, 'Units', 'Points')
sizePanelH =[227, 293];
sizePanelH=[328.3, 310]
f3_H.Position = [1,1, sizePanelH(1), sizePanelH(2)];


exportgraphics(f3_H, append(savePath,'/', 'figure3HJ.pdf'),'Resolution',600)

