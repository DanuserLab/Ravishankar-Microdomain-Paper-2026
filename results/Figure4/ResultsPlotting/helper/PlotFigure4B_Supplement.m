
mdMovieSets_Score = cellfun(@(x) x(:,1,1, sensitivitySelection), movieScoreStart, 'UniformOutput', false);
mdMovieSets_Label = cellfun(@(x) x(:,1,1, sensitivitySelection), mdMovieSetsStart, 'UniformOutput', false);
rangeCells = [5,6, 7, 4, 8];
%selectedCell = [8,8,2,20, 9];  % 9s good for 1 % used to be : 2, 8, 2, 20, 11 %20 was good for asef, but no bounadries %3 for vav %old - pre 05-19
selectedCell = [4, 9, 2,6 , 2];  %11 best so for rac

timePoints = [50];
gtpaseLabels = {'Cdc42', 'Rac', 'RhoA', 'Asef', 'Vav2'}

for j = 1:5
    wMovieSet_Score{j} = ClippingMovie(mdMovieSets_Score{rangeCells(j)}{selectedCell(j)}, 0);
    wMovieSet_Label{j} = ClippingMovie(mdMovieSets_Label{rangeCells(j)}{selectedCell(j)}, 0);
    frMovieSet{j} = ClippingMovie(fretMovieSetsStart{j}{selectedCell(j)}, 0);
    %    frMovieSet{j} = ClippingMovie(fretMovieSetsStart{2}{selectedCell(j)}, 0);

    infoMovieSet{j} = ClippingMovie(rollingInfoSetsStart{rangeCells(j)}{selectedCell(j), 5, 1}, 0);
end

%% 
maxSize1 = max([arrayfun(@(x) size(wMovieSet_Score{x},1), 1:5 ), arrayfun(@(x) size(wMovieSet_Label{x},1), 1:5 ), arrayfun(@(x) size(frMovieSet{x},1), 1:5 ), arrayfun(@(x) size(infoMovieSet{x},1), 1:5 )] );
maxSize2 = max([arrayfun(@(x) size(wMovieSet_Score{x},2), 1:5 ),  arrayfun(@(x) size(wMovieSet_Label{x},1), 1:5 ),   arrayfun(@(x) size(frMovieSet{x},2), 1:5 ),arrayfun(@(x) size(infoMovieSet{x},2), 1:5 )] );
% 
wMoviePad = cellfun(@(x) padarray(x, [ceil((maxSize1 - size(x,1))/2), ceil((maxSize2 - size(x,2))/2)],  0, 'both'),  wMovieSet_Score,  'UniformOutput',  false);
wMoviePad_Label = cellfun(@(x) padarray(x, [ceil((maxSize1 - size(x,1))/2), ceil((maxSize2 - size(x,2))/2)],  0, 'both'),  wMovieSet_Label,  'UniformOutput',  false);
%we can pad FRET using same values as wMovie..
fretMoviePad = cellfun(@(x) padarray(x, [ceil((maxSize1 - size(x,1))/2), ceil((maxSize2 - size(x,2))/2)],  0, 'both'),  frMovieSet,  'UniformOutput',  false);
infoMoviePad = cellfun(@(x) padarray(x, [ceil((maxSize1 - size(x,1))/2), ceil((maxSize2 - size(x,2))/2)],  0, 'both'),  infoMovieSet,  'UniformOutput',  false);
for i = 1:5
    temp = inferno(2000);
    temp(1,:) = [0,0,0];
    temp(2,:) = [.3, .3,.3];
    customColormapSet{i} = temp;

    tempF = winter(max(prctile(fretMoviePad{i}(:), 95), [], 'all'));
    tempF(1,:) = [0,0,0];
    customColormapSetFret{i} = tempF;

    tempS = inferno(2000);
    tempS(1,:) = [0,0,0];
    customColormapSetInfo{i} = tempS;
end

SE = strel('disk', 1);

f = figure('Position', [10, 10, 630, 637])
myTile = tiledlayout(5,3, 'TileSpacing', 'compact')
%timePoints = 45;
for i = 1:5 

    for t = timePoints
        ax0 = nexttile()
        ax0.YLabel.String = gtpaseLabels{i};
        ax0.YLabel.FontSize = 12;

        %                 xlabel(ax1, 'Test', 'FontSize', 100)
        frameToPlot = wMoviePad{i} (:,:,t);
        frameToPlot = imfill(frameToPlot > 0, 'holes') + (frameToPlot .* (frameToPlot > 1));
        mask = wMoviePad_Label{i}(:,:,t) >0;
        sizesMin = min([size(frameToPlot);size(mask)], [], 1);

        fretFrame = fretMoviePad{i}(:,:,t);
        fretFrame(fretFrame > prctile(fretFrame(:), 99.9)) = prctile(fretFrame(:), 99.9);
  

        %normalize fretFrame, frameToPlot...get rid of any potential 1
        %pixel offsets:
        mSize1 = min(size(fretFrame,1), size(frameToPlot,1));
        mSize2 = min(size(fretFrame,2), size(frameToPlot,2));

        fretFrame = fretFrame(1:mSize1, 1:mSize2);
        frameToPlot = frameToPlot(1:mSize1, 1:mSize2);
        fretRange = [min(fretFrame(fretFrame>0)), max(fretFrame(:))];
        fretRange = [prctile(fretFrame(fretFrame>0), 10), prctile(fretFrame(fretFrame>0), 90)];
        imshow(fretFrame, fretRange)
        if t== timePoints(1)
        ab = scalebar('UnitLabel', 'um', 'Color', 'White', 'ConversionFactor', 1/.35, 'ScalebarLength', 10, 'FontSize', 6)
        end

        %ab = scalebar(a,'Test', 'Color', 'White')
        if i == 1
            title(append('Frame ', string(t), ': Intensity'), 'FontSize', myFontSize, 'FontWeight','normal')
        end
        if t == timePoints(1)
            ylabel(gtpaseLabels{i},'FontSize', 12)
            %set(hX)
        end

        colormap(ax0, customColormapSetFret{i})
        c = colorbar;
        hL = ylabel(c,'Intensity');
        set(hL,'Rotation',90);

        ax1 = nexttile()
        infoFrameToPlot = infoMoviePad{i}(:,:,t);
        imshow(infoFrameToPlot, [0, 6])
        %disp('note that the forced max may not be proper or as desired')
        colormap(ax1, customColormapSetInfo{i})
        c = colorbar;
        hL = ylabel(c,'Coordination');
        set(hL,'Rotation',90);
        if i ==1
            title ('Coordination', 'FontSize', myFontSize, 'Fontweight', 'normal')
        end

        ax2 = nexttile()
        set(ax2,'Color','black')

        %there can b
        imshow(frameToPlot + imdilate(edge(imfill(fretFrame>0, 'holes')), SE, 'same'), [0, 6])
        %imshowpair(frameToPlot, (mask))
        %imoverlay(frameToPlot, (mask))
        colormap(ax2, customColormapSet{i})
        c = colorbar;
        hL = ylabel(c,'Domain Score');
        set(hL,'Rotation',90);
        set(ax2,'Color','black')

        if i == 1
            title(append('Domains '), 'FontSize', myFontSize, 'FontWeight','normal')
        end
    end
end

%f.Position = [100 100 540 400];

set(gcf,'Color','white')
%set(gcf, 'Position', get(0, 'Screensize'));
exportgraphics(myTile ,append(savePath,'/', 'mdsVisualized_Supplemental1.pdf'),'Resolution',600)
