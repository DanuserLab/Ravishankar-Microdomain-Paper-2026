%% Part 0 - Parameter Setup

compiledDataDir = pwd %'/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/compiledData/' %Enter path to compiled data here
masterFolder = append(compiledDataDir, 'raw/Figure4/startingMovies/')
dataToAnalyze = append(compiledDataDir, 'intermediate/Figure4/marston_Runs_SuppAR1/AR1/')
shuffleDir = append(compiledDataDir, 'intermediate/Figure4/marston_Runs_shuffles/') %shuffling not used. 
saveFolder = append(compiledDataDir, '/output/Figure4/marstonFigurePanels/')

msgbox('Use MATLAB 2023a')
savePath = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year26Results_March/PlotsForFigure/Figure4/03_08_ChangePointLength'
mkdir(savePath)
% 
% masterFolder = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/sourceData/DualBiosensor/NoRegistration/'
% dataToAnalyze = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_May/5_22/marston_Runs/'
% shuffleDir = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_May/5_22/marston_Runs_shuffles/'

%% Setup and Computation
Figure4ParameterSetup
Figure4LoadDataAndMovies
Figure4StatComputation

%% MD Visualization
PlotFigure4B 
PlotFigure4Supplement

%% Single Channel Statistics
PlotFigure4C
Figure4StatsPlotSupplement

%% Edge Occupancy
PlotFigure4D

%% Shuffle Analysis
PlotFigure4E

%% Jaccard Analysis
PlotFigure4F

%% Supplemental Movies
PlotSupplementalMovies