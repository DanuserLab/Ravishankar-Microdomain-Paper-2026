compiledDataDir = pwd %'/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/compiledData/' %Enter path to compiled data here

saveFolder = append(compiledDataDir, 'output/Figure5/figure5Microdomains/')
masterFolder = append(compiledDataDir, 'raw/Figure5') % no trailing slash

mkdir(saveFolder)
cd(saveFolder)

folderSelectSet = [1, 1, 2, 2];
splitFolderSet = [0, 0, 0, 0]; %by default this is 0
timeRangeSet = {1:30, 31:60, 1:30, 31:60};
timeLabelSet = ['first', 'second', 'first', 'second'];

for ii = 1:4

    folderSelect = folderSelectSet(ii);
    splitFolders = splitFolderSet(ii); %by default this is 0
    timeRange = timeRangeSet{ii};
    timeLabel = timeLabelSet(ii);

    %% Part 0.1: Define Parameters
    infoMetricList =  {'gc', 'xcorr', 'corr', 'ed', 'dtw', 'dtwBoot'};
    selectedTimeIntervals = [11, 21]; %% updating
    dsLevels = [.5, 1]; % must be at least two for now..
    selectedMetrics = 5;
    minMDSize = 40;
    maxMDSize = 4000;
    stride = 3;
    connParam = 4;
    pNonZero = 99.99 ;
    scoreMethod = 8;
    percentileRange = [95, 99.9, 99.99];
    gapFill = 1;
    minJaccardSpatial = .5;
    minStream = 10;
    parPoolSize = 8;
    sensitivityRange = [.6, .65, .7]
    %cutoffRanges = [3,4,5];
    cutoffRanges = [.8, 1, 1.2]
    numFrames = 30;
    movMedianParam = 5;
    padMethod = 'Nearest';
    pyramidSetting = 0;


    %% Part 0.2. Loading Dual Biosensor Data
    allFolders = split(genpath(masterFolder), ":");

    %count the number of slahes
    clear count
    slashCount = cellfun(@(x) count(x, '/'), allFolders);
    folderGroupSave = allFolders(find(slashCount == max(slashCount(:))));

    [movieSet, movieSet_Clip] = LoadAndSegMovies({folderGroupSave{folderSelect}},1, -1);
    movieSet_Clip = cellfun(@(x) x(:,:,timeRange), movieSet_Clip, 'UniformOutput', false);

    folderGroup = {folderGroupSave{folderSelect}}

    if splitFolders == 0
        indexScan = 1:length(movieSet);

    elseif splitFolders == 1
        indexScan = 1:(floor((length(movieSet)/2)));
    elseif splitFolders == 2
        indexScan = floor((length(movieSet)/2)) + 1:(length(movieSet));
    end

    startingIndexMovieSetDS = min(indexScan) - 1;
    stagger = startingIndexMovieSetDS;
    numSamples = length(indexScan); % this is the number of reruns of the same parameters that we will use....

    saveLabel = replace(replace(folderGroupSave{folderSelect}, masterFolder, ''), '/', '_');
    if splitFolders > 0
        saveLabel = append(saveLabel,  '_', 'pt', string(splitFolders));
    end

    saveLabel = append(saveLabel, '_', timeLabel);


    %% Part 0.3. Define Intervals For Slicing
    [timeAnchor, timeStart, timeInterval, bwLabel] = DefineTimeVectors(selectedTimeIntervals, stride, numFrames);

    %% Part 0.4: Compute Slices
    workingMovieSet = ComputeWorkingMovieSet_DS(movieSet_Clip(indexScan), selectedMetrics, timeStart, timeInterval, timeAnchor, bwLabel, dsLevels, 'bicubic', gapFill, pyramidSetting, padMethod);

    %% Part 1.0: Compute Information Images
    delete(gcp('nocreate'))
    parPoolSize = 8;
    parpool(parPoolSize)
    parfor j =1:size(workingMovieSet,1)
        j
        [~, infoImageCorrected{j}, ~, locs{j}, edgeTable{j}] = ComputeCoordinationImage(workingMovieSet{j,1}, 'InfoMetric', infoMetricList{workingMovieSet{j,2}}, 'PercentageNonZero', pNonZero, 'InterpolateZeros', 0);
    end

    %% Part 2 Make Information Movies
    %MakeInfoMovies_SepNorm
    MakeInfoMovies

    %% Part 3 Segment Information Movies and Threshold
    segmentInfoMoviesAll

    %% Part 4 Stitch Information Movies
    StichAllMovies

    %% Refine All Movies
    RefineAllMovies

    save(append(saveLabel, '_Refined_mdLabel.mat'), 'movieSets_Refined', '-v7.3')
    save(append(saveLabel, '_Refined_Score.mat'), 'movieSets_Refined_Score', '-v7.3')
    save(append(saveLabel, '_rollingInfoMovies.mat'), 'rollingNormMovieCollect_real', '-v7.3')

    save(append(saveLabel, '_Unrefine_mdLabel.mat'), 'mdMovie', '-v7.3')
    save(append(saveLabel, '_Unrefine_mdScore.mat'), 'mdMovieCompiled_Score', '-v7.3')

    clearvars -except saveFolder masterFolder folderSelectSet splitFolderSet timeRangeSet timeLabelSet
end




