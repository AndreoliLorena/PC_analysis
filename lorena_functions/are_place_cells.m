function [number_of_PC,PC_list,place_field_PCs,events_PCs] = are_place_cells(shuffled_SI,SpatialInfo,number_of_shuffles,neuron_ID,PF_4cm,Event_cells_4cm)
%UNTITLED5 Summary of this function goes here
%   Returns number of place cells, list of names of each place cell, and
%   the normalised place field of each place cell

%%
%number_of_shuffles = 1000;

number_of_PC = 0;
number_of_neurons=length(neuron_ID);
for neuron = 1:number_of_neurons
    shuffled_SIs_here = sort(shuffled_SI(:,neuron));
    threshold = shuffled_SIs_here(round(0.95*number_of_shuffles));
    if SpatialInfo(neuron) > threshold
        number_of_PC = number_of_PC + 1;
        PC_list(number_of_PC)=neuron_ID(neuron);
        %PC_norm_PF{number_of_PC}=normalize(PF_4cm_lines{neuron},"range"); %i don't like this normalisation have to change later

    end
end
%%
number_of_PC = 0;
number_of_neurons=length(neuron_ID);

for neuron = 1:number_of_neurons
    shuffled_SIs_here = sort(shuffled_SI(:,neuron));
    threshold = shuffled_SIs_here(round(0.95*number_of_shuffles));
    if SpatialInfo(neuron) > threshold
        number_of_PC = number_of_PC + 1;
        PC_list(number_of_PC)=neuron_ID(neuron);
        %PC_norm_PF{number_of_PC}=normalize(PF_4cm_lines{neuron},"range");
        %%something weird happen when I normalise and PF shift (the highest
        %%score somehow doesnt become the highest)
        place_field_PCs{number_of_PC}=PF_4cm{neuron};
        events_PCs{number_of_PC}=Event_cells_4cm{neuron};

    end
end

end