
%% Visualizng Domains - Supplement..

%mdMovieSets = cellfun(@(x) x(:,sC,sS), movieScoreStart, 'UniformOutput', false);
%selectedCell = [7, 7, 9, 9, 3, 3] ; %7 is good for control, used to be [3,3, 4,4, 3, 3]
for zz = 1
    timePoints = [15];
    gtpaseLabels = {'Control,' 'Trio', 'Vav'}
    selectedCell = [4,4, 13 13] ; %is good for control, used to be [3,3, 4,4, 3, 3]

    rangeCells = [1:4]
    for j = 1:4
        wMovieSet{j} = movieScoreStart{j}{selectedCell(j), 1, sC, sS};
        frMovieSet{j} = fretMovieSetsStart{j}{selectedCell(j)};
        rollFrame = rollingInfoSetsStart{j}{selectedCell(j), 5, 1};
        %     wMovieSet{j} = ClippingMovie(movieWithScore{j}{selectedCell(j), 1, sC, sS}, 0);
        %     frMovieSet{j} = ClippingMovie(fretMovieSetsStart{j}{selectedCell(j)}, 0)
        %     rollFrame = rollingInfoSetsStart{j}{selectedCell(j), 5, 1};
        rollFrame(isinf(rollFrame)) = 0;
        % infoMovieSet{j} = ClippingMovie(rollFrame, 0)
        infoMovieSet{j} = rollFrame;
    end

    % Plotting those boys...

    maxSize1 = max(arrayfun(@(x) size(wMovieSet{x},1), 1:4 ));
    maxSize2 = max(arrayfun(@(x) size(wMovieSet{x},2), 1:4 ));

    maxSizeFR1 = max(arrayfun(@(x) size(frMovieSet{x},1), 1:4 ));
    maxSizeFR2 = max(arrayfun(@(x) size(frMovieSet{x},2), 1:4 ));

    maxSizeInfo1 = max(arrayfun(@(x) size(infoMovieSet{x},1), 1:4 ));
    maxSizeInfo2 = max(arrayfun(@(x) size(infoMovieSet{x},2), 1:4 ));


    maxSizeAll1 = max([maxSize1, maxSizeFR1, maxSizeInfo1]);
    maxSizeAll2 = max([maxSize2, maxSizeFR2, maxSizeInfo2]);
    wMoviePad = cellfun(@(x) padarray(x, [ceil((maxSizeAll1 - size(x,1))/2), ceil((maxSizeAll2 - size(x,2))/2)],  0, 'both'),  wMovieSet,  'UniformOutput',  false);
    %we can pad FRET using same values as wMovie..
    fretMoviePad = cellfun(@(x) padarray(x, [ceil((maxSizeAll1 - size(x,1))/2), ceil((maxSizeAll2 - size(x,2))/2)],  0, 'both'),  frMovieSet,  'UniformOutput',  false);
    infoMoviePad = cellfun(@(x) padarray(x, [ceil((maxSizeAll1 - size(x,1))/2), ceil((maxSizeAll2 - size(x,2))/2)],  0, 'both'),  infoMovieSet,  'UniformOutput',  false);

    for i = 1:4
        temp = inferno(250);
        temp(1,:) = [0,0,0];
        temp(2,:) = [.3, .3,.3];
        customColormapSet{i} = temp;

        tempF = winter(250);
        tempF(1,:) = [0,0,0];
        customColormapSetFret{i} = tempF;

        tempS = inferno(250);
        tempS(1,:) = [0,0,0];
        customColormapSetInfo{i} = tempS;
    end

    maxScore = 6;
    myTile = tiledlayout(2,6, 'TileSpacing', 'tight', 'Padding', 'tight')
    %ylabel(myTile,  "Vav                      Trio                      Control", 'FontSize', 14, 'FontWeight', 'normal')
    conditionLabels = {'Control', 'Control',  'Optogenetic' ,'Optogenetic', 'Vav', 'Vav'}
    gtpaseLabels = {'Control','Control','Optogenetic', 'Optogenetic', 'Vav','Vav'};
    setLabel = {'Before', 'After', 'Before', 'After', 'Before', 'After'};
    fretTimes = [15,45];
    timePoints = [15];

    SE = strel('disk', 1)

    for i = 1:4 % not 5 to 6 - ignore vav

        for t = timePoints
            ax0 = nexttile()
            ax0.YLabel.String = gtpaseLabels{i};
            ax0.YLabel.FontSize = 10;

            %                 xlabel(ax1, 'Test', 'FontSize', 100)
            frameToPlot = wMoviePad{i} (:,:,t);
            frameToPlot =  (frameToPlot .* (frameToPlot > 0)); %imfill(frameToPlot > 0, 'holes') ;

            fretFrame = fretMoviePad{i}(:,:,t);
            fretFrame(fretFrame > prctile(fretFrame(:), 99.9)) = prctile(fretFrame(:), 99.9);

            imshow(fretFrame, [min(fretFrame(fretFrame>0)), max(fretFrame(:))])

            if t== timePoints(1)
                ab = scalebar('UnitLabel', 'um', 'Color', 'White', 'ConversionFactor', 1/pixelToSqMicron, 'ScalebarLength', 10, 'FontSize', 6)
            end

            if i < 3
                title(append('Frame ', string(t), ' ', setLabel(i), ': Intensity'), 'FontSize', 10, 'FontName', 'Arial', 'FontWeight','normal')
            end
            if (mod(i,2)>0)
                ylabel(conditionLabels{i}, 'FontName', 'Arial', 'FontSize',14)
                %set(hX)
            end

            colormap(ax0, customColormapSetFret{i})
            c = colorbar;
            hL = ylabel(c,'Intensity');
            set(hL,'Rotation',90);

            %frameToPlot = imfill(frameToPlot > 0, 'holes')


            ax1 = nexttile()
            infoFrameToPlot = infoMoviePad{i}(:,:,t);
            %imshow(infoFrameToPlot, [0, max(infoFrameToPlot, [], 'all')])
            imshow(infoFrameToPlot, [0, 5])
            disp('note that the forced max may not be proper or as desired')
            colormap(ax1, customColormapSetInfo{i})
            c = colorbar;
            hL = ylabel(c,'Coordination Value');
            set(hL,'Rotation',90);
            if i  < 3
                title ('Coordination', 'FontSize', 10, 'Fontweight', 'normal', 'FontName', 'Arial')
            end

            ax2 = nexttile()
            imshow(frameToPlot + imdilate(edge(imfill(infoFrameToPlot >0, 'holes')), SE), [0, 5])

            colormap(ax2, customColormapSetInfo{i})
            c = colorbar;
            hL = ylabel(c,'Domain Score');
            set(hL,'Rotation',90);

            if i <  3
                title(append('Domains '), 'FontSize', 10, 'FontWeight','normal', 'FontName', 'Arial')
            end
        end
    end

    set(gcf,'Color','white')
    set(gcf, 'Position', get(0, 'Screensize'));
    exportgraphics(myTile, append(saveFolder, 'mdVis_supp_Use', string (zz), '.pdf'), 'Resolution', 600)
    close all
end


