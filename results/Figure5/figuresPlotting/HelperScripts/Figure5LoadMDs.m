

%% Loading Microdomains
sC= 2;
sS = 2;
rangeLabels = ["10:20"]

cd(dataToAnalyze)
myDir = dir(dataToAnalyze)
directoryNames = {myDir.name};

directoryNamesPrune = directoryNames([find(cellfun(@(x) contains(x, 'Refined_mdLabel'), directoryNames))]);
%directoryNamesPrune2 = cellfun(@(x) replace(x, '_mdMovieOnly.mat', ''), directoryNamesPrune, 'UniformOutput', false);
directoryNamesPrune2 = cellfun(@(x) replace(x, 'Refined_mdLabel', 'rollingInfoMovies'), directoryNamesPrune, 'UniformOutput', false);
directoryNamesPrune3 = cellfun(@(x) replace(x, 'Refined_mdLabel', 'Refined_Score'), directoryNamesPrune, 'UniformOutput', false);

directoryNamesAll = directoryNames([find(cellfun(@(x) contains(x, 'all'), directoryNames))])

indicesToAnalyze = [1:4]; % we had forgotetn 6! It was there befor:)

for i = 1:length(indicesToAnalyze)
    temp = load(directoryNamesPrune{indicesToAnalyze(i)});
    movieSets{i} = temp.movieSets_Refined;

    temp2 = load(directoryNamesPrune2{i});
    rollingMovie{i} = temp2.rollingNormMovieCollect_real;
    temp3 = load(directoryNamesPrune3{i});
    movieWithScore{i}= temp3.movieSets_Refined_Score;
end

mdMovieSetsStart = movieSets;
rollingInfoSetsStart = rollingMovie;
movieScoreStart = movieWithScore;
colorSave = [0.6948    0.8 .8 ; 0.1, .75, .8];

rangeLook = 10:20
dotSize = 40;


%% Compiling the movies together

mdHolder = mdMovieSetsStart;
rollingHolder = rollingInfoSetsStart;
movieScoreHolder = movieScoreStart;

movieSetsCat{1} = cat(2,mdMovieSetsStart{1}(:,1, sC, sS), mdMovieSetsStart{2}(:,1, sC, sS));
movieSetsCat{2} = cat(2, mdMovieSetsStart{3}(:,1, sC, sS), mdMovieSetsStart{4}(:,1, sC,sS));

rollingInfoCat{1} = cat(2, rollingInfoSetsStart{1}(:,5), rollingInfoSetsStart{2}(:,5));
rollingInfoCat{2} = cat(2, rollingInfoSetsStart{3}(:,5), rollingInfoSetsStart{4}(:,5));

controlOverlap = cell2mat(arrayfun(@(x) jaccard(movieSetsCat{1}{x,1}(:,:,rangeLook) >1, movieSetsCat{1}{x,2}(:,:,rangeLook) > 1), 1:length(movieSetsCat{1}), 'UniformOutput', false))
TrioOverlap = cell2mat(arrayfun(@(x) jaccard(movieSetsCat{2}{x,1}(:,:,rangeLook)>1, movieSetsCat{2}{x,2}(:,:,rangeLook)>1), 1:length(movieSetsCat{2}), 'UniformOutput', false))
