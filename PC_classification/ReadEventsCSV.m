function [neuron_ts,neuron_ts_XY,number_of_neurons,neuron_ID] = ReadEventsCSV(CSV_Events_File,Coordinates,ins_SynOutTTLs)
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here
% Getting calcium transients from IDPS exported data
%CSV_Events_File = 'BL263_PCA_transientEvents_hab1.csv'; %name of the csv file exported by ISDP 
%% Fill missing values in coordinates and smooth the coordinates

lin_interpolX=fillmissing(Coordinates(1:length(Coordinates),1),'linear',20);
lin_interpolY=fillmissing(Coordinates(1:length(Coordinates),2),'linear',20);

smoothX=smoothdata(lin_interpolX,'gaussian',20);
smoothY=smoothdata(lin_interpolY,'gaussian',20);

%%
T = readtable(CSV_Events_File);
[~,neuron_ID] = findgroups(T.CellName);
number_of_neurons = length(neuron_ID);
neuron_ts=cell(number_of_neurons,1); %this will become a cell with cells of timestamps of transients of each cell
neuron_ts_XY=cell(number_of_neurons,1);%this will become a cell with cells of positions X Y in pixels of where mouse was when transient occured
fakecount=0;
for i = 1:number_of_neurons
    for j = 1:height(T)
        if matches(T.CellName(j),neuron_ID{i}) 
            neuron_ts{i}{end+1}=T.Time_s_(j);%saves timestams of each neuron in same cell
            [~,w] = min(abs(ins_SynOutTTLs-T.Time_s_(j))); %find index of closest value of event transient ts in synout
            neuron_ts_XY{i}{end+1}=[smoothX(w) smoothY(w)]; %finds X Y value in pixels where animal was when transient occured 
        else
            fakecount=fakecount+1;%was just checking something I can delete this later
        end
    end
end
end