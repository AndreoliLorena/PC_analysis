function [r_PCs,pval_PCs,x_disp,y_disp,SI_day1,SI_day2] = corrSpatialMaps_PCs(cell_type,animal_folder,type_of_session,corresp_table_CSV_file,PC_dot_mat_filename)
%UNTITLED6 Summary of this function goes here
%   Calculates spatial correlation between 2 maps of same cell over 2 days
%   of recording. 
% cell_type can be either PC or active. PC means cells were classified as
% Place Cell in both sessions. Active means cells were active in the maze
% but not classified as PC in both sessions

%% First get rate maps from activeBothSessions_list function
%[~,~,PCs_in_both_sessions_list2,~,~] = activeBothSessions_list(corresp_table_CSV_file,animal_folder,type_of_session,PC_dot_mat_filename);
if cell_type == "PC"
    [~,~,cell_list,~,~] = activeBothSessions_list(corresp_table_CSV_file,animal_folder,type_of_session,PC_dot_mat_filename);
elseif cell_type == "NonPC"
    [~,cell_list,~,~,~] = activeBothSessions_list(corresp_table_CSV_file,animal_folder,type_of_session,PC_dot_mat_filename);
else 
    print('PLEASE type either "PC" or "NonPC", dum-dum')
end

%% Now calculate correlation between two sessions for  PCs in both sessions
n_cells=height(cell_list);
r_PCs=zeros(n_cells,1);
pval_PCs=zeros(n_cells,1);
x_disp=zeros(n_cells,1);
y_disp=zeros(n_cells,1);
SI_day1=zeros(n_cells,1);
SI_day2=zeros(n_cells,1);

for i = 1:n_cells

    rate1_mask=cell_list{i,2};
    rate2_mask=cell_list{i,5};

    rate1_mask(~isnan(rate1_mask)) = 1;
    rate1_mask(isnan(rate1_mask)) = 0;
    rate2_mask(~isnan(rate2_mask)) = 1;
    rate2_mask(isnan(rate2_mask)) = 0;

    common_index=and(rate1_mask,rate2_mask);

    
    temp1 = cell_list{i,2}(common_index);
    temp2 = cell_list{i,5}(common_index);
    
    if isempty(temp1) || isempty(temp2)
       r_PCs(i,1)= NaN; 
       pval_PCs(i,1) = NaN;
    else
       [r_PCs(i,1),pval_PCs(i,1)] = corr(cell_list{i,2}(common_index), cell_list{i,5}(common_index));
       
    end
    PF_max1=max(cell_list{i,2},[],'all');
    [y1,x1]=find(cell_list{i,2}==PF_max1);
    SI_day1(i)=cell_list{i,3};

    PF_max2=max(cell_list{i,5},[],'all');
    [y2,x2]=find(cell_list{i,5}==PF_max2);
    SI_day2(i)=cell_list{i,6};

    x_disp(i)=x1-x2;
    y_disp(i)=y1-y2;
    
end


%% now make correlation for each cell


end