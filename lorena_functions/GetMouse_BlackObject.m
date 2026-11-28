function [x,y] = GetMouse(subtracted)
%UNTITLED8 Summary of this function goes here
%   Detailed explanation goes here

binaryImage = max(subtracted, [], 3) > 0;
BW2 = bwareafilt(binaryImage, 1);
% Find the centroid
measurements = regionprops(BW2, 'Centroid');
%Check if there is centroid in frame, otherwise replace by NaN

if isempty(measurements) == 0
    %add an if if the object is black
    x = measurements.Centroid(1);
    y = measurements.Centroid(2);
else
    x = NaN;
    y = NaN;
end



%hold on;
%plot(x, y, 'r+', 'LineWidth', 2, 'MarkerSize', 10)
end

