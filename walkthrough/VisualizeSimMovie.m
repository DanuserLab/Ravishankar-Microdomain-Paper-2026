msgbox('Use MATLAB 2023a').
% If tifs appear compressed, can switch to MATLAB 2023b. 

compiledDataDir = pwd %'/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/compiledData/' %Enter path to compiled data here
workspacePath = append (compiledDataDir, 'output/Walkthrough/Simulation/simWorkspace.mat')

load(workspacePath)

clear myVectorFrame

sC = 1
sS = 1;
mdPlot = movieSets_Refined{1,1,sS};
rollMovieTemp = rollingNormMovieCollect_real{1, 5};
fretPlot = movieSet{indexScan}


infernoMod = inferno()
infernoMod(1,:) = [0,0,0];

winterMod = winter();
winterMod(1,:) = [0,0,0];

for t= 1:181

    rollMovieTemp(isinf(rollMovieTemp)) =0;

    fretPlot(fretPlot(:) > prctile(fretPlot(:),99)) = prctile(fretPlot(:),99);
    f = figure()
    set(gcf, 'DefaultAxesFontName', 'Arial');

    tiledlayout(1,4, 'TileSpacing', 'tight', 'Padding', 'tight', 'Parent', f)

    nexttile()
    h1 = imshow((double(fretPlot(:,:,t))), [1, max(fretPlot(:))], Colormap = winterMod)
    c1 = colorbar()
    c1.Color = 'w'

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
    h3 = imshow((double(movieSets_Refined_Score{1,1,sC}(:,:,t))), [0 6], Colormap = infernoMod)
    colorbar()
    c3 = colorbar()
    c3.Color = 'w'
    ylabel(c3, 'Score','FontSize',12,'Rotation',270, 'Color', 'White')
    title('Domains', 'FontSize', 16, 'Color', 'White')

    nexttile()
    tempFRET = labeloverlay(fretPlot(:,:,t)/max(fretPlot(:,:,t), [], 'all'), double(movieSets_Refined_Score{1,1,sC}(:,:,t))>1, "Colormap", winterMod, 'Transparency', .75);

    temp2 = insertObjectMask((fretPlot(:,:,t)/max(fretPlot(:,:,t), [], 'all')), double(movieSets_Refined_Score{1,1,sC}(:,:,t))>1, 'Opacity', .05 )

    frameIntensity = fretPlot(:,:,t);
    imgRGB = repmat(frameIntensity/max(frameIntensity, [], 'all'), [1 1 3]);

    imgColor = ind2rgb(gray2ind(frameIntensity/max(frameIntensity(:)), 256), winterMod);  % convert to RGB using colormap
    % Overlay the mask
    imgWithOverlay = insertObjectMask(imgColor,  double(movieSets_Refined_Score{1,1,sC}(:,:,t))>1, 'Color', 'blue', 'Opacity', 0.2, 'LineOpacity', .3);

    % Display the result
    h4_1= imshow(imgWithOverlay, colormap = winterMod);
    hold on
    h4_2 = imshow(frameIntensity, [1, max(frameIntensity(:))], colormap = winterMod) %plot a transperent version of image 1 so that we can fix the colorbar to be the same in both cases. 
    h4_2.AlphaData = 0;
    c4 = colorbar();
    c4.Color = 'w';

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

saveastiff(uint16(movieLabels{1}), append(savePath, '/simMovieLabels.tif'))
