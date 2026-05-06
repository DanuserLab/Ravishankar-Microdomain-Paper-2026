function [mdTable, segMovie] = SegmentInformationMovie2(workingMovie, minMDSize, maxMDSize, connParam, sensitivityRange, movMedianValue)


mdTable = {};
segMovie = double(workingMovie > 0);
count = 1;

for t = 1:size(workingMovie,3)
    t
    frame = workingMovie(:,:,t);
    if sum(frame(:) >0)

        %frameNonZero = frame(frame>0);
        frame(frame <= 0) = nan; % note that <1 here.... Used to be 1!!
        framePad = nanmean(cat(3, fillmissing(frame,'nearest', 1) , fillmissing(frame, 'nearest', 2)), 3);
        wFrame = framePad;
        wFrame(isnan(framePad)) = 0; %some areas still not padded....
        wFrame(isinf(framePad)) = 0;
        labelFrame = QuantizeFrameMultiSensitivity(wFrame, sensitivityRange, frame, minMDSize, maxMDSize, connParam);

        labelMovie(:,:,t) = labelFrame;

    end
end


labelMovieBinarySmooth = labelMovie > 0;
if movMedianValue > 0
    labelMovieBinarySmooth = (movmedian(labelMovie>0, movMedianValue, 3))>0;
end

for t = 1:size(labelMovieBinarySmooth,3)
    t
    if maxMDSize < 1
        maxMDSize = floor(maxMDSize .* sum(workingMovie(:,:,t) >0, 'all'));
        disp('maxMDSizeConverted')
    end
    labelFrame = bwlabeln(bwareafilt(labelMovieBinarySmooth(:,:,t), [minMDSize, maxMDSize], connParam),connParam);
    for k = 1:max(labelFrame(:))
        labelFrameSelect = imfill(labelFrame ==k ,'holes');
        infoApplied = (labelFrameSelect) .* workingMovie(:,:,t);

        mdTable{count, 1} = nanmean(infoApplied(infoApplied >0)); %infoImage
        if (isnan(mdTable{count,1}))
            mdTable{count,1} = 0;
        end
        mdTable{count, 2} = labelFrameSelect; %binary Mask
        mdTable{count,3} = t; %time Point

        segMovie(:,:,t) = segMovie(:,:,t) + (mdTable{count,2} .* mdTable{count,1});
        count = count + 1;
    end

end



end

