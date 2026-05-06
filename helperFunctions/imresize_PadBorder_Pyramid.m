function [resizedImage] = imresize_PadBorder_Pyramid(startingImage, scale, dsMethod)


if scale == 1

dsMask = imfill(startingImage>0, 'holes');
startingImageNAN = startingImage;
startingImageNAN(startingImageNAN == 0) = nan;
resizedImage_NoMask = startingImageNAN;
%startingImageNAN_Pad = nanmean(cat(3, fillmissing(startingImageNAN, 'nearest', 1) , fillmissing(startingImageNAN, 'nearest', 2)), 3);

%resizedImage_NoMask = impyramid(startingImageNAN_Pad, 'reduce');
resizedImage = resizedImage_NoMask .* dsMask; 

elseif scale == .5

dsMask = impyramid(imfill(startingImage>0, 'holes'), 'reduce');
startingImageNAN = startingImage;
startingImageNAN(startingImageNAN == 0) = nan;
startingImageNAN_Pad = nanmean(cat(3, fillmissing(startingImageNAN, 'nearest', 1) , fillmissing(startingImageNAN, 'nearest', 2)), 3);

resizedImage_NoMask = impyramid(startingImageNAN_Pad, 'reduce');
resizedImage = resizedImage_NoMask .* dsMask; 

elseif scale == .25

dsMask = impyramid(impyramid(imfill(startingImage>0, 'holes'), 'reduce'), 'reduce');
startingImageNAN = startingImage;
startingImageNAN(startingImageNAN == 0) = nan;
startingImageNAN_Pad = nanmean(cat(3, fillmissing(startingImageNAN, 'nearest', 1) , fillmissing(startingImageNAN, 'nearest', 2)), 3);

resizedImage_NoMask = impyramid(impyramid(startingImageNAN_Pad, 'reduce'), 'reduce');
resizedImage = resizedImage_NoMask .* dsMask;

elseif scale == .125

dsMask = impyramid(impyramid(impyramid(imfill(startingImage>0, 'holes'), 'reduce'), 'reduce'), 'reduce');
startingImageNAN = startingImage;
startingImageNAN(startingImageNAN == 0) = nan;
startingImageNAN_Pad = nanmean(cat(3, fillmissing(startingImageNAN, 'nearest', 1) , fillmissing(startingImageNAN, 'nearest', 2)), 3);

resizedImage_NoMask = impyramid(impyramid(impyramid(startingImageNAN_Pad, 'reduce'), 'reduce'));
resizedImage = resizedImage_NoMask .* dsMask;
end


end