function [neuron_ts,neuron_indexes,neuron_index_XY,number_of_neurons,neuron_ID] = ReadEventsCSV_trainingSessions(CSV_Events_File,ins_SynOutTTLs,indexes,smoothX,smoothY)
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here
% Getting calcium transients from IDPS exported data
%CSV_Events_File = 'BL263_PCA_transientEvents_hab1.csv'; %name of the csv file exported by ISDP 

%%
T = readtable(CSV_Events_File);
%%
[~,neuron_ID] = findgroups(T.CellName);
number_of_neurons = length(neuron_ID);
neuron_ts=cell(number_of_neurons,1); %this will become a cell with cells of timestamps of transients of each cell
neuron_indexes=cell(number_of_neurons,1); %this will become a cell with cells of indexes in syn Out of transients of each cell
neuron_index_XY=cell(number_of_neurons,1);%this will become a cell with cells of positions X Y in pixels of where mouse was when transient occured
fakecount=0;
%%
for i = 1:number_of_neurons
    for j = 1:height(T)
        if matches(T.CellName(j),neuron_ID{i}) 
            neuron_ts{i}{end+1}=T.Time_s_(j);%saves timestams of each neuron in same cell
            [~,w] = min(abs(ins_SynOutTTLs-T.Time_s_(j))); %find index of closest value of event transient ts in synout
            neuron_indexes{i}{end+1}=w;
        else
            fakecount=fakecount+1;%was just checking something I can delete this later
        end
    end
end
%%
%check if that value exists in indexes vector and if yes, get XY

for i=1:number_of_neurons
    temp_number_of_events=length(neuron_indexes{i});
    for j=1:temp_number_of_events
        if ismember(neuron_indexes{i}{j},indexes)
            temp_XY_index=find(indexes==neuron_indexes{i}{j});
            neuron_index_XY{i}{end+1}=[smoothX(temp_XY_index) smoothY(temp_XY_index)]; %finds X Y value in pixels where animal was when transient occured
        end
    end
end

end