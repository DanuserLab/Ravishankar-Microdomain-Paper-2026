
% Single Channel Computation - Not Broken Up..
mdMovieSets = cellfun(@(x) x(:,1, 1, sensitivitySelection), mdMovieSetsStart, 'UniformOutput', false);
mdMovieScoreSets = cellfun(@(x) x(:,1, 1, sensitivitySelection), movieScoreStart, 'UniformOutput', false);
movieToPlot = mdMovieScoreSets %mdMovieSets_Score;

cellSetToPlot = [4, 5, 6, 8, 7]; % asef = 4, cdc42 = 5, rac = 6, 8 vav2 = 8, rhoa = 7
fretSetToPlot = [4, 1, 2, 5, 3]; %[%Cdc42, Rac, RhoA,  Asef,  Vav]
cellsToPlot = [12, 4, 2, 4, 2];

labels = {'05_24_Asef_12', '05_24_Cdc42_4', '05_24_Rac_2', '05_24_Vav2_4', '05_24_RhoA_2'}

%mdOverlay = arrayfun(@(t) rgb2gray(imfuse(fretPlot(:,:,t), imdilate(edge(mdPlot(:,:,t) > 1), SE))), 1:size(mdPlot,3), 'UniformOutput', false);
%mdOverlay = cat(3, mdOverlay{:});

infernoMod = inferno()
infernoMod(1,:) = [0,0,0];

winterMod = winter();
winterMod(1,:) = [0,0,0];
indexScan = 1;
InitializeParameters_Marston
openRadius = 0;
closeRadius = 0;
for i = 1:5
    % make folder
    folderToSave = append(savePath, '/suppMovies/', labels{i})
    mkdir(folderToSave)

    mdPlot = movieToPlot{cellSetToPlot(i)}{cellsToPlot(i)};
    rollMovieTemp = rollingInfoSetsStart{cellSetToPlot(i)}{cellsToPlot(i),5,1};
    fretPlot = fretMovieSetsStart_Clip{fretSetToPlot(i)}{cellsToPlot(i)};

    rollMovieTemp(isinf(rollMovieTemp)) =0;
    labelParam = labels{i};

    fretPlot(fretPlot(:) > prctile(fretPlot(:),99)) = prctile(fretPlot(:),99);

    if exist('specialLabel', 'var')
        labelParam = append(specialLabel, '_', labelParam);
    end

    % resegmentMovieforPlotting
    rollingNormMovieCollect_real{1,5,1} = rollMovieTemp;
    segmentInfoMoviesAll

    for t= 1:size(mdPlot,3)
        %plot(squeeze(max(rollMovieTemp, [], 1:2)))

        rollMovieTemp(isinf(rollMovieTemp)) =0;
        labelParam = labels{i};

        %rollMovieTemp(isinf(rollMovieTemp)) =0;
        labelParam = labels{i};

        fretPlot(fretPlot(:) > prctile(fretPlot(:),99)) = prctile(fretPlot(:),99);


        f = figure()
        set(gcf, 'DefaultAxesFontName', 'Arial');

        tiledlayout(1,5, 'TileSpacing', 'tight', 'Padding', 'tight', 'Parent', f)
        nexttile()
        frameFret = fretPlot(:,:,t);
        frameValue = fretPlot(fretPlot>0);
        min(frameValue(:));
        h1 = imshow(double(fretPlot(:,:,t)), [min(frameValue(:)), max(frameValue(:))], Colormap = winterMod)

        c1 = colorbar()
        c1.Color = 'w'
        scalebar('UnitLabel', 'um', 'Color', 'White', 'ConversionFactor', 1/.35, 'ScalebarLength', 10, 'FontSize', 6)


        ylabel(c1,'Intensity','FontSize',12,'Rotation',270, 'Color', 'White')
        title('Intensity', 'FontSize', 16, 'Color', 'White')

        nexttile()
        h2 = imshow(rollMovieTemp(:,:,t), [0,6], Colormap = infernoMod)
        colorbar()
        c2 = colorbar()
        c2.Color = 'w'

        ylabel(c2, 'Coordination','FontSize',12,'Rotation',270, 'Color', 'White')
        title('Coordination', 'FontSize', 16, 'Color', 'White')

        nexttile()
        mySeg = segmentedMovie_Cutoff{1,5,1,1,1};
        h3 = imshow((double(mySeg(:,:,t))), [0 6], Colormap = infernoMod)

        colorbar()
        c3 = colorbar()
        c3.Color = 'w'
        ylabel(c3, 'Score','FontSize',12,'Rotation',270, 'Color', 'White')
        title('Candidate Domains', 'FontSize', 16, 'Color', 'White')

        nexttile()
        h4 = imshow((double(mdPlot(:,:,t))), [0 6], Colormap = infernoMod)

        colorbar()
        c4 = colorbar()
        c4.Color = 'w'
        ylabel(c4, 'Score','FontSize',12,'Rotation',270, 'Color', 'White')
        title('Domains', 'FontSize', 16, 'Color', 'White')

        nexttile()
        tempFRET = labeloverlay(fretPlot(:,:,t)/max(fretPlot(:,:,t), [], 'all'), double(mdPlot(:,:,t))>1, "Colormap", winterMod, 'Transparency', 1);

        frameIntensity = fretPlot(:,:,t);

        imgColor = ind2rgb(gray2ind(frameIntensity/max(frameIntensity(:)), 256), winterMod);  % convert to RGB using colormap

        h5_2 = imshow(frameIntensity,  [min(frameValue(:)), max(frameValue(:))], colormap = winterMod) %plot a transperent version of image 1 so that we can fix the colorbar to be the same in both cases.
        h5_2.AlphaData = 1;
        c5 = colorbar();
        c5.Color = 'w';
        hold on

        imgColor = ind2rgb(gray2ind(frameIntensity/max(frameIntensity(:)), 256), winterMod);  % convert to RGB using colormap
        imgWithOverlay = insertObjectMask(double(imgColor<-10),  double(mdPlot(:,:,t))>1, 'Color', 'yellow', 'Opacity', 1, 'LineOpacity', 1) % .9
        h5_1= imshow(imgWithOverlay) % colormap = winterMod);
        transpMap = double(mdPlot(:,:,t))>1;
        set(h5_1, 'AlphaData', .5 * transpMap)

        ylabel(c5, 'Intensity','FontSize',12,'Rotation',270, 'Color', 'White')
        title('Overlay of Intensity and Domains', 'FontSize', 16, 'Color', 'White')
        set(f, 'Toolbar', 'none', 'Menu', 'none');

        f.Units = 'Pixels'
        f.WindowState = 'maximized';

        myFrame = getframe(f)
        myVectorFrame(t) = myFrame;

        set(gcf,'Color','k')
        %set(gcf, 'PaperPositionMode', 'auto')
        set(f, 'InvertHardcopy', 'off')


       saveas(gcf, append(folderToSave, '/', 'frame', string(t)), 'tiffn')
       % exportgraphics(gcf, append(folderToSave, '/', 'frame', string(t), '.tif'))

        clear f
        close all

    end
    close all
end
