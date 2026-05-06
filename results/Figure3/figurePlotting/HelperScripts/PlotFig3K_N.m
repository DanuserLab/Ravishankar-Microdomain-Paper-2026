
myFig =figure()
legendSize = 6;
labelSize = 7;
myFontSize = 7;
legendLocation = 'southoutside'

tiledlayout(2,2, "TileSpacing","compact")
%nexttile()
plotMetricTile
nexttile()
plotEarlyStoppingTile

nexttile()
plotBandwidthTile

nexttile()
plotDownsampling

exportgraphics(myFig,append(savePath,'/', 'PanelsK_N_APsCollect.pdf'),'Resolution',600)
