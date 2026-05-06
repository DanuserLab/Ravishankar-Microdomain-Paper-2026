
%% Part 0.1: Define Parameters
myDir =  '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_March/5_22/simulations/metricResults'
mkdir(myDir)
cd(myDir)

noiseRange = [.25]; %used to be .1, .3
part = 1;

infoMetricList =  {'gc', 'xcorr', 'corr', 'ed', 'dtw', 'cheb'};
%selectedTimeIntervals = [11, 25, 50, 100] % quick and dirty.. [7, 10, 25, 50, 90, 150]; % later do 45, 90, 180
dsLevels = [.5, 1];
%selectedMetrics = [5];
%numSamples = 5; % this is the number of reruns of the same parameters that we will use....
numShuffle =  1; % for quick testing
numFrames = 181;
minMDSize = 9;
maxMDSize = 2000;
stride = 3;
connParam = 4;
pNonZero = 99.9999;
scoreMethod = 8;
percentileRange = [95, 99.9, 99.99];
spatialOverlapAllowed = .2;
gapFill = 1;
minJaccardSpatial = .5;
minStream = 15;
fillMissing= 1;
iouThresh = .5;
numMicrodomains = 10;
sensitivityRange = [.5, .6, .65];
simResizeFactor = .125;
 

%% Part 0.1 Build Simulations
fixSizeRange = [4];
timeRange = [25, 51, 75, 101];%timeRange = [101]; 
percentCutoff = 99;
cutoffRanges = [.8, 1, 1.2];

%% Part 0.2. Build Simulations
nnRangeSet = {1:3, 4:6, 7:9, 10:12, 13:15, 16:18}

%noiseRangeScan = [.25, .4, .55, .7]
%dropoutLevels = [0, .2, .4, .6];

noiseValue = .25;

for nSeg = 1:6 %length(nnRangeSet)
    count = 1;
    movieSet = {};
    movieHighlighted = {};
    simulationLabels = {};
    originalCanvas = {};
    for tt = 1: 4 %length(timeRange) %%tt incremenets on dropout levels
        for n = 1 %change here %irrelevant for this case...
            for nn = nnRangeSet{nSeg}
                [movieSet{count}, movieHighlighted{count}, movieLabels{count}] = TextureSimulation_InCell3(numMicrodomains, fixSizeRange(randi(length(fixSizeRange))),{1:timeRange(tt)}, 200, noiseValue, nn, 1, 1, 2, 2, .5, 0, simResizeFactor); %simulation paramaters to loop over

                labelsForScorePlotting(count, 1) = tt;
                labelsForScorePlotting(count,2) = n;
                labelsForScorePlotting(count, 3) = nn;

                %saveastiff(uint16(movieSet{count}), append('circle_count', string(count), 'noiseActual', string(noiseRange(n)), 'nLabel', string(nn), '_noCell.tif'));
                %saveastiff(uint16(movieLabels{count}),  append('circle_count', string(count), 'noiseLabel', string(noiseRange(n)), 'mLabel', string(nn), '_noCell.tif'));
                
                count = count + 1;
            end
        end
    end


    indexScan = 1:length(movieSet);
    startingIndexMovieSetDS = min(indexScan) - 1;
    parPoolSize = 8;
    movieSet_Clip = movieSet;

    save(append('simulationsForAnalysis_part', string(nSeg), '.mat'));
end
