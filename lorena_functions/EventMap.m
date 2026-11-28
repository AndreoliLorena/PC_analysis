function [Event_cells_4cm,PF_4cm,SpatialInfo] = EventMap(neuron_ts_XY,OccuTEST_4cm,smooth_OccuTEST_4cm)
%UNTITLED4 Calculates event map and project them onto lines
%   Detailed explanation goes here
number_of_neurons = length(neuron_ts_XY);
%% Calculates events per 4cm bin
Event_cells_4cm=cell(number_of_neurons,1);                                                                                                      
fixLater=0; %I'm just using this to ignore NaN (events where we don't have the position of the animal (NEED TO DEAL WHITH THIS LATER!!!)
for i = 1:number_of_neurons
    Event_cells_4cm{i}=zeros(26,32);%creates a matrix of zeros for the event map in bins of 1cm
    for j=1:length(neuron_ts_XY{i}) %for all events in cell i
       Index= round(neuron_ts_XY{i}{j}/40); %will put the
       col=Index(1);
       row=Index(2);
      if any(isnan(neuron_ts_XY{i}{j}(:)))
          fixLater=fixLater+1;      
      elseif ~any(isnan(neuron_ts_XY{i}{j}(:)))
          if isnan(Event_cells_4cm{i}(Index(2),Index(1)))
              Event_cells_4cm{i}(Index(2),Index(1))=1;
          elseif ~isnan(Event_cells_4cm{i}(Index(2),Index(1)))
              Event_cells_4cm{i}(Index(2),Index(1))=Event_cells_4cm{i}(Index(2),Index(1))+1;
      
          end
      end
    end
   
end

%% Smooth events and add nans after

smooth_Event_cells_4cm=cell(number_of_neurons,1); 
for i = 1:number_of_neurons
    smooth_Event_cells_4cm{i}=smoothdata2(Event_cells_4cm{i},'gaussian',5,'omitnan');
    
    [NaNrow, NaNcol] = find(OccuTEST_4cm==0);
    for j=1:length(NaNcol)
        smooth_Event_cells_4cm{i}(NaNrow(j),NaNcol(j))=NaN;
    end
end

%% calculate PF
PF_4cm=cell(number_of_neurons,1);
for i = 1:number_of_neurons
    PF_4cm{i}=smooth_Event_cells_4cm{i}./smooth_OccuTEST_4cm;
end


%% Normalize by max value
NorMAX_PF_lines=cell(number_of_neurons,1);
for i = 1:number_of_neurons
    NorMAX_PF_lines{i}=normalize(PF_4cm{i},"range"); %i don't like this normalisation have to change later
end

%% Calculate spatial information
TotalOccu_4cm=sum((OccuTEST_4cm),'all','omitnan');%maybe use smoothed occupancy map? unclear
pi=smooth_OccuTEST_4cm/TotalOccu_4cm;% pi is the probability of the mouse being in the ith bin (time spent in ith bin/total session time)

SpatialInfo=cell(number_of_neurons,1);
ri=cell(number_of_neurons,1); %ri is the Ca2+ event rate of the neuron in the ith bin;
for i = 1:number_of_neurons
    TotalEvents=sum((Event_cells_4cm{i}),'all','omitnan');
    rbar=TotalEvents/TotalOccu_4cm;%
    ri{i}=Event_cells_4cm{i}./OccuTEST_4cm;
    riONrbar=ri{i}/rbar;
    %tempSI=pi.*riONrbar.*log(2).*riONrbar;%calculates spatial info(still have to summ all i)
    tempSI=pi.*riONrbar.*log2(riONrbar); %calculates spatial info(still have to summ all i)
    SpatialInfo{i}=sum((tempSI),'all','omitnan');

end
SpatialInfo=[SpatialInfo{:}];
end