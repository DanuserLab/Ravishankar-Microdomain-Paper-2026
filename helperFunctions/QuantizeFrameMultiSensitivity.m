function [labelFrameFinal] = QuantizeFrameMultiSensitivity(wFrame, sensitivityRange, frame, minMDSize, maxMDSize, connParam)

labelFrameFinal = zeros(size(frame,1), size(frame,2));

if maxMDSize <1
    maxMDSize = floor(maxMDSize .* (sum(frame>0, 'all')));
    %disp(append('maxMDSize ==', string(maxMDSize)))
end %set the max mdSize on a rolling basis

for s = 1:length(sensitivityRange)
    %s
    quantizedImage = imbinarize(rescale(wFrame), 'adaptive', 'Sensitivity', sensitivityRange(s));
    quantizedImage = double(quantizedImage .* (frame  > 0)); % update with mask....

    labelFrame  = bwlabeln(bwareafilt(quantizedImage> 0, [minMDSize, maxMDSize], connParam), connParam);

    for md = 1:max(labelFrame(:))
        if sum((labelFrame == md) .*labelFrameFinal, 'all') == 0
            %
            labelFrameFinal = labelFrameFinal + ((max(labelFrameFinal(:)) + 1) .* (labelFrame == md));
        end
    end


end


end