%% Initialize Parameters
msgbox('optimal visualization in MATLAB 2023a')
% If tifs appear compressed, can switch to MATLAB 2023b. 

compiledDataDir = pwd %'/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/compiledData/' %Enter path to compiled data here

sourceFolder = append(compiledDataDir, 'raw/DataForWalkthrough/marstonExample') 
savePath = append(compiledDataDir, 'output/Walkthrough/Marston/')
mkdir(savePath)
InitializeParameters_Marston

%% Part 0
folderSelect = 1
myTimeRange = -1;
indexScan = 1;
splitFolders = 0;
LoadBiosensorMovies

%% Part 0.1 Define Intervals and 
[timeAnchor, timeStart, timeInterval, bwLabel] = DefineTimeVectors(selectedTimeIntervals, stride, numFrames);

%% Part 0.2 Define Sliced Movies for Information Computation
workingMovieSet = ComputeWorkingMovieSet_DS(movieSet_Clip(indexScan), selectedMetrics, timeStart, timeInterval, timeAnchor, bwLabel, dsLevels, 'bicubic', gapFill, pyramidSetting, padMethod);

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

cd (savePath)
clear movieSets_RefinedWithConfidence
save 'simWorkspace.mat' 



% %% Part 6 Visualize Simulation Movie
% cellSetToPlot = 1;
% mkdir(savePath)
% VisualizeMarstonMovie

