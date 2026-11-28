function [cells_in_both_sessions,PCs_in_both_sessions,PC_only_first,PC_only_second] = activeBothSessions(corresp_table_CSV_file,animal_folder,type_of_session)
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here
PC_dot_mat_filename='PCs_transientShuffle.mat'; %name of mat file that has PC information

Session1=append(animal_folder,'/',type_of_session,'1');
cd(Session1)
PC_list1=struct2cell(load(PC_dot_mat_filename,'PC_list'));
neuron_ID1=struct2cell(load(PC_dot_mat_filename,'neuron_ID'));
local_cellset1=0; %in inscopix file, the first session is identified with 0

Session2=append(animal_folder,'/',type_of_session,'2');
cd(Session2)
PC_list2=struct2cell(load(PC_dot_mat_filename,'PC_list'));
neuron_ID2=struct2cell(load(PC_dot_mat_filename,'neuron_ID'));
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
number_of_sessions=(max(local_cellset_index))+1; %this can be takend from first loop through list of files
number_of_global_cells=global_cell_index(end)+1; %total number of cells from both sessions
corres_table=cell(number_of_global_cells,number_of_sessions+1); %this will become a corresponce table with cell names. Fist column, global id, second column local id in first sessions, third column local id in second session
for i=1:length(global_cell_index)
    cell_number=global_cell_index(i);
    corres_table{cell_number+1,1}=append('C',(num2str(cell_number,'%03.f')));
    
    local_cellset=local_cellset_index(i);
    corres_table{cell_number+1,local_cellset+2}=append('C',(num2str(local_cell_index(i),'%03.f'))); %makes a correspondance table in whic firts column is global value, second column is local value in first data set and third column is local value in second dataset
    %maybe better to make a table so can have titles? so it's less confusing for future me
end

%checked until here and seems to be working! 

%% now get numberof cells ative in both sessions, number PCs active in boths sessions, number of PCs active in both sessions but was PC only in one
%cells_in_both_sessions=ones(1,number_of_global_cells).* isempty(corres_table);

cells_in_both_sessions=0;
PCs_in_both_sessions=0;
PC_only_first=0;
PC_only_second=0;
neuron_ID_correspList={};
for i=1:number_of_global_cells
    if ~isempty(corres_table{i,2}) & ~isempty(corres_table{i,3})
        cells_in_both_sessions=cells_in_both_sessions+1;
        %check if any are PCs
        %check if both are PCs
        if any(strcmp(PC_list1{1},corres_table{i,2})) & any(strcmp(PC_list2{1},corres_table{i,3}))
            PCs_in_both_sessions=PCs_in_both_sessions+1;
            neuron_ID_correspList{PCs_in_both_sessions}=corres_table{i,1};
        elseif any(strcmp(PC_list1{1},corres_table{i,2})) & ~any(strcmp(PC_list2{1},corres_table{i,3}))
            PC_only_first=PC_only_first+1;
        elseif ~any(strcmp(PC_list1{1},corres_table{i,2})) & any(strcmp(PC_list2{1},corres_table{i,3}))
            PC_only_second=PC_only_second+1;

        end
    end
end






end