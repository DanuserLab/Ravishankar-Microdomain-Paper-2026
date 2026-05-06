f = figure()
tiledlayout(1,2)
nexttile()

%pixelSets = {[80,80], [81,80], [135, 55], [135, 54]};
myTimePoints = find((squeeze(movieLabels{cellIndex}(pixelSets{3}(1),pixelSets{3}(2),:))));
t1 = (min(myTimePoints));
tEnd = max(myTimePoints);
movieExample = movieSet{cellIndex};
hold on
plot(squeeze(movieExample(pixelSets{3}(1), pixelSets{3}(2), :)), 'Color',[0 0.4470 0.7410]	 )
hold on
plot(squeeze(movieExample(pixelSets{4}(1), pixelSets{4}(2),:)), 'Color', [0.2 0.6470 0.9410]	)
xlabel('Frame', 'FontName', 'Arial', 'FontSize', myFontSize)
ylabel('Intensity', 'FontName', 'Arial', 'FontSize', myFontSize)
patch([t1 tEnd tEnd t1], [min(ylim) min(ylim) max(ylim)*[1 1]], [0.8 0.8 0.8], 'FaceAlpha', .3, 'EdgeColor', 'none')
l2  = legend('Background Signal 1', 'Background Signal 2', 'FontSize', myFontSize-1, 'FontName', 'Arial', 'Location', 'southoutside')

nexttile()
plot(squeeze(movieExample(pixelSets{1}(1), pixelSets{1}(2),:)), 'Color', [0, 0, 0])
hold on
plot(squeeze(movieExample(pixelSets{2}(1), pixelSets{2}(2),:)), 'Color', [.5, .5, .5])
hold on
xlabel('Frame', 'FontName', 'Arial', 'FontSize', myFontSize)
ylabel('Intensity', 'FontName', 'Arial', 'FontSize', myFontSize)
l1 = legend('MD Signal 1', 'MD Signal 2', 'FontSize', myFontSize-1, 'FontName', 'Arial', 'Location', 'southoutside')

set(f, 'Color' ,'w')
set(f, 'Units', 'Points')
f.Position = [1,1, sizePanelC(1), sizePanelC(2)]
ax = findall(f,'Type','axes'); 
set(ax,'Box','off');

exportgraphics(f,append(savePath,'/', 'Figure3C.pdf'),'Resolution',600)