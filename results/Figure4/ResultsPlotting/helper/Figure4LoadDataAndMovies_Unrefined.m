

%% Loading Data and formatting

cd(dataToAnalyze)
myDir = dir(dataToAnalyze)
directoryNames = {myDir.name};

directoryNamesPrune = directoryNames([find(cellfun(@(x) contains(x, 'm'), directoryNames))]);
directoryNames_MDOnly = directoryNamesPrune([find(cellfun(@(x) contains(x, 'Unrefine_mdLabel'), directoryNamesPrune))]);
directoryNames_RollingMovie = directoryNamesPrune([find(cellfun(@(x) contains(x, 'rollingInfoMovies'), directoryNamesPrune))]);
directoryNames_MDScore = directoryNamesPrune([find(cellfun(@(x) contains(x, 'Unrefine_mdScore'), directoryNamesPrune))]);

parfor i = 1:length(directoryNames_MDScore)
    i
    % movieSets{i} = load(directoryNames_MDOnly{i}).movieSets_Refined;
    % rollingMovie{i} = load(directoryNames_RollingMovie{i}).rollingNormMovieCollect_real;
    % movieWithScore{i}= load(directoryNames_MDScore{i}).movieSets_Refined_Score;
    %movieWithScore{i} = movieWithScore{i}(:,1:10);


    movieSets{i} = load(directoryNames_MDOnly{i}).mdMovie;
    rollingMovie{i} = load(directoryNames_RollingMovie{i}).rollingNormMovieCollect_real;
    movieWithScore{i}= load(directoryNames_MDScore{i}).mdMovieCompiled_Score;
end

mdMoviesAll= {};
rollingInfoAll = {};
movieScoreAll= {};
for ii = 1:3:length(directoryNames_MDScore)
    ii
    mdMoviesAll = {mdMoviesAll{:}, cat(1, movieSets{ii}, movieSets{ii+1}, movieSets{ii+2})};
    rollingInfoAll = {rollingInfoAll{:}, cat(1, rollingMovie{ii}, rollingMovie{ii+1}, rollingMovie{ii+2})};
    movieScoreAll = {movieScoreAll{:}, cat(1, movieWithScore{ii}, movieWithScore{ii+1}, movieWithScore{ii+2})};
end

%Arrange in Cells By Protein
mdMovieSetsStart = {cat(1, mdMoviesAll{1}, mdMoviesAll{7}), (mdMoviesAll{2}), (mdMoviesAll{8}), cat(1, mdMoviesAll{3}, mdMoviesAll{9}), cat(1, mdMoviesAll{4}, mdMoviesAll{5}), cat(1, mdMoviesAll{6}, mdMoviesAll{10}, mdMoviesAll{11}), mdMoviesAll{13}, cat(1, mdMoviesAll{12}, mdMoviesAll{14})};
rollingInfoSetsStart = {cat(1, rollingInfoAll{1}, rollingInfoAll{7}), (rollingInfoAll{2}), (rollingInfoAll{8}), cat(1, rollingInfoAll{3}, rollingInfoAll{9}), cat(1, rollingInfoAll{4}, rollingInfoAll{5}), cat(1, rollingInfoAll{6}, rollingInfoAll{10}, rollingInfoAll{11}), rollingInfoAll{13}, cat(1, rollingInfoAll{12}, rollingInfoAll{14})};
movieScoreStart = {cat(1, movieScoreAll{1}, movieScoreAll{7}), (movieScoreAll{2}), (movieScoreAll{8}), cat(1, movieScoreAll{3}, movieScoreAll{9}), cat(1, movieScoreAll{4}, movieScoreAll{5}), cat(1, movieScoreAll{6}, movieScoreAll{10}, movieScoreAll{11}), movieScoreAll{13}, cat(1, movieScoreAll{12}, movieScoreAll{14})};

% Load Shuffled Movies

cd(shuffleDir)
listing = dir('Jaccards*')

clear shuffledMovieSet
for i = 1:(max(size(listing)))
shuffledMovieSet{i} = load(listing(i).name).jaccardVals

end 

shuffledMovieSet = cat(3,shuffledMovieSet{:})

% Load FRET
indicesToAnalyze_FRET = [3:6, 9:14]; %cdc42 - 2, rac 3, rhoa - 1 % don't bother loading donor as the FRET is only used for plotting. 
allFolders = split(genpath(masterFolder), ":");

%count the number of slahes
clear count
slashCount = cellfun(@(x) count(x, '/'), allFolders);
folderGroupSave = allFolders(find(slashCount == 12));
for i = 1:length(indicesToAnalyze_FRET)
    i
[fretMovieSet{i}, fretMovieSet_Clip{i}] = LoadAndSegMovies({folderGroupSave{indicesToAnalyze_FRET(i)}},1, -1); %need to bump by 1..

end

%Cdc42, Rac, RhoA,  Asef,  Vav
fretMovieSetsStart = {cat(2, fretMovieSet{2}, fretMovieSet{3}),cat(2, fretMovieSet{4}, fretMovieSet{6},fretMovieSet{7}), fretMovieSet{9}, cat(2, fretMovieSet{1}, fretMovieSet{5}), cat(2, fretMovieSet{8}, fretMovieSet{10})};
fretMovieSetsStart_Clip = {cat(2, fretMovieSet_Clip{2}, fretMovieSet_Clip{3}),cat(2, fretMovieSet_Clip{4}, fretMovieSet_Clip{6},fretMovieSet_Clip{7}), fretMovieSet_Clip{9}, cat(2, fretMovieSet_Clip{1}, fretMovieSet_Clip{5}), cat(2, fretMovieSet_Clip{8}, fretMovieSet_Clip{10})};

