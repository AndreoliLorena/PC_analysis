function [number_of_PC,PC_list,rateMap_PC] = traces_are_place_cells(shuffled_SI,SpatialInfo,number_of_shuffles,accepted_deltaFoverF_ID,RateMap_bin_4cm)
%UNTITLED5 Summary of this function goes here
%   Returns number of place cells, list of names of each place cell, and
%   the normalised place field of each place cell

%%
%number_of_shuffles = 1000;
PC_list={};
number_of_PC = 0;
number_of_neurons=length(accepted_deltaFoverF_ID);

for neuron = 1:number_of_neurons
    shuffled_SIs_here = sort(shuffled_SI(:,neuron));
    threshold = shuffled_SIs_here(round(0.95*number_of_shuffles));
    if SpatialInfo(neuron) > threshold
        number_of_PC = number_of_PC + 1;
        PC_list(number_of_PC,1)=accepted_deltaFoverF_ID(neuron);
        rateMap_PC{number_of_PC,1}=RateMap_bin_4cm{neuron};
        %PC_norm_PF{number_of_PC}=normalize(PF_4cm_lines{neuron},"range"); %i don't like this normalisation have to change later
        
    end
end


end