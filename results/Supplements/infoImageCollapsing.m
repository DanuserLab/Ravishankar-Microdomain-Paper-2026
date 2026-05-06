compiledDataDir = pwd %'/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/compiledData/' %Enter path to compiled data here
sourceFolder = append(compiledDataDir, 'raw/Figure4/startingMovies/')
saveFolder = append(compiledDataDir, 'results/IntegrationExample')
%sourceFolder = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/sourceData/DualBiosensor/NoRegistration';

% saveFolder =  '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_October/PlotsForFigure/Supplements/IntegrationSupplement'

folderSelect = 1;
splitFolders = 1; %by default this is 0

mkdir(saveFolder)
cd(saveFolder)
thirds=1;
pyramid = 0;
padMethod = 'Nearest';

%% Part 0.1: Define Parameters
InitializeParameters_Marston
dsLevels = [.125, .25]; % must be at least two for now..
sensitivityRange = [.4, .5, .6];
%cutoffRanges = [.8, 1, 1.2]
cutoffRanges = [1, 1.2, 2.4];
fourths = 0;
%% Part 0.2. Loading Dual Biosensor Data
LoadWithSplitBiosensorMovies

%% Part 0.3. Define Intervals For Slicing
[timeAnchor, timeStart, timeInterval, bwLabel] = DefineTimeVectors(selectedTimeIntervals, stride, numFrames);

%% Part 0.4: Compute Slices
%workingMovieSet = ComputeWorkingMovieSet_DS(movieSet_Clip(indexScan), selectedMetrics, numShuffle, timeStart, timeInterval, timeAnchor, bwLabel, pNonZero, dsLevels, 'bicubic', gapFill, 'fillNoise', pyramid, 'Nearest');
workingMovieSet = ComputeWorkingMovieSet_DS(movieSet_Clip(indexScan), selectedMetrics, timeStart, timeInterval, timeAnchor, bwLabel, dsLevels, 'bicubic', gapFill, pyramidSetting, padMethod);

%% Part 1.0: Compute Information Images
delete(gcp('nocreate'))
parPoolSize = 8;
parpool(parPoolSize)
parfor j =1:size(workingMovieSet,1)
    j
    [~, infoImageCorrected{j}, ~, locs{j}, edgeTable{j}] = ComputeCoordinationImage(workingMovieSet{j,1}, 'InfoMetric', infoMetricList{workingMovieSet{j,2}}, 'PercentageNonZero', pNonZero, 'InterpolateZeros', 0);
end


debugData = 1;
%% Make Information Movies
%MakeInfoMovies_SepNorm
MakeInfoMovies


%% collect movie of interest...
%take previosu parts including upsampleImage from MakeInfoMovies_SEpNorm

targetFrame = 100;
for cellIndex = 1:size(infoImageCorrected_real, 1)
    count = 1;
    for k = 1:size(infoImageCorrected_real, 2)
        rollingInfoMovie = double(movieSet_Clip{cellIndex+startingIndexMovieSetDS}>0);
        rollingCountMovie = double(movieSet_Clip{cellIndex+startingIndexMovieSetDS}>0);
        for t = 1:size(infoImageCorrected_real,3)
            for s = 1:size(infoImageCorrected_real, 4)
                for d = 1:size(infoImageCorrected_real, 5)
                    if isempty(infoImageCorrected_real{cellIndex,k,t,s,d}) == false
                        intervalOfInterest = (t-floor((selectedTimeIntervals(s))/2)):(t+floor(selectedTimeIntervals(s)/2));
                        if ismember(targetFrame, intervalOfInterest)
                        rollingInfoMovie(:,:,intervalOfInterest) = rollingInfoMovie(:,:,intervalOfInterest) + repmat(upsampleImage{cellIndex,k,t,s,d}, [1,1, length(intervalOfInterest)]);
                        rollingCountMovie(:,:,intervalOfInterest) = rollingCountMovie(:,:,intervalOfInterest) + repmat(imfill(upsampleImage{cellIndex,k,t,s,d} > 0, 'holes'), [1, 1, length(intervalOfInterest)]);
                        collectedImages{cellIndex, count} = infoImageCorrected_real{cellIndex,k,t,s,d};
                        collectedImages_indices{cellIndex, count} = [cellIndex, k, t,s, d];
                        count = count + 1;
                        end
                end
            end
        end
        %rollingInfoMovieCollect_real{cellIndex, k} = rollingInfoMovie;
        %rollingCountMovieCollect_real{cellIndex, k} = rollingCountMovie;
        rollingCoordMovieNumerator{cellIndex, k, 1} = rollingInfoMovie;
       % rollingNormMovieCollect_real{cellIndex, k,1} = rollingInfoMovie./rollingCountMovie;
        rollingCountMovieCollect_real{cellIndex, k,1} = rollingCountMovie;
        properDivider = rollingCountMovie - 1;
        properDivider(properDivider <= 1) = 1;
        rollingNormMovieCollect_real{cellIndex, k,1} = (rollingInfoMovie) .* (rollingCountMovie > 1) ./properDivider;

    end
    end
end


cellIndex = 3;

image1 = infoImageCorrected_real{cellIndex,5,99,1,1}
image2 = infoImageCorrected_real{cellIndex,5,100,2,1};
image3 = infoImageCorrected_real{cellIndex,5,101,3,1};
image4 = infoImageCorrected_real{cellIndex,5,100,4,1};

image5 = infoImageCorrected_real{cellIndex,5,99,1,2}
image6 = infoImageCorrected_real{cellIndex,5,100,2,2};
image7 = infoImageCorrected_real{cellIndex,5,101,3,2};
image8 = infoImageCorrected_real{cellIndex,5,100,4,2};

imageSet = {image1, image2, image3, image4, image5, image6, image7, image8};
dsLabels = cat(1, repmat({'DS Level 8:1'}, [4,1]), repmat({'DS Level 4:1'}, [4,1]))
bwLabels = {'BW 11', 'BW 25', 'BW 50', 'BW 90', 'BW 11', 'BW 25', 'BW 50', 'BW 90'}
rangeVals = [0,14];
%%
fig2Sup = figure()
infernoMod = inferno()
infernoMod(1,:) = [0,0,0]
tiledlayout(2,4)
for ii = 1:8
    nexttile()
    imshow(imageSet{ii}, [rangeVals(1) rangeVals(2)])
    colormap(infernoMod)
    c = colorbar;
    hL = ylabel(c,'Coordination');
    set(hL,'Rotation',90);
    title(append(bwLabels{ii}, ' ', dsLabels{ii}))
end


set(fig2Sup, 'Color', 'white')
%%

summerMod = summer(100)
summerMod(1,:) = [0,0,0]

%figSup_2 = figure()
%tiledlayout(2,3)

frameOfInterest = [50, 100];

summerMod = summer()
summerMod(1,:) = [0,0,0]

figSup_2 = figure()
t = tiledlayout(2,3)
ylabel(t,'Frame 100                                       Frame 10')

nexttile()
imshow(rollingCoordMovieNumerator{cellIndex,5,1}(:,:,frameOfInterest(1)), [0, 1000])
colormap(infernoMod)
c = colorbar;
hL = ylabel(c,'Sum Over All Contributing Images', 'FontSize', 8);
set(hL,'Rotation',90);
title('   Sum Over All Coordination Images')
set(figSup_2, 'Color', 'white')

ax2= nexttile()
imshow(rollingCountMovieCollect_real{cellIndex,5,1}(:,:,frameOfInterest(1)), [0 120])
colormap(ax2, summerMod)
%h.colormap = (summerMod)
c = colorbar;
hL = ylabel(c,'Number of Contributing Images', 'FontSize' , 8);
set(hL,'Rotation',90);
title('# of Contributing Coordination Images')
set(figSup_2, 'Color', 'white')

ax3 = nexttile()
imshow(rollingNormMovieCollect_real{cellIndex,5,1}(:,:,frameOfInterest(1)), [rangeVals(1) rangeVals(2)])
colormap(ax3, infernoMod)
c = colorbar;
hL = ylabel(c,'Composite Coordination', 'FontSize', 8);
set(hL,'Rotation',90);
title('   Composite Coordination Image')


ax4 = nexttile()
imshow(rollingCoordMovieNumerator{cellIndex,5,1}(:,:,frameOfInterest(2)), [0, 1000])
colormap(ax4, infernoMod)
c = colorbar;
hL = ylabel(c,'Sum Over All Contributing Images', 'FontSize', 8);
set(hL,'Rotation',90);
%title('Sum Over All Coordination Images')
%set(figSup_2, 'Color', 'white')

ax5 = nexttile()
imshow(rollingCountMovieCollect_real{cellIndex,5,1}(:,:,frameOfInterest(2)), [0 110])
colormap(ax5, summerMod)
%h.colormap = (summerMod)
c = colorbar;
hL = ylabel(c,'Number of Contributing Images', 'FontSize', 8);
set(hL,'Rotation',90);
%title('# of Contributing Coordination Images')
%set(figSup_2, 'Color', 'white')

ax6 = nexttile()
imshow(rollingNormMovieCollect_real{cellIndex,5,1}(:,:,frameOfInterest(2)), [rangeVals(1) rangeVals(2)])
colormap(ax6, infernoMod)
c = colorbar;
hL = ylabel(c,'Composite Coordination', 'FontSize', 8);
set(hL,'Rotation',90);
%title('Composite Coordination Image')
set(figSup_2, 'Color', 'white')

exportgraphics(gcf,append(saveFolder,'/', 'dsIntegration.pdf'),'Resolution',600)






