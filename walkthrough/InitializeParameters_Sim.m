%% Parameters Setting for simulation movie. 

%% 
% selectedMetrics = set to the desired metric for coordination metric. For
% a list of all possible metrics see the function 'ComputeCoordination'

% dsLevels = array of integers in (0,1] that represent the chosen
% downsampling levels. 1 means no downsampling, .5 means 2:1 downsampling.
% We reccomend using at least two levels.

% selectedTimeIntervals: array of oddy integers that represent the
% bandwidths in the range (0, movieLength). 

% minMDSize: if greater than 1, indicates the minimum microdomain component size in
% pixels. If less than 1, then represents then 100 * minMDSize represents
% the minimum percentage of cell area that a microdomain component must occupy. 

% maxMDSize: if greater than 1, indicates the maximum microdomain component size in
% pixels. If less than 1, then represents then 100 * maxMDSize represents
% the maximum percentage of cell area that a microdomain component must occupy. 


%% Movie Settings 
%pNonZero: the percentage of time series values that are non zero. Lowering
% this time series will increase the number of pixels that are included at
% the analysis, but also risks the generation of artifacts. 

%myTimeRange: the frames of the movie included in the movie. -1 includes
%the whole movie

%smallGaps: trivial gas less than or equal to this value will be filled
%with interpolation

%pyramidSetting: Alternatively Use impyramid instead of imresize to define downsample
%levels

%padMethod: Metod for padding borders: 'Nearest' is the fastest and the
%default where the nearest neighbor in the x and y direction are added. 

%% Info Image Computation

% stride: The stride defines the number of frames that are skipped; i.e. a
% stride of 3 means every 3rd frame is processed. Lowering the stride may
% allow for a smoother movie at the cost of additional computaitonal time. 

%%connParam: integer - 4 indicates that the number of nearest neighbors
%%used in computing the informaiton image. 

%% Segmentation and sensitivity Parameters

% Range of sensitivity ranges that are used for segmentation of the rolling
% coordination movie. Each value will generate a seperate set of
% microdomains using the particular sensitivity value. 

% cutoff ranges: ranges of score cutoffs that are used for segmentation of
% rolling coordination movie. Each value will generate a seperate set of
%    microdomains using the particular coordination value. 
% movMedianParam: The size of the moving median filter used to smoothen the
%    segmentation before stitching. 
% minJaccardSpatial: the minimum overlap between temporally adjacent
%    microdomains for an edge to be drawn between them in the stiching process
% minStream: aka Tmin - the minimum length of a microdmain. 

%% Computational Parameters
%parPoolSize: number of workers assigned to the parallel pool in the
%information computation step.  %can adjust based on number of movies processing/movie size for computional efficiecny

% Key Parameters..

infoMetricList =  {'gc', 'xcorr', 'corr', 'ed', 'dtw'}; % list all info metrics one is interested in computing
selectedMetrics = 5;
dsLevels = [.5, 1]; 
selectedTimeIntervals = [25, 51, 101, 151];
minMDSize = 25;
maxMDSize = .9; %by default no max mD cutoff...
indexScan = 1; % select the movie (or sets of movies) to analyze...

% movie settings
pNonZero = 99.99 ;
myTimeRange = [-1]; 
gapFill = 1;
pyramidSetting = 0;
padMethod = 'Nearest';
numFrames = 181;
startingIndexMovieSetDS = 0;

%info image computation
stride = 3;
connParam = 4;

%segmentation and stitching parameters
sensitivityRange = [.5];
cutoffRanges = [.8, 1,1.2];
minJaccardSpatial = .5;
minStream = 15;
movMedianParam = 5;

%computational parameters
parPoolSize = 8;

