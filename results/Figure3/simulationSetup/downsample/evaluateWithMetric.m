
myDir =  '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_March/5_22/simulations/downsamplecResults'
%mkdir(myDir)
cd(myDir)

%myList = dir *simulationsForAnalysis*
listing = dir('*simulationsForAnalysis*.mat*')
smRange = [5]

dsLevelSets = {[.5], [1], [.5, 1]};
bandwidthLabelSets = {'all'}
dsLabelSets = {'.5 Only', '1 Only', 'All'};
pyramidSetting = 0;
padMethod = 'Reflect';

sensitivityRange(3) = .65;
for p = 5:6 %length(listing)
    listing = dir('*simulationsForAnalysis*.mat*')

    load(listing(p).name)
    movMedianParam = 5;
    noPruning = 0;
    for sm = 1:length(dsLevelSets)

        %selectedTimeIntervals = timeIntervalSets{sm};
        dsLevels = dsLevelSets{sm};
        bandwidthLabel = bandwidthLabelSets{1};
        selectedMetrics = 5;
        selectedTimeIntervals = [11, 25, 51, 101];
        sensitivityRange(3) = .65;

        specialLabel = append(listing(p).name, '_', dsLabelSets(sm));
        specialLabel = replace(specialLabel, '.mat', '');
        
        %% Part 0.3. Define Intervals For Slicing
        [timeAnchor, timeStart, timeInterval, bwLabel] = DefineTimeVectors(selectedTimeIntervals, stride, numFrames);


        %% Part 0.4: Compute Slices
        workingMovieSet = ComputeWorkingMovieSet_DS(movieSet_Clip(indexScan), selectedMetrics, timeStart, timeInterval, timeAnchor, bwLabel, dsLevels, 'bicubic', gapFill, pyramidSetting, padMethod);
  
        %% Part 1.0: Compute Information Images
        delete(gcp('nocreate'))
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

        %% Save some tiffs of interest
        % mkdir(append('/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_January/1_28/run11a_noise30/', bandwidthLabel))
        % cd (append('/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_January/1_28/run11a_noise30/', bandwidthLabel))
        %
        %SaveMDMovieTIFFs
        %
        % cd('/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_January/1_28/run11a_noise30/')

        %cd('/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_February/2_2/run10p_noise25_multiPart_bw/')

        save(append('simulation_moviePart_', string(p), 'metric_', infoMetricList{selectedMetrics}, string(bandwidthLabel), 'dsSetUp_', dsLabelSets{sm},  '_mdMovieOnly.mat'), 'mdMovie', '-v7.3')
        save(append('simulation_moviePart', string(p), 'metric_', infoMetricList{selectedMetrics}, string(bandwidthLabel), 'dsSetUp_', dsLabelSets{sm}, '_allData.mat'), '-v7.3')
    
    
        ComputePrecisionStatistics

        save(append('simulation_moviePart', string(p), 'metric_', infoMetricList{selectedMetrics}, string(bandwidthLabel), 'dsSetUp_', dsLabelSets{sm}, '_APStats.mat'), 'apValuesCollect')
            %append('simulation_moviePart_', string(p), 'metric_', infoMetricList{selectedMetrics}, string(bandwidthLabel{sti}), '_APStats.mat'), 'apValuesCollect')
        clear infoImageCorrected locs edgeTable infoImageCorrected_real mdTableCutoff segmentedMovie_Cutoff

    
    end
end


