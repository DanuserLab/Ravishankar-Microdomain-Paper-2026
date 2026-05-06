%% to change based on part of dataset

%% Part 0.1: Define Parameters
myDir =  '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_March/5_22/simulations/bandwidth'
mkdir(myDir)
cd(myDir)

noiseRange = [.25]; %used to be .1, .3
part = 1;

infoMetricList =  {'gc', 'xcorr', 'corr', 'ed', 'dtw', 'frob'};
dsLevels = [.5, 1];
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

fixSizeRange = [5];
percentCutoff = 99;
cutoffRanges = [.8, 1, 1.2];


%% Part 0.2. Build Simulations
nnRangeSet = {1:3, 4:6, 7:9, 10:12, 13:15, 16:18}

%noiseRangeScan = [.25, .4, .55, .7]

%dropoutLevels = [.25, .35, .45, .55];
timeRange = {25, 51, 75, 101}
noiseValue = .25;

for nSeg = 1:6 %length(nnRangeSet)
    count = 1;
    movieSet = {};
    movieHighlighted = {};
    simulationLabels = {};
    originalCanvas = {};
    for tt = 1: length(timeRange) %%tt incremenets on dropout levels
        for n = 1 %change here %irrelevant for this case...
            for nn = nnRangeSet{nSeg}
                [movieSet{count}, movieHighlighted{count}, movieLabels{count}] = TextureSimulation_InCell3(numMicrodomains, fixSizeRange, {1:timeRange{tt}}, 200, noiseValue, nn, 1, 1, 2, 2, .5, 0, .125); %simulation paramaters to loop over

                labelsForScorePlotting(count, 1) = tt;
                labelsForScorePlotting(count,2) = n;
                labelsForScorePlotting(count, 3) = nn;

                saveastiff(uint16(movieSet{count}), append('circle_count', string(count), 'noiseActual', string(noiseRange(n)), 'nLabel', string(nn), '_noCell.tif'));
                saveastiff(uint16(movieLabels{count}),  append('circle_count', string(count), 'noiseLabel', string(noiseRange(n)), 'mLabel', string(nn), '_noCell.tif'));
                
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


%disp('If you get warning, make sure that you cleared before proceeding...')







