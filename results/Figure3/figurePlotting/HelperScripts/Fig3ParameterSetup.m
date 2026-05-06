
jetMod = jet()
jetMod(1,:) = [0,0,0];
winterMod = winter();
winterMod(1,:) = [0,0,0];
infernoMod = inferno()
infernoMod(1,:) = [0,0,0];

msgbox('Use Matlab 2023a!!!')

%sizePanelA = [190, 120]
sizePanelA = [200, 230]
sizePanelC = [190, 100]
%sizePanelE = [270, 260]
sizePanelD = [300, 300]
sizePanelH = [240, 200]
%% relevant parameters
mdIndicesForRefinePlot = [1:10]
selectedFrameRange = [50, 100, 150];
myFontSize = 7;
cellIndex = 12;
sS = 1;
sC = 3;
cutoffPlot = 1;

%set the pixel sets here..
%imtool(movieLabels{cellIndex}(:,:,100))
%pixelSets = {[49, 44], [50, 44], [55,58], [55,59],};
pixelSets = {[49, 44], [50, 44], [39,29], [39,30],};
legendSize = 14;