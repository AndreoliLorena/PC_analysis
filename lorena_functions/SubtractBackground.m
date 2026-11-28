function [subtracted] = SubtractBackground(masked_frame,masked_background,central_mask)
%UNTITLED8 Summary of this function goes here
%   Detailed explanation goes here

%% First apply Gaussian filtre to background and current frame
blurBack=imgaussfilt(masked_background,2);
blurFrame=imgaussfilt(masked_frame,2);

[r,c] = size(masked_frame);
temp = zeros(r,c);
for i = 1:r
    for j=1:c
        if central_mask(i,j) == 1
            %use 100 threshold
            if blurBack(i,j)-blurFrame(i,j) < 100 %all hab sessions i did with 120
            temp(i,j)=255;
            else
            temp(i,j)=blurFrame(i,j);
            end
        else
            %use 120 threshold
            if blurBack(i,j)-blurFrame(i,j) < 120 %all hab sessions i did with 120
            temp(i,j)=255;
            else
            temp(i,j)=blurFrame(i,j);
            end
        end
    end
end
blurTemp=imgaussfilt(temp,2);
%figure;imshow(blurTemp,[])
%%
subtracted = zeros(r,c);
for i = 1:r
    for j=1:c
        if blurTemp(i,j)>230
            subtracted(i,j)=0;
        else
            subtracted(i,j)=255;
        end
        
    end
end
%figure;imshow(subtracted,[])

%X = inputArg1;
%y = inputArg2;
end