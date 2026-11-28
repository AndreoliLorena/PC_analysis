function [SpatialInfo,RateMap_bin_4cm] = traces_SpatialInfo_trainingSessions(Activity_bin_4cm,smooth_OccuTEST_4cm,n_accepted_neurons)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
%% Calculate spatial information
TotalOccu_4cm=sum((smooth_OccuTEST_4cm),'all','omitnan');%maybe use non-smoothed occupancy map? unclear
notNan_mask=~isnan(smooth_OccuTEST_4cm);
Nan_idx=find(isnan(smooth_OccuTEST_4cm));
pi=smooth_OccuTEST_4cm/TotalOccu_4cm;% pi is the probability of the mouse being in the ith bin (time spent in ith bin/total session time)
RateMap_bin_4cm=cell(n_accepted_neurons,1);
SpatialInfo=cell(n_accepted_neurons,1);
smooth_Activity_cells_4cm=cell(n_accepted_neurons,1); 

%ri=cell(number_of_neurons,1); %ri is the Ca2+ event rate of the neuron in the ith bin;
for i = 1:n_accepted_neurons
    total_activity=sum(Activity_bin_4cm{i},'all','omitnan'); %overall mean activity
    a=total_activity/TotalOccu_4cm;
    ai=Activity_bin_4cm{i}./smooth_OccuTEST_4cm; %mean activity in each bin
    aiONa=ai/a;
    tempSI=pi.*aiONa.*log2(aiONa); %calculates spatial info(still have to summ all i)
    SpatialInfo{i}=sum((tempSI),'all','omitnan');

    smooth_Activity_cells_4cm{i}=smoothdata2(Activity_bin_4cm{i},'gaussian',5,'omitnan');
    smooth_Activity_cells_4cm{i}=smooth_Activity_cells_4cm{i}.*notNan_mask;
    smooth_Activity_cells_4cm{i}(Nan_idx)=NaN;
    
    RateMap_bin_4cm{i}=smooth_Activity_cells_4cm{i}./smooth_OccuTEST_4cm;


end
SpatialInfo=[SpatialInfo{:}];
end