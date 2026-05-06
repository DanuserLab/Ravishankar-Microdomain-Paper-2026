%% Initialize Parameters
%We reccomended using Mtlab(2023a) for optimal visualization(step
%6) 
msgbox('optimal in MATLAB 203a')

compiledDataDir =  pwd % '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/compiledData/' % Enter path to compiled data here
pathToData = append(compiledDataDir, 'raw/DataForWalkthrough/simulation/sampleMovieForSimulation.mat') 
savePath = append(compiledDataDir, 'output/Walkthrough/Simulation/')

%change to SavePath
mkdir(savePath)
load(pathToData)

InitializeParameters_Sim

%% Part 0.1 Define Intervals and 
[timeAnchor, timeStart, timeInterval, bwLabel] = DefineTimeVectors(selectedTimeIntervals, stride, numFrames);

%% Part 0.2 Define Sliced Movies for Information Computation
workingMovieSet = ComputeWorkingMovieSet_DS(movieSet(indexScan), selectedMetrics, timeStart, timeInterval, timeAnchor, bwLabel, dsLevels, 'bicubic', gapFill, pyramidSetting, padMethod);

%% Part 1.0: Compute Information Images
delete(gcp('nocreate'))
parpool(parPoolSize)
parfor j =1:size(workingMovieSet,1)
    j
    [~, infoImageCorrected{j}, ~, locs{j}, edgeTable{j}] = ComputeCoordinationImage(workingMovieSet{j,1}, 'InfoMetric', infoMetricList{workingMovieSet{j,2}}, 'PercentageNonZero', pNonZero, 'InterpolateZeros', 0);
end

%% Part 2 Make Information Movies
MakeInfoMovies

%% Part 3 Segment Information Movies and Threshold
segmentInfoMoviesAll

%% Part 4 Stitch Information Movies
StichAllMovies

%% Part 5 Refine All Movies
RefineAllMovies

%% Save Results
cd (savePath)
save 'simWorkspace.mat'
