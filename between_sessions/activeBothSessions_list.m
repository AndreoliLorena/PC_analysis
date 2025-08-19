function [cells_in_both_sessions_list,active_in_maze_both_sessions_NON_PC_list,PCs_in_both_sessions_list,PC_only_first_list,PC_only_second_list] = activeBothSessions_list(corresp_table_CSV_file,animal_folder,type_of_session,PC_dot_mat_filename)
%UNTITLED2 Summary of this function goes here
%   If you give correspondance table, animal folder, type of session, and
%   the Neandermon file, this beauty can return you a cell with 6 columns:
%   DAY 1: cell ID in the original file, rate map, NORMALISED spatial information (SI/SI of shuffled data), and
%   the last three are the same info for DAY 2.
% Cells_in_both_sessions_liar:
% Active_in_maze_both_sessions:
% PCs_in_both_sessions_list:
% PC_only_first_list:
% PC_only_second_list:
%PC_dot_mat_filename='NeandermonSpit_TransientShuffle.mat'; %name of mat file that has PC information

Session1=append(animal_folder,'/',type_of_session,'1');
cd(Session1)
PC_list1=struct2cell(load(PC_dot_mat_filename,'PC_list'));
PC_list1=PC_list1{1}; %when I load the data from neandermon is giving a 1x1 cell so have to do this additional step
accepted_deltaFoverF_ID1=struct2cell(load(PC_dot_mat_filename,'accepted_deltaFoverF_ID'));
accepted_deltaFoverF_ID1=accepted_deltaFoverF_ID1{1};
rateMap_PC1=struct2cell(load(PC_dot_mat_filename,'rateMap_PC'));
rateMap_PC1=rateMap_PC1{1};
RateMap_all_cells1=struct2cell(load(PC_dot_mat_filename,'RateMap_bin_4cm'));
RateMap_all_cells1=RateMap_all_cells1{1};
SpatialInfo1=cell2mat(struct2cell(load(PC_dot_mat_filename,'SpatialInfo')));
shuffled_SpatialInfo1=cell2mat(struct2cell(load(PC_dot_mat_filename,'shuffled_SI')));
mean_shuffled_SI1=mean(shuffled_SpatialInfo1);
std_shuffled_SI1=std(shuffled_SpatialInfo1);
local_cellset1=0; %in inscopix file, the first session is identified with 0


Session2=append(animal_folder,'/',type_of_session,'2');
cd(Session2)
PC_list2=struct2cell(load(PC_dot_mat_filename,'PC_list'));
PC_list2=PC_list2{1};
accepted_deltaFoverF_ID2=struct2cell(load(PC_dot_mat_filename,'accepted_deltaFoverF_ID'));
accepted_deltaFoverF_ID2=accepted_deltaFoverF_ID2{1};
rateMap_PC2=struct2cell(load(PC_dot_mat_filename,'rateMap_PC'));
rateMap_PC2=rateMap_PC2{1};
RateMap_all_cells2=struct2cell(load(PC_dot_mat_filename,'RateMap_bin_4cm'));
RateMap_all_cells2=RateMap_all_cells2{1};
SpatialInfo2=cell2mat(struct2cell(load(PC_dot_mat_filename,'SpatialInfo')));
shuffled_SpatialInfo2=cell2mat(struct2cell(load(PC_dot_mat_filename,'shuffled_SI')));
mean_shuffled_SI2=mean(shuffled_SpatialInfo2);
std_shuffled_SI2=std(shuffled_SpatialInfo2);
local_cellset2=1; %in inscopix file, the first session is identified with 1

%% Get long record correspondance table
%corresp_table_CSV_file='BL261_hab12_long_reg_test_02_correlation.csv';
cd(animal_folder)
Table_corresp_table = readtable(corresp_table_CSV_file);

%% get variables from correspondance table
%num2str(A(1),'%03.f') --> to get C001 later
global_cell_index=Table_corresp_table.global_cell_index; %cell ID in the global cell index
local_cell_index=Table_corresp_table.local_cell_index; %cell ID in the local set
local_cellset_index=Table_corresp_table.local_cellset_index; %which cell set it is (0 first session, 1 seconds session)

%%
animal_folder=char(animal_folder);
number_of_sessions=(max(local_cellset_index))+1; %this can be takend from first loop through list of files
number_of_global_cells=global_cell_index(end)+1; %total number of cells from both sessions
corres_table=cell(number_of_global_cells,number_of_sessions+1); %this will become a corresponce table with cell names. Fist column, global id, second column local id in first sessions, third column local id in second session
for i=1:length(global_cell_index)
    cell_number=global_cell_index(i);
    
    corres_table{cell_number+1,1}=append('C',(num2str(cell_number,'%03.f')));
    %have to find a way to addapt this for BL256
    local_cellset=local_cellset_index(i);
    corres_table{cell_number+1,local_cellset+2}=append('C',(num2str(local_cell_index(i),'%03.f'))); %makes a correspondance table in whic firts column is global value, second column is local value in first data set and third column is local value in second dataset
    %maybe better to make a table so can have titles? so it's less confusing for future me

    if animal_folder(end) == '9' & type_of_session == "StabResp" %THIS IS NOT WORKING HAVE TO FIND OUT WHY!!!!!! - JUNE 30 // It seems to be working now JULY 19, don't know why
        corres_table{cell_number+1,1}=append('C',(num2str(cell_number)));
        %have to find a way to addapt this for BL256
        local_cellset=local_cellset_index(i);
        corres_table{cell_number+1,local_cellset+2}=append('C',(num2str(local_cell_index(i)))); %makes a correspondance table in whic firts column is global value, second column is local value in first data set and third column is local value in second dataset
        %maybe better to make a table so can have titles? so it's less confusing for future me
    elseif animal_folder(end) == '1' & type_of_session == "StabResp" %THIS IS NOT WORKING HAVE TO FIND OUT WHY!!!!!! - JUNE 30 // It seems to be working now JULY 19, don't know why
        corres_table{cell_number+1,1}=append('C',(num2str(cell_number)));
        %have to find a way to addapt this for BL256
        local_cellset=local_cellset_index(i);
        corres_table{cell_number+1,local_cellset+2}=append('C',(num2str(local_cell_index(i)))); %makes a correspondance table in whic firts column is global value, second column is local value in first data set and third column is local value in second dataset
        %maybe better to make a table so can have titles? so it's less confusing for future me
    
    else
        corres_table{cell_number+1,1}=append('C',(num2str(cell_number,'%03.f')));
        %have to find a way to addapt this for BL256
        local_cellset=local_cellset_index(i);
        corres_table{cell_number+1,local_cellset+2}=append('C',(num2str(local_cell_index(i),'%03.f'))); %makes a correspondance table in whic firts column is global value, second column is local value in first data set and third column is local value in second dataset
        %maybe better to make a table so can have titles? so it's less confusing for future me

    end


end

%checked until here and seems to be working! 

%% now get numberof cells ative in both sessions, number PCs active in boths sessions, number of PCs active in both sessions but was PC only in one
%cells_in_both_sessions=ones(1,number_of_global_cells).* isempty(corres_table);

cells_in_both_sessions_list={};
both_counter=0;

active_in_maze_both_sessions_NON_PC_list={};
maze_both_counter=0;

PCs_in_both_sessions_list={};
PC_both_counter=0;

PC_only_first_list={};
PC_only_first_counter=0;

PC_only_second_list={};
PC_only_second_counter=0;

neuron_ID_correspList={};

for i=1:number_of_global_cells
    if ~isempty(corres_table{i,2}) & ~isempty(corres_table{i,3}) & any(strcmp(accepted_deltaFoverF_ID1,corres_table{i,2})) & any(strcmp(accepted_deltaFoverF_ID2,corres_table{i,3}))%had to add last 2 ands because longitudinal registration used undecided cells as well, and I want only accepted cells
        both_counter=both_counter+1;
        cells_in_both_sessions_list{both_counter,1}=corres_table{i,2};
        cells_in_both_sessions_list{both_counter,2}=RateMap_all_cells1{find(ismember(accepted_deltaFoverF_ID1, corres_table{i,2}))};

        cells_in_both_sessions_list{both_counter,3}=corres_table{i,3};
        cells_in_both_sessions_list{both_counter,4}=RateMap_all_cells2{find(ismember(accepted_deltaFoverF_ID2, corres_table{i,3}))};
        %if Add here active_in_maze_both_sessions 
        %end
        if sum(cells_in_both_sessions_list{both_counter,2},'all','omitnan')~=0 && sum(cells_in_both_sessions_list{both_counter,4},'all','omitnan')~=0
            if ismember(corres_table{i,2},PC_list1) == 0 && ismember(corres_table{i,3},PC_list2) == 0 %AND it's not a place cell in either day
            maze_both_counter=maze_both_counter+1;
            active_in_maze_both_sessions_NON_PC_list{maze_both_counter,1}=corres_table{i,2};
            active_in_maze_both_sessions_NON_PC_list{maze_both_counter,2}=RateMap_all_cells1{find(ismember(accepted_deltaFoverF_ID1, corres_table{i,2}))};
            
            SI1=SpatialInfo1(find(ismember(accepted_deltaFoverF_ID1, corres_table{i,2})));
            mean1=mean_shuffled_SI1(find(ismember(accepted_deltaFoverF_ID1, corres_table{i,2})));
            std1=std_shuffled_SI1(find(ismember(accepted_deltaFoverF_ID1, corres_table{i,2})));
            active_in_maze_both_sessions_NON_PC_list{maze_both_counter,3}= (SI1-mean1)/std1; %z-score SI for that cell


            active_in_maze_both_sessions_NON_PC_list{maze_both_counter,4}=corres_table{i,3};
            active_in_maze_both_sessions_NON_PC_list{maze_both_counter,5}=RateMap_all_cells2{find(ismember(accepted_deltaFoverF_ID2, corres_table{i,3}))};
            
            SI2=SpatialInfo2(find(ismember(accepted_deltaFoverF_ID2, corres_table{i,3})));
            mean2=mean_shuffled_SI2(find(ismember(accepted_deltaFoverF_ID2, corres_table{i,3})));
            std2=std_shuffled_SI2(find(ismember(accepted_deltaFoverF_ID2, corres_table{i,3})));
            active_in_maze_both_sessions_NON_PC_list{maze_both_counter,6}= (SI2-mean2)/std2; %GET SPATIAL INFO OF THAT CELL
            
            
            
            %active_in_maze_both_sessions_NON_PC_list{maze_both_counter,6}= SpatialInfo2(find(ismember(accepted_deltaFoverF_ID2, corres_table{i,3}))); %GET SPATIAL INFO OF THAT CELL
        
            end
        
        end

        %check if any are PCs
        %check if both are PCs
        if any(strcmp(PC_list1,corres_table{i,2})) && any(strcmp(PC_list2,corres_table{i,3}))
            PC_both_counter=PC_both_counter+1;
            PCs_in_both_sessions_list{PC_both_counter,1}=corres_table{i,2};
            PCs_in_both_sessions_list{PC_both_counter,2}=RateMap_all_cells1{find(ismember(accepted_deltaFoverF_ID1, corres_table{i,2}))};
            
            SI1=SpatialInfo1(find(ismember(accepted_deltaFoverF_ID1, corres_table{i,2})));
            mean1=mean_shuffled_SI1(find(ismember(accepted_deltaFoverF_ID1, corres_table{i,2})));
            std1=std_shuffled_SI1(find(ismember(accepted_deltaFoverF_ID1, corres_table{i,2})));
            PCs_in_both_sessions_list{PC_both_counter,3}= (SI1-mean1)/std1; %GET SPATIAL INFO OF THAT CELL
            %PCs_in_both_sessions_list{PC_both_counter,3}=SpatialInfo1(find(ismember(accepted_deltaFoverF_ID1, corres_table{i,2})));
           


            PCs_in_both_sessions_list{PC_both_counter,4}=corres_table{i,3};
            PCs_in_both_sessions_list{PC_both_counter,5}=RateMap_all_cells2{find(ismember(accepted_deltaFoverF_ID2, corres_table{i,3}))};
            
            SI2=SpatialInfo2(find(ismember(accepted_deltaFoverF_ID2, corres_table{i,3})));
            mean2=mean_shuffled_SI2(find(ismember(accepted_deltaFoverF_ID2, corres_table{i,3})));
            std2=std_shuffled_SI2(find(ismember(accepted_deltaFoverF_ID2, corres_table{i,3})));
            PCs_in_both_sessions_list{PC_both_counter,6}= (SI2-mean2)/std2; %GET SPATIAL INFO OF THAT CELL
            %PCs_in_both_sessions_list{PC_both_counter,6}=SpatialInfo2(find(ismember(accepted_deltaFoverF_ID2, corres_table{i,3})));
           
            neuron_ID_correspList{PC_both_counter}=corres_table{i,1};
        
        elseif any(strcmp(PC_list1,corres_table{i,2})) && ~any(strcmp(PC_list2,corres_table{i,3}))
            PC_only_first_counter=PC_only_first_counter+1;
            PC_only_first_list{PC_only_first_counter,1}=corres_table{i,2};
            PC_only_first_list{PC_only_first_counter,2}=RateMap_all_cells1{find(ismember(accepted_deltaFoverF_ID1, corres_table{i,2}))};
            
            SI1=SpatialInfo1(find(ismember(accepted_deltaFoverF_ID1, corres_table{i,2})));
            mean1=mean_shuffled_SI1(find(ismember(accepted_deltaFoverF_ID1, corres_table{i,2})));
            std1=std_shuffled_SI1(find(ismember(accepted_deltaFoverF_ID1, corres_table{i,2})));
            PC_only_first_list{PC_only_first_counter,3}= (SI1-mean1)/std1; %GET SPATIAL INFO OF THAT CELL
            %PC_only_first_list{PC_only_first_counter,3}=SpatialInfo1(find(ismember(accepted_deltaFoverF_ID1, corres_table{i,2})));

        elseif ~any(strcmp(PC_list1,corres_table{i,2})) && any(strcmp(PC_list2,corres_table{i,3}))
            PC_only_second_counter=PC_only_second_counter+1;
            PC_only_second_list{PC_only_second_counter,1}=corres_table{i,3};
            PC_only_second_list{PC_only_second_counter,2}=RateMap_all_cells2{find(ismember(accepted_deltaFoverF_ID2, corres_table{i,3}))};
            
            SI2=SpatialInfo2(find(ismember(accepted_deltaFoverF_ID2, corres_table{i,3})));
            mean2=mean_shuffled_SI2(find(ismember(accepted_deltaFoverF_ID2, corres_table{i,3})));
            std2=std_shuffled_SI2(find(ismember(accepted_deltaFoverF_ID2, corres_table{i,3})));
            PC_only_second_list{PC_only_second_counter,3}= (SI2-mean2)/std2; %GET SPATIAL INFO OF THAT CELL
            %PC_only_second_list{PC_only_second_counter,3}=SpatialInfo2(find(ismember(accepted_deltaFoverF_ID2, corres_table{i,3})));

        end
    end
end






end