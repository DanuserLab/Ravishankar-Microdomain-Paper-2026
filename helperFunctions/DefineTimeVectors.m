function [timeAnchor, timeStart, timeInterval, timeLabel] = DefineTimeVectors(selectedTimeIntervals, stride, numFrames)   
% 
% % 
% selectedTimeIntervals = [15, 45, 135];
% stride = 5;
% numFrames = 181;

timeStart = [];
timeInterval = [];
timeLabel = [];
timeAnchor = [];

for i = 1:length(selectedTimeIntervals)
    timeAnchorToAdd = [floor(1+(selectedTimeIntervals(i)/2)):stride:floor(numFrames - (selectedTimeIntervals(i)/2))]; %fix the anchor for all bandwidths by basing off the largest bandwidth...
    %     timeAnchorToAdd = [1:stride:numFrames]; %fix the anchor for all bandwidths by basing off the largest bandwidth...
        
    timeStartToAdd = floor(timeAnchorToAdd - ((selectedTimeIntervals(i)-1)/2));
    timeIntervalToAdd  = repmat(selectedTimeIntervals(i)-1, [1, length(timeStartToAdd)]);
    timeChopLabelToAdd = repmat(i, [1, length(timeStartToAdd)]);
    
    timeAnchor = [timeAnchor, timeAnchorToAdd];
    timeStart = [timeStart, timeStartToAdd];
    timeInterval = [timeInterval, timeIntervalToAdd];
    timeLabel = [timeLabel, timeChopLabelToAdd];
end


end
