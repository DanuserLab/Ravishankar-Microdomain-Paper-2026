%this is derived from the 11_08 script. 

%adopted from wokring templateforGeneric Analayiss.
%same parameter, but now with updated refinement method...

for ii = 1:14
    compiledDataDir = pwd %'/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/compiledData/' %Enter path to compiled data here
    sourceFolder = append(compiledDataDir, 'raw/Figure4/startingMovies/')
    saveFolder = append(compiledDataDir, '/output/Figure4/marstonRuns/')
    %sourceFolder = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/sorceData/DualBiosensor/NoRegistration/';
    %saveFolder = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_May/5_22/marston_Runs/';
    folderSelect = ii;

    mkdir(saveFolder)
    cd(saveFolder)

    for jj = 1:3
        thirds = 1;
        fourths = 0;
        splitFolders = jj; %by default this is 0

        specialLabel = append(string(ii), '_', string(jj));

        %% Part 0.1: Define Parameters
        InitializeParameters_Marston
        sensitivityRange = [.6, .65, .7, .75];
  
        %% Part 0.2. Loading Dual Biosensor Data
        LoadWithSplitBiosensorMovies

        %% Part 0.3. Define Intervals For Slicing
        [timeAnchor, timeStart, timeInterval, bwLabel] = DefineTimeVectors(selectedTimeIntervals, stride, numFrames);
        %indexScan = 1;
        disp('note we have fixed indexScan')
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
        RefineAllMovies_Mean

        %% Save some variables of interest
        save(append(saveLabel, '_Refined_mdLabel_Length.mat'), 'movieSets_Refined', '-v7.3')
        save(append(saveLabel, '_Refined_Score_Length.mat'), 'movieSets_Refined_Score', '-v7.3')
        
        save(append(saveLabel, '_Refined_mdLabel_Mean.mat'), 'movieSets_Refined_Mean', '-v7.3')
        save(append(saveLabel, '_Refined_Score_Mean.mat'), 'movieSets_Refined_Score_Mean', '-v7.3')

        save(append(saveLabel, '_rollingInfoMovies.mat'), 'rollingNormMovieCollect_real', '-v7.3')

        save(append(saveLabel, '_Unrefine_mdLabel.mat'), 'mdMovie', '-v7.3')
        save(append(saveLabel, '_Unrefine_mdScore.mat'), 'mdMovieCompiled_Score', '-v7.3')

        clearvars -except sourceFolder saveFolder folderSelect ii
        %save(append(saveLabel, '_allData.mat'), '-v7.3')
    end
end





