function [myDistance, curvatureOfMD, totalEdgeProt] = FindDistanceFromEdge(mdFrame, mdID)
% 
% mdsWorking = mdMovieSets{1}{3,1,1}
% mdFrame = mdsWorking(:,:,118);
% mdID = 42;

%my Distance is the distance of a particular frame to the cell edge.
%curvature of MD tells us whether this region has positive or negative
%curvature. 

[yy_ID, xx_ID] = find(mdFrame == mdID);
%xx_Edge, yy_Edge] = find(edge(mdFrame>0));
%%%%%%%%%%%%%%%
[B, ~] = bwboundaries(mdFrame>0, 'noholes');
contour = B{1};
% 
xx_Edge = contour(:,2);
yy_Edge = contour(:,1);

%[myDistance, indexFound] = min(pdist2([xx_Edge, yy_Edge], [xx_ID, yy_ID], "euclidean", 'Smallest', 1));
[y, d] = knnsearch([xx_Edge, yy_Edge], [xx_ID, yy_ID]);

myDistance = min(d);
indexFound = y(d == min(myDistance));

sigma = 30;
xSmooth = imgaussfilt(xx_Edge, sigma);  % Smooth x-coordinates
ySmooth = imgaussfilt(yy_Edge, sigma);  % Smooth y-coordinates

dx = diff(xSmooth);
dy = diff(ySmooth);

d1x = dx;
d1y = dy;

d2x = [diff(dx); nan];
d2y = [diff(dy); nan];

%curvature = (d2x .* d1y - d2y .* d1x)./((d1x.^2 + d1y.^2).^(3/2));
curvature = (d2x .* d1y - d2y .* d1x) ./ ( (d1x.^2 + d1y.^2).^(3/2) );

curvatureUpdated = [curvature; NaN];

curvatureUpdated(curvatureUpdated >0 ) = 1;
curvatureUpdated(curvatureUpdated <0) = -1;

curvatureUpdated = smoothdata(curvatureUpdated, 5); %resmooth curvatureData vector. 
curvatureUpdated = fillmissing(curvatureUpdated, "nearest");

curvatureOfMD = median(curvatureUpdated(indexFound));
totalEdgeProt = mean(curvatureUpdated);


end