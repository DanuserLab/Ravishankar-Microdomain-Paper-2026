myDir =  '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_March/5_22/simulations/metricResults'
%mkdir(myDir)
cd(myDir)

%myList = dir *simulationsForAnalysis*
listing = dir('*simulationsForAnalysis*.mat*')
smRange = [5]

%dsLevelSets = {[.5 1], [.5], [1]};
selectedMetricSet = {3, 6, 5}
bandwidthLabelSets = {'corr', 'cheb', 'dtw'}
dsLabelSets = {'All', 'All', 'All'};
pyramidSetting = 0;
padMethod = 'Reflect';

sensitivityRange(3) = .65;
for p = 5:6
    listing = dir('*simulationsForAnalysis*.mat*')

    load(listing(p).name)
    movMedianParam = 5;

    for sm = 1:length(selectedMetricSet)

        %selectedTimeIntervals = timeIntervalSets{sm};
        dsLevels = [.5, 1];
        bandwidthLabel = bandwidthLabelSets{sm};
        selectedMetrics = selectedMetricSet{sm};
        selectedTimeIntervals = [11, 25, 51, 101];
        infoMetricList{6} = 'cheb'
        sensitivityRange(3) = .65;
        noPruning = 0;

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

        %% Part 5 Refine All Movies
        RefineAllMovies

        save(append('simulation_moviePart_', string(p), 'metric_', infoMetricList{selectedMetrics}, string(bandwidthLabel), 'dsSetUp_', dsLabelSets{sm},  '_mdMovieOnly.mat'), 'mdMovie', '-v7.3')
        save(append('simulation_moviePart', string(p), 'metric_', infoMetricList{selectedMetrics}, string(bandwidthLabel), 'dsSetUp_', dsLabelSets{sm}, '_allData.mat'), '-v7.3')
    
       
        ComputePrecisionStatistics

        save(append('simulation_moviePart', string(p), 'metric_', infoMetricList{selectedMetrics}, string(bandwidthLabel), 'dsSetUp_', dsLabelSets{sm}, '_APStats.mat'), 'apValuesCollect')
            %append('simulation_moviePart_', string(p), 'metric_', infoMetricList{selectedMetrics}, string(bandwidthLabel{sti}), '_APStats.mat'), 'apValuesCollect')
        clear infoImageCorrected locs edgeTable infoImageCorrected_real infoImageCorrected_S mdTableCutoff segmentedMovie_Cutoff

    
    end
end

