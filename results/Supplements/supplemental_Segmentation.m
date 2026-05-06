maxTimeFrame = 179;
pixelSize = .35;
pixelToSqMicron = pixelSize^2; %.1225; %(.35 * .35 = .1225) https://pmc.ncbi.nlm.nih.gov/articles/PMC7388658/
samplingInterval = 10;
sensitivitySelection = 2; %sensitivity = .75
sC = 1;
sS = 1;
numGroupAll = 9;
numGroupsAll = 9
numGroupPairs = 5;
edgeDilation = 5
dotSize = 10;
rangeCells = [5,6,7,4,8]
allLabels = {'Asef Donor', 'Cdc42 Donor', 'Rac Donor', 'Asef', 'Cdc42', 'Rac', 'RhoA', 'Vav2'}
noDonor= {'Asef', 'Cdc42', 'Rac', 'RhoA', 'Vav2'};
overlapPairs = {'Asef/Cdc42', 'Cdc42/Rac', 'Asef/Rac', 'Vav2/Rac' 'Vav2/RhoA'};
numCells_Pair = [10, 6, 14, 6, 12];

colorsAllOverlap =  [0.1422    0.3704    0.9574
    0.0251    0.8416    0.2653
    0.4211    0.7342    0.9246
    0.1841    0.5710    0.2238
    0.7258    0.1769    0.3736];
myFontSize = 14;

%% Loading Data
msgbox('Use MATLAB 2023a')
savePath = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_October/PlotsForFigure/Supplemental'

mkdir(savePath)

masterFolder = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/sourceData/DualBiosensor/NoRegistration/'
dataToAnalyze = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_March/3_27/marston_Runs MaxSize2kPActual_Sens60to75_overnight_reRefine'
cd(dataToAnalyze)
myDir = dir(dataToAnalyze)
directoryNames = {myDir.name};

directoryNamesPrune = directoryNames([find(cellfun(@(x) contains(x, 'm'), directoryNames))]);
directoryNames_MDOnly = directoryNamesPrune([find(cellfun(@(x) contains(x, 'mdMovieOnly'), directoryNamesPrune))]);
directoryNames_RollingMovie = directoryNamesPrune([find(cellfun(@(x) contains(x, 'rollingInfoMovies'), directoryNamesPrune))]);
directoryNames_MDScore = directoryNamesPrune([find(cellfun(@(x) contains(x, 'mdRefined'), directoryNamesPrune))]);

parfor i = 1:length(directoryNames_MDScore)
    i
    movieSets{i} = load(directoryNames_MDOnly{i}).movieSets_Refined;
    rollingMovie{i} = load(directoryNames_RollingMovie{i}).rollingNormMovieCollect_real;
    movieWithScore{i}= load(directoryNames_MDScore{i}).movieSets_Refined_Score;
    %movieWithScore{i} = movieWithScore{i}(:,1:10);

end

mdMoviesAll= {};
rollingInfoAll = {};
movieScoreAll= {};
for ii = 1:3:length(directoryNames_MDScore)
    ii
   % mdMoviesAll = {mdMoviesAll{:}, cat(1, movieSets{ii}, movieSets{ii+1}, movieSets{ii+2})};
    rollingInfoAll = {rollingInfoAll{:}, cat(1, rollingMovie{ii}, rollingMovie{ii+1}, rollingMovie{ii+2})};
    %movieScoreAll = {movieScoreAll{:}, cat(1, movieWithScore{ii}, movieWithScore{ii+1}, movieWithScore{ii+2})};
end

%Asef, Cdc42, Rac, RhoA, Vav


rollingInfoSetsStart = {cat(1, rollingInfoAll{1}, rollingInfoAll{7}), (rollingInfoAll{2}), (rollingInfoAll{8}), cat(1, rollingInfoAll{3}, rollingInfoAll{9}), cat(1, rollingInfoAll{4}, rollingInfoAll{5}), cat(1, rollingInfoAll{6}, rollingInfoAll{10}, rollingInfoAll{11}), rollingInfoAll{13}, cat(1, rollingInfoAll{12}, rollingInfoAll{14})};


%sampleImageSegmentation
frame = rollingInfoSetsStart{7}{1,5,1}(:,:,135);
frame_Zero = frame; %so we avoid nans...
frame_Zero(isnan(frame_Zero)) = 0;
minMDSize = 40;
maxMDSize = 4000000000;
connParam = 4;
frame(frame <= 0) = nan; % note that <1 here.... Used to be 1!!
framePad = nanmean(cat(3, fillmissing(frame,'nearest', 1) , fillmissing(frame, 'nearest', 2)), 3);
wFrame = framePad;
wFrame(isnan(framePad)) = 0; %some areas still not padded....
wFrame(isinf(framePad)) = 0;
%labelFrame = QuantizeFrameMultiSensitivity(wFrame, sensitivityRange, frame, minMDSize, maxMDSize, connParam);

quantizedImage = imbinarize(rescale(wFrame), 'adaptive', 'Sensitivity', .65);
quantizedImage = double(quantizedImage .* (frame  > 0)); % update with mask....
labelFrame  = bwlabeln(bwareafilt(quantizedImage> 0, [minMDSize, maxMDSize], connParam), connParam);

quantizedImage_NoPad = imbinarize(rescale(frame_Zero), 'adaptive', 'Sensitivity', .65);
quantizedImage_NoPad = double(quantizedImage_NoPad .* (frame_Zero  > 0)); % update with mask....
labelFrame_NoPad  = bwlabeln(bwareafilt(quantizedImage_NoPad> 0, [minMDSize, maxMDSize], connParam), connParam);

quantizedImage_GlobalOtsu = imbinarize(rescale(wFrame), 'global');
quantizedImage_GlobalOtsu = double(quantizedImage_GlobalOtsu .* (frame  > 0)); % update with mask....
labelFrame_GlobalOtsu  = bwlabeln(bwareafilt(quantizedImage_GlobalOtsu> 0, [minMDSize, maxMDSize], connParam), connParam);


savePath = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_March/PlotsForFigure/Supplements/SegmentationSupplement'
mkdir(savePath)


fig1 = figure()
t1 = tiledlayout(1,2)
nexttile()
imshow(frame_Zero, [0, max(frame_Zero(:))])
c = colorbar;
hL = ylabel(c,'Coordination');
set(hL,'Rotation',90);

colormap(inferno)
title('Information Image', 'FontName', 'Arial')
%sgtitle('Information Image')
nexttile()
imshow(frame_Zero, [0, 3])
title('Information Image: Rescaled', 'FontName', 'Arial')
c = colorbar;
hL = ylabel(c,'Coordination');
set(hL,'Rotation',90);colormap(inferno)
set(fig1, 'Color', 'White')
set(gcf, 'Position', get(0, 'Screensize'));
exportgraphics(gcf,append(savePath,'/', 'dsSupPart1.pdf'),'Resolution',600)

%title('Information Image')

colorcubeMod = colorcube();
colorcubeMod(1,:) = [0, 0, 0]
fig2 = figure()
t2 = tiledlayout(1,3)
nexttile()
imshow(labelFrame, [0, max(labelFrame(:))])
colormap(colorcubeMod)
%colorbar()
title('Segmentation', 'FontName', 'Arial')
nexttile()
imshow(labelFrame_NoPad, [0, max(labelFrame_NoPad(:))])
colormap(colorcubeMod)
%colorbar()
title('Segmentation: No Padding', 'FontName', 'Arial')
nexttile()
imshow(labelFrame_GlobalOtsu, [0, max(labelFrame_GlobalOtsu(:))])
colormap(colorcubeMod)
%colorbar()
title('Segmentation: Global Otsu', 'FontName', 'Arial')
set(fig2, 'Color', 'White')
set(gcf, 'Position', get(0, 'Screensize'));
exportgraphics(gcf,append(savePath,'/', 'dsSupPart2.pdf'),'Resolution',600)







