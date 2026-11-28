function [cells_active_all_sessions,PCs_all_sessions,same_PF_all_sessions] = stabilityPC(PC_dot_mat_filename,inputArg2)
%UNTITLED4 Summary of this function goes here
%   Detailed explanation goes here

%% open first session, save PC_list, neuron_ID, PF_4cm_lines
%load path1 from a list as input maybe? and have a loop through the len of
%that list 
PC_dot_mat_filename='NeandermonSpit2.mat';
PC_list1=struct2cell(load(PC_dot_mat_filename,'PC_list'));
neuron_ID1=struct2cell(load(PC_dot_mat_filename,'neuron_ID'));
PF_4cm_lines1=struct2cell(load(PC_dot_mat_filename,'PF_4cm_lines'));
local_cellset1=0;

%%
PC_dot_mat_filename='NeandermonSpit2.mat';
PC_list2=struct2cell(load(PC_dot_mat_filename,'PC_list'));
neuron_ID2=struct2cell(load(PC_dot_mat_filename,'neuron_ID'));
PF_4cm_lines2=struct2cell(load(PC_dot_mat_filename,'PF_4cm_lines'));
local_cellset2=1;

%%
corresp_table_CSV_file='BL263_hab12_long-reg.csv';
Table_corresp_table = readtable(corresp_table_CSV_file);
%%
%num2str(A(1),'%03.f') --> to get C001 later
global_cell_index=Table_corresp_table.global_cell_index;
local_cell_index=Table_corresp_table.local_cell_index;
local_cellset_index=Table_corresp_table.local_cellset_index;


%%
number_of_sessions=(max(local_cellset_index))+1; %this can be takend from first loop through list of files
number_of_global_cells=global_cell_index(end);
corres_table=cell(number_of_global_cells,number_of_sessions+1);
for i=1:length(global_cell_index)
    cell_number=global_cell_index(i);
    corres_table{cell_number+1,1}=append('C',(num2str(cell_number,'%03.f')));
    
    local_cellset=local_cellset_index(i);
    corres_table{cell_number+1,local_cellset+2}=append('C',(num2str(local_cell_index(i),'%03.f'))); %makes a correspondance table in whic firts column is global value, second column is local value in first data set and third column is local value in second dataset
    %maybe better to make a table so can have titles? so it's less confusing for future me
end

%checked until here and seems to be working! 

%%
if number_of_sessions==2

    stable_PCs=0;
    PC_different_PFs=0;
    stable_non_PCs=0;
    counter=0;
    %counter2=0;
    
    
    for i = 1:length(corres_table)
        if any(~isnan(corres_table{i,2})) & any(~isnan(corres_table{i,3})) %if the cell was present in both sessions
            %check PF of cell in session 1 and session 2, if within a range,
            %add stable place cells
            %find which cell it is
            %temp_cell_index = find(strcmp([PC_list1{:}], corres_table(1,2)));
            
            if any( find(strcmp([PC_list1{:}],corres_table(i,2)))) & any( find(strcmp([PC_list2{:}],corres_table(i,3))))
                
                temp_cell_index1 = find(strcmp([PC_list1{:}], corres_table(i,2)));
                max1=max(PF_4cm_lines1{1,1}{temp_cell_index1},[],'all');
                [r1,c1]=find(PF_4cm_lines1{1,1}{temp_cell_index1}==max1);
    
                %counter=counter+1;
                temp_cell_index2 = find(strcmp([PC_list2{:}], corres_table(i,3)));
                max2=max(PF_4cm_lines2{1,1}{temp_cell_index2},[],'all');
                [r2,c2]=find(PF_4cm_lines2{1,1}{temp_cell_index2}==max2);
    
                        if abs(r2-r1)<3 | abs(c2-c1)<3 %if distance between one max PF and another is less than 3, than same PF 
                            counter=counter+1;
                            stable_PFs1{counter}=PF_4cm_lines1{1,1}(temp_cell_index1);
                            stable_PFs2{counter}=PF_4cm_lines2{1,1}(temp_cell_index2);
                            list_of_stable_PCs{counter,1}=corres_table(i,1);%first column of corresp table
                            list_of_stable_PCs{counter,2}=corres_table(i,2);%second column of corresp table
                            list_of_stable_PCs{counter,3}=corres_table(i,3);%third column of corresp table
                            stable_PCs=stable_PCs+1;
                        end
            else
                stable_non_PCs=stable_non_PCs+1;
            end
            
    
            
    
        end
    
    end

end

%%






end