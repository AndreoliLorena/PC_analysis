function [SI_day1,zscoreSI_day1,SI_day2,zscoreSI_day2,x_day1,y_day1,x_day2,y_day2,class_cell1,class_cell2] = get_SpatInfo(animal_folder,type_of_session,PC_dot_mat_filename)
%GET_SPATINFO Summary of this function goes here
%   Detailed explanation goes here
%%
Session1=append(animal_folder,'/',type_of_session,'1');
cd(Session1)
load(PC_dot_mat_filename,'accepted_deltaFoverF_ID', 'PC_list', 'RateMap_bin_4cm','SpatialInfo','shuffled_SI')
number_of_cells1=length(accepted_deltaFoverF_ID);

shuffleD1=shuffled_SI;
mean_shuffled_SI1=mean(shuffleD1);
std_shuffled_SI1=std(shuffleD1);

SI_day1=[];
zscoreSI_day1=[];
x_day1=[];
y_day1=[];
class_cell1={};
cell_ID1={};
counter1=0;
non_maze_cells1=0;

for i =1:number_of_cells1
    if sum(RateMap_bin_4cm{i},'all','omitnan') ~=0
        %REMEMBER: by doing this sum, I am getting all the cells that had
        %activity when the animal was on the maze AND moving >1cm/s
        %so the number of cells might differ from cells_active_in_maze
        counter1=counter1+1;
        %first check if it's PC or not
        if ismember(accepted_deltaFoverF_ID(i),PC_list) == 1
            class_cell1{1,counter1}=accepted_deltaFoverF_ID(i);
            class_cell1{2,counter1}='PC';
            class_cell1{3,counter1}=RateMap_bin_4cm{i};
            cell_ID1{counter1}=accepted_deltaFoverF_ID(i);
            SI_day1(counter1)=SpatialInfo(i);
            zscoreSI_day1(counter1)=(SpatialInfo(i)-mean_shuffled_SI1(i))/std_shuffled_SI1(i);
            PF_max1=max(RateMap_bin_4cm{i},[],'all');
            [y1,x1]=find(RateMap_bin_4cm{i}==PF_max1);
            x_day1(counter1)=x1;
            y_day1(counter1)=y1;


        elseif ismember(accepted_deltaFoverF_ID(i),PC_list) == 0
            class_cell1{1,counter1}=accepted_deltaFoverF_ID(i);
            class_cell1{2,counter1}='Non PC';
            class_cell1{3,counter1}=RateMap_bin_4cm{i};
            %class_cell1{counter1}='Non PC';
            cell_ID1{counter1}=accepted_deltaFoverF_ID(i);
            SI_day1(counter1)=SpatialInfo(i);
            zscoreSI_day1(counter1)=(SpatialInfo(i)-mean_shuffled_SI1(i))/std_shuffled_SI1(i);
            PF_max1=max(RateMap_bin_4cm{i},[],'all');
            [y1,x1]=find(RateMap_bin_4cm{i}==PF_max1);
            x_day1(counter1)=x1;
            y_day1(counter1)=y1;
        end
    else
        non_maze_cells1=non_maze_cells1+1;
    end


end

%%
Session2=append(animal_folder,'/',type_of_session,'2');
cd(Session2)
load(PC_dot_mat_filename,'accepted_deltaFoverF_ID', 'PC_list', 'RateMap_bin_4cm','SpatialInfo','shuffled_SI')
number_of_cells2=length(accepted_deltaFoverF_ID);

shuffleD2=shuffled_SI;
mean_shuffled_SI2=mean(shuffleD2);
std_shuffled_SI2=std(shuffleD2);

SI_day2=[];
zscoreSI_day2=[];
x_day2=[];
y_day2=[];
class_cell2={};
cell_ID2={};
counter2=1;
%counters=[];
non_maze_cells2=0;
for i =1:number_of_cells2
    if sum(RateMap_bin_4cm{i},'all','omitnan') ~=0
        %counter2=counter2+1;
        %first check if it's PC or not
        if ismember(accepted_deltaFoverF_ID(i),PC_list) == 1
            class_cell2{1,counter2}=accepted_deltaFoverF_ID(i);
            class_cell2{2,counter2}='PC';
            class_cell2{3,counter2}=RateMap_bin_4cm{i};
            %class_cell2{counter2}='PC';
            cell_ID2{counter2}=accepted_deltaFoverF_ID(i);
            SI_day2(counter2)=SpatialInfo(i);
            zscoreSI_day2(counter2)=(SpatialInfo(i)-mean_shuffled_SI2(i))/std_shuffled_SI2(i);
            
            PF_max1=max(RateMap_bin_4cm{i},[],'all');
            [y2,x2]=find(RateMap_bin_4cm{i}==PF_max1);
            x_day2(counter2)=x2;
            y_day2(counter2)=y2;
            counter2=counter2+1;


        elseif ismember(accepted_deltaFoverF_ID(i),PC_list) == 0
            class_cell2{1,counter2}=accepted_deltaFoverF_ID(i);
            class_cell2{2,counter2}='Non PC';
            class_cell2{3,counter2}=RateMap_bin_4cm{i};
            %class_cell2{counter2}='Non PC';
            cell_ID2{counter2}=accepted_deltaFoverF_ID(i);
            SI_day2(counter2)=SpatialInfo(i);
            zscoreSI_day2(counter2)=(SpatialInfo(i)-mean_shuffled_SI2(i))/std_shuffled_SI2(i);
            PF_max1=max(RateMap_bin_4cm{i},[],'all');
            [y2,x2]=find(RateMap_bin_4cm{i}==PF_max1);
            x_day2(counter2)=x2;
            y_day2(counter2)=y2;
            counter2=counter2+1;
        end
    else
        non_maze_cells2=non_maze_cells2+1;
    end


end



end
