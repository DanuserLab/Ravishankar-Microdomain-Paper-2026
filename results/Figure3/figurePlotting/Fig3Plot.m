% pulled from 03_19 -- looking for better examples :)

%simVisualization_03_27_04_25.m
%% Loading Data _ standard preliminaries. 

compiledDataDir = pwd %'/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/compiledData/' %Enter path to compiled data here
savePath = append(compiledDataDir, '/output/Figure3/')
mkdir(savePath)

% clear all
% savePath = 'ENTER SAVE PATH HERE'; %/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year26Results_March/PlotsforFigure/03_03/'
% intermediatePath = 'ENTER PATH TO PROCESSED .MAT FILE HERE'; % /endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_March/3_26/simulations/newMetric_ds8/simulation_moviePart3metric_dtwdtwdsSetUp_All_allData.mat'
intermediateFile = append(compiledDataDir, 'intermediate/Figure3/PanelB_KData/simulation_moviePart3metric_dtwdtwdsSetUp_All_allData.mat')

load(intermediateFile, 'mdMovie', 'movieLabels', 'rollingNormMovieCollect_real', 'movieSet', 'segmentedMovieNoCutoff', 'segmentedMovie_Cutoff', 'movieLabels', 'rollingNormMovieCollect_real', 'mdTableNoCutoff', 'movieSets_RefinedWithConfidence', 'movieSets_Refined', 'movieSets_Refined_Score')

%% Fig 3 Parameter Setup
Fig3ParameterSetup
%% Background 
Fig3APlot

%% Example Dynamics
Fig3CPlot

%% Walkthrough Plot
Fig3D_GPlot

%% Plot Pre/Post Refinement Results
Fig3HandJPlot

%% Plot Refinement
PlotFig3I

%% Plot AP Plots
PlotFig3K_N
