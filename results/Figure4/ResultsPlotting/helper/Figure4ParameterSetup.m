
% imaging parameters 
pixelSize = .35;
pixelToSqMicron = pixelSize^2; %.1225; %(.35 * .35 = .1225) https://pmc.ncbi.nlm.nih.gov/articles/PMC7388658/
samplingInterval = 10;
sensitivitySelection = 2; %sensitivity = .75
sC = 1; % only 1 
pixelCutoff = 7;
edgeDilation = 5;

%dataParameters
overlapPairs = {'Asef/Cdc42', 'Cdc42/Rac', 'Asef/Rac', 'Vav2/Rac' 'Vav2/RhoA'};
numCells_Pair = [10, 6, 14, 6, 12];
numGroupPairs = length(numCells_Pair);

numGroupAll = 9;
numGroupsAll = 9;
allLabels = {'Asef Donor', 'Cdc42 Donor', 'Rac Donor', 'Asef', 'Cdc42', 'Rac', 'RhoA', 'Vav2'};
noDonor= {'Asef', 'Cdc42', 'Rac', 'RhoA', 'Vav2'};

%plotting parameters
colorsAllOverlap =  [0.1422    0.3704    0.9574
    0.0251    0.8416    0.2653
    0.4211    0.7342    0.9246
    0.1841    0.5710    0.2238
    0.7258    0.1769    0.3736];
dotSize = 4;
myFontSize = 7;

yLabelSet = {['Whole Cell', newline, 'Jaccard'], ['Edge Level 2' newline,  'Jaccard'],  ['Edge Level 1', newline, 'Jaccard']};
edgeDilationLevels = [7,3];