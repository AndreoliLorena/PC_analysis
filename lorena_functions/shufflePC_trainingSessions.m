function [shuffled_SI] = shufflePC_trainingSessions(number_of_shuffles,smoothX,smoothY,neuron_indexes,OccuTEST_4cm,smooth_OccuTEST_4cm,indexes)
%Event_csv perviously known as T
% 


%% Fill missing values in coordinates and smooth the coordinates

% lin_interpolX=fillmissing(Coordinates(1:length(Coordinates),1),'linear',20);
% lin_interpolY=fillmissing(Coordinates(1:length(Coordinates),2),'linear',20);
% 
% smoothX=smoothdata(lin_interpolX,'gaussian',20);
% smoothY=smoothdata(lin_interpolY,'gaussian',20);
%%
%[neuron_ts,neuron_ts_XY,number_of_neurons] = ReadEventsCSV(CSV_Events_File)
%% Shuffle the position of the animal, calculate new positions at spikes
% number_of_neurons = length(neuron_ts);
% number_of_timesteps = length(smoothX);
% t_shuffle = randperm(number_of_timesteps);
% shuffled_pos_at_spikes=cell(number_of_neurons,1);
% shuffled_X = smoothX(t_shuffle);
% shuffled_Y = smoothY(t_shuffle);
% 
% for i = 1:number_of_neurons
%     %for j = 1:height(Event_csv)
%     for j = 1:neuron_ts{i}
%         %neuron_ts{i}{end+1}=Event_csv.Time_s_(j);%saves timestams of each neuron in same cell
%         [~,w] = min(abs(ins_SynOutTTLs-neuron_ts{i}{j})); %find index of closest value of event transient ts in synout
%         shuffled_pos_at_spikes{i}{end+1}=[shuffled_X(vid_TimeStampsCalciumIndex(w)) shuffled_Y(vid_TimeStampsCalciumIndex(w))]; %finds X Y value in pixels where animal was when transient occured
%     end
% end

%%
% shuffled_pos_at_spikes=cell(number_of_neurons,1);%this will become a cell with cells of positions X Y in pixels of where mouse was when transient occured
% for i = 1:number_of_neurons
%     for j = 1:height(Event_csv)
%         if matches(Event_csv.CellName(j),neuron_ID{i}) 
%             shuffled_pos_at_spikes{i}{end+1}=Event_csv.Time_s_(j);%saves timestams of each neuron in same cell
%             [~,w] = min(abs(ins_SynOutTTLs-Event_csv.Time_s_(j))); %find index of closest value of event transient ts in synout
%             shuffled_pos_at_spikes{i}{end+1}=[shuffled_X(vid_TimeStampsCalciumIndex(w)) shuffled_Y(vid_TimeStampsCalciumIndex(w))]; %finds X Y value in pixels where animal was when transient occured
%         end
%     end
% end

%% calculate spatial information from shuffled data
%get 1000 spatial informations
%calculate mean and std
%do mean + std, if SI > (mean+std) then PLACE CELL
%number_of_shuffles = 1000;
number_of_neurons=length(neuron_indexes);
shuffled_SI=NaN(number_of_shuffles,number_of_neurons); %makes temporary matrix of 1000rows and number_of_neurons columns
%shuffled_pos_at_spikes=cell(number_of_neurons,1);%this will become a cell with cells of positions X Y in pixels of where mouse was when transient occured
    
for k = 1:number_of_shuffles
    %disp(k)
    %tempPF_4cm_lines=[];
    %tempSpatialInfo=[];
    
    number_of_timesteps = length(smoothX);
    t_shuffle = randperm(number_of_timesteps);
    shuffled_pos_at_spikes=cell(number_of_neurons,1);
    shuffled_X = smoothX(t_shuffle);
    shuffled_Y = smoothY(t_shuffle);
    
    for i = 1:number_of_neurons
        for j = 1:length(neuron_indexes{i})
            if ismember(neuron_indexes{i}{j},indexes)
            temp_XY_index=find(indexes==neuron_indexes{i}{j});
            shuffled_pos_at_spikes{i}{end+1}=[shuffled_X(temp_XY_index) shuffled_Y(temp_XY_index)]; %finds X Y value in pixels (in shuffled X and Y) where animal was when transient occured
            end


            %[~,w] = min(abs(ins_SynOutTTLs-neuron_indexes{i}{j})); %find index of closest value of event transient ts in synout
            %shuffled_pos_at_spikes{i}{end+1}=[shuffled_X(w) shuffled_Y(w)]; %finds X Y value in pixels where animal was when transient occured
        end
    end

    [~,~,tempSpatialInfo] = EventMap_trainingSessions(shuffled_pos_at_spikes,OccuTEST_4cm,smooth_OccuTEST_4cm);
    shuffled_SI(k,:)=tempSpatialInfo;
    %calculate spatial information and store in shuffled_SI(
end
end

