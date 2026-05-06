function [resizedImage, resizedImageNoPad] = imresize_PadBorder(startingImage, scale, dsMethod, padMethod, backgroundValue)

%the purpose of this function is to make a version of imresize that doesn't
%have a decay artifact at the border. In theory one might try to put nans
%insstead of zeros but the problem here is that a bunch of points gets lost
%and this becomes a big deal if we are interested in the edge of the cell.
%so what we do here is pad our startingImage with nearest neighbor fills in
%the x and y direction and resize on this. This leads to a much more stable
%border; or at least one much better than what we would get with 0s. 

%input: starting image where the background is 0s: todo - make version for
%nans as background
%and scale

%dsMethod are the methods used by resize - 'bicubic' is the best..

%basically inputs are same as imresize. 
% startingImage = tempToShow;
% scale = [size(movieSet_Clip{cellIndex+startingIndexMovieSetDS}, 1), size(movieSet_Clip{cellIndex+startingIndexMovieSetDS}, 2)];
% padMethod = 'Reflect';
% dsMethod = 'bicubic';
% bug when we try to pad an image alread oy

smallGapSize = 8;
if strcmp (backgroundValue, 'nan')
    dsMaskOri = imfill(isnan(startingImage) == 0, 'holes');
else
    dsMaskOri = imfill(startingImage>0, 'holes');
end

dsMask= imresize(dsMaskOri, scale, dsMethod);


startingImageNAN = startingImage;
startingImageNAN(dsMaskOri == 0) = nan;

if padMethod == 'Nearest'
    startingImageNAN_Pad = nanmean(cat(3, fillmissing(startingImageNAN, 'nearest', 1) , fillmissing(startingImageNAN, 'nearest', 2)), 3);
    %resizedImage_NoMask = imresize(startingImageNAN_Pad, scale, dsMethod);
end
if padMethod == 'Reflect'
    startingImageNAN_Pad = padReflectivePseudo(startingImageNAN);
end


%fill tiny gaps due to convexities in the image shape 
startingImageNAN_Pad = fillmissing(startingImageNAN_Pad, 'nearest', 'MaxGap', smallGapSize);

resizedImage_NoMask = imresize(startingImageNAN_Pad, scale, dsMethod);
resizedImage = resizedImage_NoMask .* dsMask;

startingImageStandardResize = imresize(startingImage, scale, dsMethod);
resizedImageNoPad = startingImageStandardResize .* dsMask;
end

