function [mdMovieCompiled, mdMovieCompiled_Score, streamScores, graphCollection, mdMoviePreCut] = StichMD(mdTable, oriMovie, cutoffJaccard, minStream)

%% Preliminary Setup

movieSize = size(oriMovie);
count = 1;
mdMovieCompiled = zeros(movieSize);
mdMovieCompiled_Score = zeros(movieSize);
%mdMovieCompiled_Downsample = zeros(movieSize);
streamScores = [];
selectedNodesCollection = {};
selectedNodesCollection_Names = {};
jaccardMatrix = zeros(size(mdTable,1), size(mdTable,1));
pixelOverlapMatrix = zeros(size(mdTable,1), size(mdTable,1));

%% Make a matrix that defines whether one microdomain is right before the next one in time. 
timeContigMatrix = zeros(size(mdTable,1), size(mdTable,1));
for i = 1:size(mdTable,1) %1:(size(mdTable,1)-1)
    i;
    for j = 1:size(mdTable,1) %1:size(mdTable,1)-1 %i+1:size(mdTable,1)
        timeContigMatrix(i,j) = (mdTable{i,3} + 1) == mdTable{j,3};
    end
end

%% Define a 2nd matrix where we the entry s defined by the Jaccard; Only bother doing this is the time contig matrix is nonzero, as this saves time...

for i = 1:size(mdTable,1)
    for j = 1:size(mdTable,1)
        if timeContigMatrix(i,j) > 0 % clumsy..can optimize...
            jaccardMatrix(i,j) = jaccard(mdTable{i,2}, mdTable{j,2});

        end
    end
end

%% Define a Jaccard wTime matrix where we apply the cutoff..
jaccardWTime = jaccardMatrix .* timeContigMatrix; % vestigal. 
jaccardWTime = jaccardWTime .* (jaccardWTime > cutoffJaccard); %prune very low jaccards - basically consider them not connected...
connectedWTime = jaccardWTime > 0;

%These are our two key matrices. The first quantifies the amount of overlap
%between two microdomains. 
%Meanwhile, the second connectedWTime tells is if any two
%microdomains are connected whatsoever in space and time. It will from the
%graph that decides if two microdomains are pruned

%% Define two graphs - one where the weight is based on the Jaccard, the connectivity based on the binary. 
myNames = arrayfun(@(x) append('C', string(x)), 1:size(jaccardWTime,1)); % prune the names. 
g = digraph(-jaccardWTime, myNames); % we negate because we are going to find the 'shortest path'. So the lower the value the better.
gConn = digraph(connectedWTime, myNames);
graphIntermediate{1} = g;
p= plot(g, 'LineWidth', (-g.Edges.Weight))

% Define matrices/vectors for the stitching procedure. 
idUpdated = repmat(1, [max(size(g.Nodes)), 1]);
[toCutXX, toCutYY] = find(connectedWTime);
pixelOverlapWTime_Cut = jaccardWTime;
connectedWTime_Cut = connectedWTime;

%% I don't this is strictly necessary except for pathological cases
for i = 1:size(toCutXX)
    if idUpdated(toCutXX(i)) ~= idUpdated(toCutYY(i))
        pixelOverlapWTime_Cut(toCutXX(i), toCutYY(i)) = 0;
        connectedWTime_Cut(toCutXX(i), toCutYY(i)) = 0; %this was forgotten before... and as a result we always yanked this when they shouldn't have been yanked:)
        
    end
end

g = digraph(-pixelOverlapWTime_Cut, myNames); % we negate because we are going to find the 'shortest path'. So the lower the value the better.
gConn = digraph(connectedWTime_Cut, myNames);


%% Remove the singletons and streams of less than size min stream to the list immediately.
[bin,binsize] = conncomp(gConn,'Type','weak');
idx = binsize(bin) >= minStream;

%prune singletons from both graphs...
gConn = subgraph(gConn, idx);
g = subgraph(g, idx);
graphCollection{1} = g;

%% Find all Parent and Child Nodes (Child Nodes Are Terminal Nodes)
parentNodes = find(arrayfun(@(x) isempty(inedges(g,x)) == 1, 1:numnodes(g), 'UniformOutput', true));
childNodes = find(arrayfun(@(x) isempty(outedges(g,x)) == 1, 1:numnodes(g), 'UniformOutput', true));

% define the flow matrix -- not the presence of -inf which means there is no path...
for i = 1:length(parentNodes)
    for j = 1:length(childNodes)
        if (parentNodes(i) ~= childNodes(j)) %ensure thatwe don't try to find flow between singletons...though in theory they should be pruned by now
            [~, d] = shortestpath(g, parentNodes(i), childNodes(j)); %  d is the path score; inf means that no path is found
            flowMatrix(i,j) =  -d; % to score the strength of the path, we negate this value (higher is better)
        end
    end
end


if length(parentNodes) > 0 %check that parent Nodes actually exist - otherwise stiching procedure not applicable. 
    
    while max(flowMatrix(:) > 0)    %% So long as the flow matrix has non zero elements find the best flow, remove all those nodes, and recompute the flow matrix 
        
        count
        
        %finding the best flow
        [pBest, cBest] = find(flowMatrix == max(flowMatrix(:)));
        pBestFlow = parentNodes(pBest(1)); % in case of ties...pick first
        cBestFlow = childNodes(cBest(1)); %in case of ties..pick first 

        [selectedNodes, distanceCompiled{count}] = shortestpath(g, pBestFlow, cBestFlow);
        [bins] = conncomp(gConn, 'Type', 'Weak'); 
        
        %keep track of these as these will be used in the labelling later!
        selectedNodesCollection{count} = selectedNodes;
        selectedNodesCollection_Names{count} = gConn.Nodes([selectedNodes],:); %retrieve the nodes names - these are fixed and will not change when we update the graph.
        
        %remove nodes, store the pre singleton removed graph 
        gConn = rmnode(gConn, selectedNodes); %
        g = rmnode(g, selectedNodes);%
        %graphIntermediate{count+1} = g; can uncomment to step through
        %process
        
        %save the singleton removed graph
        [bin,binsize] = conncomp(gConn,'Type','weak');
        idx = binsize(bin) >= minStream;
        gConn = subgraph(gConn, idx);
        g = subgraph(g, idx);
        graphCollection{count+1} = g;
        
        %% Intiailize the process again; i.e. recompute the flow matrix.
        flowMatrix = zeros(numnodes(g), numnodes(g));
        %redo with new graph...
        parentNodes = find(arrayfun(@(x) isempty(inedges(g,x)) == 1, 1:numnodes(g), 'UniformOutput', true));
        childNodes = find(arrayfun(@(x) isempty(outedges(g,x)) == 1, 1:numnodes(g), 'UniformOutput', true));
        
        for i = 1:length(parentNodes)
            for j = 1:length(childNodes)
                if (parentNodes(i) ~= childNodes(j)) %sometimes we get singletons...
                    %flowMatrix(i,j) = maxflow(g, parentNodes(i), childNodes(j));
                    [~, d] = shortestpath(g, parentNodes(i), childNodes(j));
                    flowMatrix(i,j) =  -d;
                end
            end
        end
        
        count = count + 1;
        
    end
end
    
   
%% Here we compile a label movie and a score movie from the stiching output
scoreMD = {};
for i= 1:length(selectedNodesCollection_Names)
    i
    tempNames = table2array(selectedNodesCollection_Names{i});
    valuesOfInterest = cellfun(@(x) str2num(strrep((x), "C", "")), tempNames);
    timeIndices = [cell2mat(mdTable(valuesOfInterest,3))]; % adding the endpoint...

    for j = 1:(length(valuesOfInterest))
        idx = valuesOfInterest(j);
        mdMovieCompiled(:,:,timeIndices(j)) = repmat(i .* mdTable{idx,2}, 1) + mdMovieCompiled(:,:,timeIndices(j));
        mdMovieCompiled_Score(:,:,timeIndices(j)) = repmat(mdTable{idx,1} .* mdTable{idx,2}, 1) + mdMovieCompiled_Score(:,:,timeIndices(j));
    
        scoreMD{i,j} = mdTable{idx,1}; 
    end
end


%mdMovieCompiled = mdMovieCompiled + (oriMovie > 0); %shift so that the values are usable for downstream (in real cells 0 is not cell, 1 is cell but no md, and so on are mds).
mdMoviePreCut = double(mdMovieCompiled);
mdMovieCompiled = double(mdMovieCompiled .* (double(oriMovie>0) + (mdMovieCompiled>0) >0)) + double((oriMovie>0) + (mdMovieCompiled>0)>0); % mask away any md not in cell + add background mak
mdMovieCompiled_Score = double(mdMovieCompiled_Score .* double(oriMovie>0)) + double(oriMovie>0);


end
