msgbox('Use MATLAB 2023b')




compiledDataDir = pwd %'/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/compiledData/' %Enter path to compiled data here
workspacePath = append (compiledDataDir, 'output/Walkthrough/Marston/simWorkspace.mat')


pathToMarstonExample = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_May/5_25/Cdc42Example/simWorkspace.mat' %define path where the marston microdomains have been saved.
load(pathToMarstonExample)

clear myVectorFrame

mdMovieSets = movieSets_Refined;
mdMovieScoreSets = movieSets_Refined_Score;
movieToPlot = movieSets_Refined_Score

cellSetToPlot = [1]; % asef = 4, cdc42 = 5, rac = 6, 8 vav2 = 8, rhoa = 7
fretSetToPlot = [1]; 
cellsToPlot = [1];

labels = {'Cdc42Cell'}

infernoMod = inferno()
infernoMod(1,:) = [0,0,0];


winterMod = winter();
winterMod(1,:) = [0,0,0];

for i = 1

    %% make folder
    folderToSave = append(savePath, '/suppMovies/', labels{i})
    mkdir(folderToSave)

    mdPlot = movieToPlot{cellSetToPlot(i)};
    rollMovieTemp = rollingNormMovieCollect_real{5}
    %rollMovieTemp = rollingInfoSetsStart{cellSetToPlot(i)}{cellsToPlot(i),5,1};
    fretPlot = movieSet_Clip{fretSetToPlot};

    rollMovieTemp(isinf(rollMovieTemp)) =0;
    labelParam = labels{i};

    fretPlot(fretPlot(:) > prctile(fretPlot(:),99)) = prctile(fretPlot(:),99);

    for t= 1:size(mdPlot,3)
        %plot(squeeze(max(rollMovieTemp, [], 1:2)))

        rollMovieTemp(isinf(rollMovieTemp)) =0;
        labelParam = labels{i};

        %rollMovieTemp(isinf(rollMovieTemp)) =0;
        labelParam = labels{i};

        fretPlot(fretPlot(:) > prctile(fretPlot(:),99)) = prctile(fretPlot(:),99);


        f = figure()
        set(gcf, 'DefaultAxesFontName', 'Arial');

        tiledlayout(1,4, 'TileSpacing', 'tight', 'Padding', 'tight', 'Parent', f)
        %bring it back for tiledlayout :(
        %axis([0 600 0 600])
        nexttile()
        %fretPlotAnnotate = rgb2gray(insertObjectAnnotation(fretPlot(:,:,t), "rectangle",[size(fretPlot(:,:,t),2) - 40, size(fretPlot(:,:,t),1) - 20, 29, 1], '10 um', 'TextColor', 'White', 'TextBoxOpacity',0));
        frameFret = fretPlot(:,:,t);
        frameValue = fretPlot(fretPlot>0);
        min(frameValue(:));
        %h1 = imshow(double(fretPlot(:,:,t)), [min(frameFret(frameFret>0), [], 'all'), max(fretPlot(:,:,t), [], 'all')], Colormap = winterMod)
        h1 = imshow(double(fretPlot(:,:,t)), [min(frameValue(:)), max(frameValue(:))], Colormap = winterMod)

        c1 = colorbar()
        c1.Color = 'w'
        scalebar('UnitLabel', 'um', 'Color', 'White', 'ConversionFactor', 1/.35, 'ScalebarLength', 10, 'FontSize', 6)


        ylabel(c1,'Intensity','FontSize',12,'Rotation',270, 'Color', 'White')
        title('Intensity', 'FontSize', 16, 'Color', 'White')
        %labelMovie(:,:,t) = rgb2gray(insertObjectAnnotation(labelMovie(:,:,t), "rectangle",[size(mdFourPanel{1},2) - 40, size(mdFourPanel{1},1) - 20, 29, 1], '10 um', 'TextColor', 'White', 'TextBoxOpacity',0));

        nexttile()
        h2 = imshow(rollMovieTemp(:,:,t), [0,6], Colormap = infernoMod)
        colorbar()
        c2 = colorbar()
        c2.Color = 'w'

        %c2.Label = 'Coordination'
        ylabel(c2, 'Coordination','FontSize',12,'Rotation',270, 'Color', 'White')
        title('Coordination', 'FontSize', 16, 'Color', 'White')

        nexttile()
        %h3 = imshow((double(mdPlot{i,1,sC,sS}(:,:,t))), [0 6], Colormap = infernoMod)
        h3 = imshow((double(mdPlot(:,:,t))), [0 6], Colormap = infernoMod)

        colorbar()
        c3 = colorbar()
        c3.Color = 'w'
        ylabel(c3, 'Score','FontSize',12,'Rotation',270, 'Color', 'White')
        title('Domains', 'FontSize', 16, 'Color', 'White')

        nexttile()
        tempFRET = labeloverlay(fretPlot(:,:,t)/max(fretPlot(:,:,t), [], 'all'), double(mdPlot(:,:,t))>1, "Colormap", winterMod, 'Transparency', 1);

       % temp2 = insertObjectMask((fretPlot(:,:,t)/max(fretPlot(:,:,t), [], 'all')), double(mdPlot(:,:,t))>1, 'Opacity', .5 ) % .05
        %h1 = imshow((double(fretPlot(:,:,t))), [1, max(fretPlot(:))], Colormap = winterMod)

        frameIntensity = fretPlot(:,:,t);
        %imgRGB = repmat(frameIntensity/max(frameIntensity, [], 'all'), [1 1 3]);

        imgColor = ind2rgb(gray2ind(frameIntensity/max(frameIntensity(:)), 256), winterMod);  % convert to RGB using colormap

        h4_2 = imshow(frameIntensity,  [min(frameValue(:)), max(frameValue(:))], colormap = winterMod) %plot a transperent version of image 1 so that we can fix the colorbar to be the same in both cases.
        h4_2.AlphaData = 1;
        c4 = colorbar();
        c4.Color = 'w';
        hold on

        imgColor = ind2rgb(gray2ind(frameIntensity/max(frameIntensity(:)), 256), winterMod);  % convert to RGB using colormap
        imgWithOverlay = insertObjectMask(double(imgColor<-10),  double(mdPlot(:,:,t))>1, 'Color', 'yellow', 'Opacity', 1, 'LineOpacity', 1) % .9
        h4_1= imshow(imgWithOverlay) % colormap = winterMod);
        transpMap = double(mdPlot(:,:,t))>1;
        set(h4_1, 'AlphaData', .5 * transpMap)

        ylabel(c4, 'Intensity','FontSize',12,'Rotation',270, 'Color', 'White')
        title('Overlay of Intensity and Domains', 'FontSize', 16, 'Color', 'White')
        set(f, 'Toolbar', 'none', 'Menu', 'none');

        f.Units = 'Pixels'
        f.WindowState = 'maximized';

        myFrame = getframe(f)
        myVectorFrame(t) = myFrame;

        set(gcf,'Color','k')
        set(f, 'InvertHardcopy', 'off')


        saveas(gcf, append(savePath, '/', 'frame', string(t)), 'tiffn')

        clear f
        close all

    end
    close all
end

