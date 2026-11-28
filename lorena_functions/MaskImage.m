function masked = MaskImage(original, borders)
%Mask regions outside of ROI  
% Takes as input an original image and the borders of your ROI and masks
% everything outside of the ROI. This function transforms images in to two
% dimentional arrays (faster processing)
ROI_mask = roipoly(original, borders(:,1),borders(:,2));
[r,c] = size(ROI_mask);
masked = zeros(r,c);
for i = 1:r
    for j=1:c
        if ROI_mask(i,j) == 1
            masked(i,j)=original(i,j);
        else
            masked(i,j)=0;
        end
        
    end
end

end
