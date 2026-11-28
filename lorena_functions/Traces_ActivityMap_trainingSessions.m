function [Activity_bin_4cm,deltaFoverF_valid,accepted_deltaFoverF_ID,n_accepted_neurons,cells_active_in_maze,cells_active_in_maze_ID] = Traces_ActivityMap_trainingSessions(Traces_CSV_File,props_Traces_CSV_File,indexes,smoothX,smoothY,SpeedOver1cm,ins_SynOutTTLs)
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here
% Getting calcium transients from IDPS exported data
%CSV_Events_File = 'BL263_PCA_transientEvents_hab1.csv'; %name of the csv file exported by ISDP 
%% Fill missing values in coordinates and smooth the coordinates
% 
% lin_interpolX=fillmissing(Coordinates(1:length(Coordinates),1),'linear',20);
% lin_interpolY=fillmissing(Coordinates(1:length(Coordinates),2),'linear',20);
% 
% smoothX=smoothdata(lin_interpolX,'gaussian',20);
% smoothY=smoothdata(lin_interpolY,'gaussian',20);
% %% pixel to cm
% 
% Xcm = smoothX/10; %using 10 because each ~10 pix is 1 cm (but should turn to cm now or after euclidean dist?
% Ycm = smoothY/10;
% CoordCM = [Xcm,Ycm];
% 
% %% Euclidean distance (should run euc dist)
% EucDist = zeros(length(CoordCM),1);
% for i = 1:length(CoordCM)-1
%     EucDist(i)=norm(CoordCM(i+1,:)-CoordCM(i,:));
% end
% TotalTravel = sum(EucDist,'omitnan'); %in cm
% InstSpeed = EucDist/0.050;%0.050 because I am using only Syn Out frames
% SpeedOver1cm= InstSpeed>=1; %maybe downsample or smooth it later

%% read traces and props csv files from inscopix
Table_Traces = readtable(Traces_CSV_File);
Table_props_Traces = readtable(props_Traces_CSV_File);
%% get all cells traces
end_of_SynOut=length(ins_SynOutTTLs);

%deltaFoverF=table2array(Table_Traces(1:end_of_SynOut,2:end));
%deltaFoverF_ID=Table_Traces.Properties.VariableNames(2:end);
% get accepted cells only traces
rows_accepted=string(Table_props_Traces.Status)=="accepted";%makes boolean vector on which indexes of table there is an accepted neuron
accepted_deltaFoverF_ID=table2array(Table_props_Traces((find(rows_accepted==1)),1));
accepted_deltaFoverF=table2array(Table_Traces(1:end_of_SynOut,(find(rows_accepted==1)+1)));
accepted_deltaFoverF(isnan(accepted_deltaFoverF))=0;
%traces_ts=table2array(Table_Traces(1:end_of_SynOut,1));



%% Get calcium trainsients above 2std no sliding window
n_accepted_neurons=length(accepted_deltaFoverF_ID);
deltaFoverF_valid = zeros(size(accepted_deltaFoverF));
%deltaFoverF_valid_speed1cms = zeros(size(accepted_deltaFoverF));
limit_list=zeros(1,length(accepted_deltaFoverF_ID));
for ii=1:n_accepted_neurons
    % Schnitzer lab criteria
    % Keep only significant signals
    limit = mean(accepted_deltaFoverF(:,ii),'omitnan') + 2*std(accepted_deltaFoverF(:,ii),'omitnan');
    limit_list(ii)=limit;
    deltaFoverF_valid(:,ii) = ...
        accepted_deltaFoverF(:,ii) .* (accepted_deltaFoverF(:,ii) > limit);
    % Remove evts too short to be calcium transients
    %deltaFoverF_valid(:,ii) = ...
    %    zero_out_seq_shorterthan(deltaFoverF_valid(:,ii),10);
    % Merge consecutive events closer than
    %deltaFoverF_valid(:,ii) = ...
    %    merge_seq_shorterthan(deltaFoverF_valid(:,ii),6);
    
end

%% now for all non-zero traces, and find xy coordinate

%first remove xy coordinates when animal was below 1cm/s
smoothX_speedOver1cm=smoothX.*SpeedOver1cm;
smoothY_speedOver1cm=smoothY.*SpeedOver1cm;
%transform 0s to NaNs for making my life easier in the future
smoothX_speedOver1cm(smoothX_speedOver1cm == 0) = NaN;
smoothY_speedOver1cm(smoothY_speedOver1cm == 0) = NaN;

%columns and rows for the binned activity (since it's 4cm, divide by 40 and round it)
%cols=round(smoothX_speedOver1cm/40);
%rows=round(smoothY_speedOver1cm/40);


%% Get vectors of activity correspondent to XY coordinates (rows=frames of mouse in maze, cols=neurons)
%I think this is working but should check:
% deltaFoverF_Maze=zeros(length(indexes),n_accepted_neurons);
% for i=1:n_accepted_neurons
%     deltaFoverF_Maze(:,i)=deltaFoverF_valid(indexes,i);
% 
% end

%% calculate average activity per bin 
Activity_bin_4cm=cell(n_accepted_neurons,1);
%test_Activity_bin_4cm=cell(n_accepted_neurons,1);
cells_active_in_maze_ID={};
%sumACT=cell(n_accepted_neurons,1);
%test=[];
%frames_with_activity=cell(n_accepted_neurons,1); %doing this to have average activity after
%average_activity_bin_4cm=cell(n_accepted_neurons,1);
cells_active_in_maze=0;
activity_in_maze_test=zeros(length(indexes),n_accepted_neurons);
for i = 1:n_accepted_neurons
    Activity_bin_4cm{i}=zeros(26,32);
    %test_Activity_bin_4cm{i}=zeros(26,32);
    %frames_with_activity{i}=zeros(26,32);

    X_when_transient=smoothX_speedOver1cm .* (deltaFoverF_valid(indexes,i) > 0);
    cols=round(X_when_transient/40);
    cols(cols==0)=NaN;
    %test(:,i)=X_when_transient;
    
    Y_when_transient=smoothY_speedOver1cm .* (deltaFoverF_valid(indexes,i) > 0);
    rows=round(Y_when_transient/40);
    rows(rows==0)=NaN;

    activity_in_maze_test(:,i)=deltaFoverF_valid(indexes,i);

    if sum((deltaFoverF_valid(indexes,i) > 0))>0
        cells_active_in_maze=cells_active_in_maze+1;
        cells_active_in_maze_ID(cells_active_in_maze,1)=accepted_deltaFoverF_ID(i);
    end

    for j = 1:length(X_when_transient)
            if ~isnan(cols(j))
                %the following 2 lines of code work, but I tried to change,
                %if it doenst work go back to them 26 NOVEMBER 2025
                Activity_bin_4cm{i}(rows(j),cols(j))= ...
                    Activity_bin_4cm{i}(rows(j),cols(j))+deltaFoverF_valid(indexes(j),i);
                % 
                %test_Activity_bin_4cm{i}(rows(j),cols(j))= ...
                %    test_Activity_bin_4cm{i}(rows(j),cols(j))+activity_in_maze_test(j,i);
                 
                
                
                
                % Activity_bin_4cm{i}(rows(j),cols(j))= ...
                %     Activity_bin_4cm{i}(rows(j),cols(j))+deltaFoverF_valid(j,i);
                % I WAS DOING SOMETHING WRONG HERE, INDEX SHOULD BE INDEXES(J)
                
                
                %frames_with_activity{i}(rows(j),cols(j))= ...
                %    frames_with_activity{i}(rows(j),cols(j))+1;
            end
        
    end
    %sumACT{i}=sum(Activity_bin_4cm{i},'all','omitnan');
    %average_activity_bin_4cm{i}=Activity_bin_4cm{i}./frames_with_activity{i};

end

%% Get rate map


%% check number of cells with transients during maze exploration



% % --- FUNCTIONS
% 
% %==========================================================================
% % ZeroOut or Merge neighbouring peaks
% %==========================================================================
% %--------------------------------------------------------------------------
% % --- Zero out
% %--------------------------------------------------------------------------
% function new_nblist = zero_out_seq_shorterthan(nblist,maxlength)
% new_nblist = zeros(size(nblist));
% ii = 1;
% while ii <= length(nblist)
%     if nblist(ii) ~= 0
%         % Start of a non-zero sequence
%         seq_start = ii;
%         while ii <= length(nblist) && nblist(ii) ~= 0
%             ii = ii + 1;
%         end
%         seq_length = ii - seq_start;
%         if seq_length < maxlength
%             % Zero out the sequence if it's shorter than the threshold
%             new_nblist(seq_start:ii-1) = 0;
%         else
%             % Keep the sequence as it is
%             new_nblist(seq_start:ii-1) = nblist(seq_start:ii-1);
%         end
%     else
%         new_nblist(ii) = 0;
%         ii = ii + 1;
%     end
% end
% end
% %--------------------------------------------------------------------------
% % --- Merge
% %--------------------------------------------------------------------------
% function new_nblist = merge_seq_shorterthan(nblist,maxlength)
% new_nblist = nblist;  % Initialize output with original list
% ii = 1;
% while ii <= length(nblist)
%     if nblist(ii) == 0
%         % Start of a zero sequence
%         seq_start = ii;
%         while ii <= length(nblist) && nblist(ii) == 0
%             ii = ii + 1;
%         end
%         seq_length = ii - seq_start;
%         if seq_length < maxlength
%             % Make a fake connection between the 2 sequences
%             if seq_start > 1 && ii <= length(nblist)
%                 new_nblist(seq_start:ii-1) = nblist(ii);
%             end
%         end
%     else
%         ii = ii + 1;
%     end
% end
% end

end

