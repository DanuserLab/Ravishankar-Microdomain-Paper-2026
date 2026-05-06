%sourceFolder
sourceFolder = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_March/3_26/simulations/newMetric_ds8/'
cd(sourceFolder)
listing = dir('*dtw*allData*')

%saveFolder
saveFolder = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_March/3_28/dtwSimNoEarlyStopping/'
mkdir(saveFolder)


for p = 1:6
    cd(sourceFolder)
    load(listing(p).name)
    noPruning = 1;
    ComputePrecisionStatistics

    cd(saveFolder)
    save(append('simulation_moviePart', string(p), 'metric_', 'noStopping_', infoMetricList{selectedMetrics}, string(bandwidthLabel), 'dsSetUp_', dsLabelSets{sm}, '_APStats.mat'), 'apValuesCollect')

end
%prefixToFilter


%loadEach _allData
%do PrecisionStatistics with mode = 1;
%Save the results with a new, special prefix.

