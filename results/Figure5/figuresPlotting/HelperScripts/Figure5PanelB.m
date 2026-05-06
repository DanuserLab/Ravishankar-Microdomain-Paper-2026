
%% Loading FRET Movies: B
clear count
indicesToAnalyze_FRET = [2, 2, 3, 3, 4, 4]; %cdc42 - 2, rac 3, rhoa - 1
allFolders = split(genpath(masterFolder), ":");

%count the number of slahes
slashCount = cellfun(@(x) count(x, '/'), allFolders);
folderGroupSave = allFolders(find(slashCount == 11));

rangeOfInterest = {1:30, 31:60, 1:30, 31:60, 1:30, 31:60};
for i = 1:length(indicesToAnalyze_FRET)
    i
[fretMovieSet{i}, fretMovieSet_Clip{i}] = LoadAndSegMovies({folderGroupSave{indicesToAnalyze_FRET(i)}},0, rangeOfInterest{i}); %note that we do not detrend here, for more proper visualization...

end

fretMovieSetsStart = fretMovieSet_Clip;
% fretMovieSetsStart{1} = fretMovieSetsStart{1}(1:9);
% fretMovieSetsStart{2} = fretMovieSetsStart{2}(1:9);
% fretMovieSetsStart{3} = fretMovieSetsStart{3}(keepRangeTrio);
% fretMovieSetsStart{4} = fretMovieSetsStart{4}(keepRangeTrio);

count = 1;
for ii = 1:6
    for jj = 1:length(fretMovieSetsStart{ii})
        tempMovie = fretMovieSetsStart{ii}{jj};
        for tt = 1:size(tempMovie,3)
            tempFrame = tempMovie(:,:,tt);
            intensityRunning(tt) = mean(tempFrame(tempFrame>0));
        end
        intensityRunningCollect{count} = intensityRunning;
        count = count + 1;
        clear intensityRunning
    end
end


%mdMovieSets = cellfun(@(x) x(:,sC,sS), movieScoreStart, 'UniformOutput', false);
%selectedCell = [7, 7, 9, 9, 3, 3] ; %7 is good for control, used to be [3,3, 4,4, 3, 3]
selectedCell = [3, 3, 4, 4, 3, 3] ; %7 is good for control, used to be [3,3, 4,4, 3, 3]


timePoints = [15];
gtpaseLabels = {'Control,' 'Trio', 'Vav'}

rangeCells = [1:4]
for j = 1:4
    wMovieSet{j} = movieWithScore{j}{selectedCell(j), 1, sC, sS}
    frMovieSet{j} = fretMovieSetsStart{j}{selectedCell(j)};
    rollFrame = rollingInfoSetsStart{j}{selectedCell(j), 5, 1};
%     wMovieSet{j} = ClippingMovie(movieWithScore{j}{selectedCell(j), 1, sC, sS}, 0);
%     frMovieSet{j} = ClippingMovie(fretMovieSetsStart{j}{selectedCell(j)}, 0)
%     rollFrame = rollingInfoSetsStart{j}{selectedCell(j), 5, 1};
    rollFrame(isinf(rollFrame)) = 0;
   % infoMovieSet{j} = ClippingMovie(rollFrame, 0)
   infoMovieSet{j} = rollFrame;
end

% Plotting those frames...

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
    temp = inferno(2000);
    temp(1,:) = [0,0,0];
    temp(2,:) = [.3, .3,.3];
    customColormapSet{i} = temp;

    tempF = winter(2000);
    tempF(1,:) = [0,0,0];
    customColormapSetFret{i} = tempF;

    tempS = inferno(2000);
    tempS(1,:) = [0,0,0];
    customColormapSetInfo{i} = tempS;
end
    
    maxScore = 6;
    myTile = tiledlayout(4, 3, 'TileSpacing', 'none')
    %ylabel(myTile,  "Vav                      Trio                      Control", 'FontSize', 14, 'FontWeight', 'normal')
    conditionLabels = {['Control' newline, 'Before'], ['Control', newline, 'During'],  ['Optogenetic', newline, 'Before'] ,['Optogenetic', newline, 'During'], 'Vav', 'Vav'},    gtpaseLabels = {'Control','Control','Optogenetic', 'Optogenetic', 'Vav','Vav'};
    setLabel = {'Before', 'After', 'Before', 'After', 'Before', 'After'};
    fretTimes = [15,45];
    timePoints = [15];
    fretMaxes = {[0, 1100], [0, 1100], [0, 1100], [0, 1100]};
    SE = strel('disk', 1)
    
    titleSize = 8;
    axisSize = 8;
    %set(gcf,'units','points','position',[1,1, 143.6074  193.1782])
    
    for i = 1:4 % not 5 to 6 - ignore vav
    
        for t = timePoints
            ax0 = nexttile((i-1)*3 + 1)
            ax0.YLabel.String = gtpaseLabels;
            ax0.YLabel.FontSize = axisSize;
    
            %                 xlabel(ax1, 'Test', 'FontSize', 100)
            frameToPlot = wMoviePad{i} (:,:,t);
            frameToPlot =  (frameToPlot .* (frameToPlot > 0)); %imfill(frameToPlot > 0, 'holes') ;
            
            fretFrame = fretMoviePad{i}(:,:,t);
            fretFrame(fretFrame > prctile(fretFrame(:), 99.9)) = prctile(fretFrame(:), 99.9);
    
            %imshow(fretFrame, [min(fretFrame(fretFrame>0)), max(fretFrame(:))])
            %imshow(fretFrame, [(fretMaxes{i}(1)), (fretMaxes{i}(2))])
            imshow(fretFrame, [0, 1000])
            axis image off
            if t== timePoints(1) && i == 1
                ab = scalebar('UnitLabel', 'um', 'Color', 'White', 'ConversionFactor', 1/pixelToSqMicron, 'ScalebarLength', axisSize, 'FontSize', axisSize)
            end
    
            if i < 2
                title(append('Intensity'), 'FontSize', titleSize, 'FontWeight','normal', 'FontName', 'Arial')

            %title(append('Frame ', string(t), ' ', setLabel(i), ': Intensity'), 'FontSize', titleSize, 'FontWeight','normal')
            end
            ylabel(conditionLabels{i},'FontSize',titleSize - 1)
                %set(hX)
            colormap(ax0, customColormapSetFret{i})
    
            if i == 4
            c = colorbar (ax0, 'southoutside')
            %c.Position(3) = 0.015;   % width
            %c.Position(4) = 0.1;     % height (optiona
            hL = ylabel(c,'Intensity');
            set(hL,'Rotation', 0)
            end
    
            ax1 = nexttile((i-1)*3 + 2)
            infoFrameToPlot = infoMoviePad{i}(:,:,t);
            %imshow(infoFrameToPlot, [0, max(infoFrameToPlot, [], 'all')])
            imshow(infoFrameToPlot, [0, 5])
            axis image off
            disp('note that the forced max may not be proper or as desired')
            colormap(ax1, customColormapSetInfo{i})
            if i == 4
            c = colorbar (ax1, 'southoutside')
          
            hL = ylabel(c,'Coordination Value');
            set(hL,'Rotation',0);
            end
            if i  < 2
                title ('Coordination', 'FontSize', titleSize, 'Fontweight', 'normal', 'FontName', 'Arial')
            end
    
            ax2 = nexttile()
            imshow(frameToPlot + imdilate(edge(imfill(infoFrameToPlot >0, 'holes')), SE), [0, 5])
                    colormap(ax2, customColormapSetInfo{i})
            axis image off
            if i == 4
            c = colorbar (ax2, 'southoutside')
            %c.Position(3) = 0.015;   % width
            %c.Position(4) = 0.3;     % height (optional)
            hL = ylabel(c,'Domain Score');
            set(hL,'Rotation',0);
            end
            if i <  2
            title(append('Domains '), 'FontSize', titleSize, 'FontWeight','normal', 'FontName', 'Arial')
            end
        end
    end
    
    set(gcf,'Color','white')
    set(gcf, 'Units', 'points')
    set(gcf, 'Position', [230.4000 16.5600 286.5600 334.8000])
    %set(gcf, 'Position', get(0, 'Screensize'));

exportgraphics(myTile, append(saveFolder, 'mdVis.pdf'), 'Resolution', 600)













