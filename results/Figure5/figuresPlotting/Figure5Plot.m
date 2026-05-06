compiledDataDir = pwd %'/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/compiledData/' %Enter path to compiled data here
dataToAnalyze = append(compiledDataDir, 'intermediate/Figure5')
saveFolder = append(compiledDataDir, 'output/Figure5/figure5Panels/')
masterFolder = append(compiledDataDir, 'raw/Figure5') % no trailing slash

% 
% 
% dataToAnalyze = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year25Results_May/5_23/hodgsonOptogenticResults_bw11_21_ds50_ds100'
% saveFolder = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/results/Year26Results_March/PlotsforFigure/optogenetics/'
% masterFolder = '/endosome/archive/bioinformatics/Danuser_lab/shared/microdomain/sourceData/hodgsonApril/optogenetics2/october_24Compiled/'

%% Initial Data
pixelSize = .310 %in microns per Nature Chemical Biology Paper
pixelToSqMicron = pixelSize ^2; %(.35 * .35 = .1225) https://pmc.ncbi.nlm.nih.gov/articles/PMC7388658/
samplingInterval = 7;
mkdir(saveFolder)

%% Load MDs
Figure5LoadMDs

% Panel B
Figure5PanelB

% MD Stats
Figure5ComputeMDStats

% Panel C-E
Figure5PanelCE






