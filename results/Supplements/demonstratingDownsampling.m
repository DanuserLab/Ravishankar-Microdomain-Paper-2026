%The purpose of his short script is t demonstrat the importance of
%downsampling.


%% Load in working movie original
compiledDataDir = pwd %'/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/compiledData/' %Enter path to compiled data here
dataToLoad = append(compiledDataDir, 'intermediate/Supp/simulationsForAnalysis_part1.mat' )

saveFolder = append(compiledDataDir, '/output/Supplement')
mkdir(saveFolder)

load(dataToLoad)
% load('/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_March/3_26/simulations/newMetric_ds8/simulationsForAnalysis_part1.mat')

workingMovieOriginal = movieSet{1};
%% Downsample with Padding

d = 1;
dsLevels = [.5, 1]
interpMethod = 'bicubic';
padMethod = 'Nearest';
workingMovieOriginal(isnan(workingMovieOriginal)) = 0;
[workingMovieTemp, workingMovieNoPad] = arrayfun(@(x) imresize_PadBorder(workingMovieOriginal(:,:,x), dsLevels(d), interpMethod, padMethod, 'zero'), 1:size(workingMovieOriginal,3), 'UniformOutput', false);
workingMovieOri_DS = cat(3,workingMovieTemp{:});
workingMovieOri_DS_noPad = cat(3, workingMovieNoPad{:});


infernoMod = inferno()
infernoMod(1,:) = [0,0,0];
f = figure()
t= tiledlayout(4,2, 'TileSpacing', 'Compact')
set(t, 'DefaultAxesFontName', 'Arial');

myFrameStart = workingMovieOriginal(:,:,75)

%original image
t1= nexttile()
imshow(myFrameStart, [0, max(myFrameStart(:))], 'Colormap', infernoMod)
c1 = colorbar()
c1.Label.String = 'Intensity'
c1.Label.Rotation = 90
title('Sample Starting Intensity Frame', 'FontSize', 7)

% myFrame Start
t2 = nexttile()
imshow(imresize(myFrameStart, .5, 'bicubic'), [0, max(myFrameStart(:))])
colormap(infernoMod)
c2 = colorbar()
c2.Label.String = 'Intensity'
c2.Label.Rotation = 90
%ylabel(c2, 'Score','FontSize',12,'Rotation',270, 'Color', 'Black')
title('Downsampled Starting Intensity Frame: No Padding', 'FontSize', 7)

%padded image
t3 = nexttile()
startingImageNAN = myFrameStart;
startingImageNAN(startingImageNAN == 0) = nan
startingImageNAN_Pad = nanmean(cat(3, fillmissing(startingImageNAN, 'nearest', 1) , fillmissing(startingImageNAN, 'nearest', 2)), 3);
imshow(startingImageNAN_Pad, [0, max(startingImageNAN_Pad(:))])
colormap(infernoMod)
c3 = colorbar()
c3.Label.String = 'Intensity'
c3.Label.Rotation = 90
title('Padded Intensity Image', 'FontSize', 7)

%downsampled image
t4 = nexttile()
resizedPad = imresize(startingImageNAN_Pad, .5, 'bicubic')
imshow(resizedPad, [0, max(resizedPad(:))])
colormap(infernoMod)
c4 = colorbar()
c4.Label.String = 'Intensity'
c4.Label.Rotation = 90
title('Downsampled Padded Intensity Image', 'FontSize', 7)

% starting mask
t5 = nexttile()
mask = myFrameStart >0;
imshow(mask)
c5 = colorbar()
%c5.Label.String = 'Intensity'
c5.Label.Rotation = 90
title('Mask', 'FontSize', 7)

%downsampled mask
t6 = nexttile()
resizedMask = imresize(mask, .5, 'bicubic')
imshow(resizedMask)
c6 = colorbar()
%c6.Label.String = 'Intensity'
c6.Label.Rotation = 90

title('Downsampled Mask', 'FontSize', 7)

%
t7 = nexttile(t, [1,2])
properDownsample = (resizedPad .* resizedMask)
imshow(properDownsample, [0, max(myFrameStart(:))], 'Colormap', infernoMod)
title('Final Padded-Downsampled Frame', 'FontSize', 7)
c7 = colorbar()
c7.Label.String = 'Intensity'
c7.Label.Rotation = 90
%ylabel(c7, 'Intensity','FontSize', 8, 'Rotation',270, 'Color', 'Black')


set(f, 'Color', 'White')
%savePath = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_April/PlotsForFigure/Supplement/Downsampling2/04_22'
mkdir(savePath)

exportgraphics(gcf,append(savePath,'/', 'dsSup.pdf'),'Resolution',600)



x1 = 20
x2 = 21
y1 = 34;
y2 = 34;

%create a vector of coordination values at each of these instances:
bandwidth = 11;
stride = 1;
anchors = [1:stride:(181-bandwidth)]
sets = {workingMovieOri_DS, workingMovieOri_DS_noPad};

collectedVals = zeros([500,1]);
for i = 1:500 % we can save a lot of time by precomputing these for select time series...
    ts1 = zscore(randn(bandwidth, 1));
    ts2 = zscore(randn(bandwidth, 1));

    collectedVals(i) = dtw(ts1, ts2);
end


for ii = 1:2
    myMovie = sets{ii};
    for a = anchors
        tsSet1 = squeeze(myMovie(x1, y1, a:a+bandwidth));
        tsSet2 = squeeze(myMovie(x2, y2, a:a+bandwidth));
        if (sum(tsSet1 ==0 , 'all') == 0) && (sum(tsSet2 ==0, 'all') == 0)
            infoMetric_Mag = dtw(zscore(tsSet1), zscore(tsSet2));
            % infoMetricMag = infoMetric_Mag./mean(collectedVals);
            %
            zTransform = (infoMetric_Mag - mean(collectedVals(:)))./std(collectedVals(:)); % used to be var!
            % infoMetric_Mag = max(-zTransform, -2) + 2;
            infoMetric_Mag_Roll(ii,a) = max(-zTransform, 0);

        else
            infoMetric_Mag_Roll(ii,a) = nan;
        end

    end
end

winterMod = winter(400);
winterMod(1,:) = [0,0,0]

f = figure()
t = tiledlayout(1,3)
t.Title.FontName = 'Arial'

nexttile()
imshow(workingMovieOri_DS(:,:,1), [350, 400], 'Colormap', winterMod)
hold on
plot(y1, x1, 'o','MarkerFaceColor', "#0072BD", 'MarkerSize', 4, 'LineWidth', 2) % Overlay big red X's
hold on
plot(y2, x2, 'o','MarkerFaceColor', "#D95319", 'MarkerSize', 4, 'LineWidth', 2) % Overlay big red X's
title('Frame 1')

colorbar

nexttile()
imshow(workingMovieOri_DS(:,:,75), [350, 400], 'Colormap', winterMod)
hold on
plot(y1, x1, 'o','MarkerFaceColor', "#0072BD", 'MarkerSize', 4, 'LineWidth', 2) % Overlay big red X's
hold on
plot(y2, x2, 'o','MarkerFaceColor', "#D95319", 'MarkerSize', 4, 'LineWidth', 2) % Overlay big red X's
title('Frame 75')
colorbar

nexttile()
i3 = imshow(workingMovieOri_DS(:,:,150), [350, 400], 'Colormap', winterMod)
hold on
plot(y1, x1, 'o','MarkerFaceColor', "#0072BD", 'MarkerSize', 4, 'LineWidth', 2) % Overlay big red X's
hold on
plot(y2, x2, 'o','MarkerFaceColor', "#D95319", 'MarkerSize', 4, 'LineWidth', 2) % Overlay big red X's
colorbar
title('Frame 150')

set(gcf, 'Color', 'white')
set(gcf, 'Position', get(0, 'Screensize'));
exportgraphics(gcf,append(savePath,'/', 'dsSupPart1.pdf'),'Resolution',600)

f2 = figure()
t = tiledlayout(2,1)
t.Title.FontName = 'Arial'

nexttile()
hold on
plot(squeeze(workingMovieOri_DS_noPad(x1,y1,:)), 'LineWidth', 1.5)
hold on
plot(squeeze(workingMovieOri_DS_noPad(x2, y2,:)), 'LineWidth', 1.5)
annotation('arrow',[.225 .3], [.85, .77])

annotation('arrow',[.315, .39], [.85, .77])
annotation('arrow',[.425, .5], [.85, .77])
legend({'TS 1 (No Padding)', 'TS 2 (No Padding)'}, 'Location', 'eastoutside')
hold off

nexttile()
plot(squeeze(workingMovieOri_DS(x1, y1,:)), 'LineWidth', 1.5)
hold on
plot(squeeze(workingMovieOri_DS(x2, y2,:)), 'LineWidth', 1.5)
%plot(infoMetric_Mag_Roll(2,:), '--')
xlabel(t, 'Intensity')
ylabel(t, 'Frame')
legend({'TS 1 (Padding)', 'TS 2 (Padding)'}, 'Location', 'eastoutside')

set(gcf, 'Color', 'white')

exportgraphics(gcf,append(savePath,'/', 'dsSupPart2.pdf'),'Resolution',600)

