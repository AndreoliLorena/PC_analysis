%% gets access to functions folder
clear;clc;
addpath('/Volumes/bucket/WickensU/Lorena/Scratch/PC_extraction/lorena_functions') %run in my desktop
fprintf('Added your functions folder to the path!\n')%% loads borders of the maze
cd '/Volumes/bucket/WickensU/Lorena/Scratch/PC_extraction'; %run in my desktop

load('sessions_summary.mat');
number_of_shuffles=1000;
%% Get allo and ego coordinates for each animal, calculate spatial information, and save list of allocentric and egocentric PCs
general_folder="/Volumes/bucket/WickensU/Lorena/Scratch/PC_extraction";
%list_of_animals = ["BL258";"BL259";"BL260";"BL263"];
%list_of_animals = ["BL256";"BL259";"BL260";"BL263"];
list_of_animals = ["BL260"];
list_of_sessions = ["StabResp2"];
%list_of_sessions = ["StabResp1";"StabResp2"];
%list_of_sessions = ["StabPlace1";"StabPlace2"];

for i = 1:length(list_of_animals)
    animalID=list_of_animals(i);
    for j = 1:length(list_of_sessions)
        session_folder=append(general_folder,"/",list_of_animals(i),"/",list_of_sessions(j)) %don't you dare semicolonning this
        cd(session_folder);
        session=list_of_sessions(j);
        
        for k = 1:size(sessions_summary, 1)
            if strcmp(sessions_summary{k, 1}, animalID) && strcmp(sessions_summary{k, 2}, session)
            correct_choice=sessions_summary{k,3};
            else
                continue
            end
        end

        load('NeandermonSpit2.mat','Borders','ins_SynOutTTLs'); %loads info I need to run the code
        [CSV_Events_File, GPIO_CSV_File,Traces_CSV_File,props_Traces_CSV_File] = find_csv_files;
        [behaviour_summary,headers] = trajectory_sorting(general_folder,animalID,session,correct_choice);
        [behaviour_summary2,indexes,allo_smoothXY,ego_smoothXY,SpeedOver1cm] = allo_ego_coordinates(behaviour_summary,headers);

        %plot trajectories of all animals
        figure;
        set(gcf, 'Color', 'w');
        subplot_counter=0;
        for p=1:length(behaviour_summary2) 
            if strcmp(behaviour_summary2{p,7},"Correct")
                %set(gca,'YDir','reverse');
                subplot_counter=subplot_counter+1;
                subplot(4,5,subplot_counter);
                hold on;plot(behaviour_summary2{p,8}(:,1),behaviour_summary2{p,8}(:,2),'r','LineWidth',1)
                plot(behaviour_summary2{p,11}(:,1),behaviour_summary2{p,11}(:,2),'k')
                title(append("Trial number ",num2str(p)))
                ax = gca;
                % Change axis limits
                xlim([0 1050]);
                ylim([0 1050]);
                set(gca,'YDir','reverse')
                %legend('Original trajectory','Egocentric trajectory')
                %subplot(5,4,i)
                %hold on;plot(behaviour_summary{i,8}(:,1),behaviour_summary{i,8}(:,2),'k')
            end
            sgtitle(append(animalID,' ',session,'- Trajectories (orinal in red, egocentric in black)'), 'FontSize', 20);        
            
        end

        
        

        %then calculate PC ........
        %FIRST, ALLO
        smoothX=allo_smoothXY(:,1);
        smoothY=allo_smoothXY(:,2);
        [OccuTEST_4cm,smooth_OccuTEST_4cm,TotalOccu_4cm] = OccupancyMapSpeed1cms_trainingSessions(Borders,smoothX,smoothY,SpeedOver1cm);
        [Activity_bin_4cm,deltaFoverF_valid,accepted_deltaFoverF_ID,n_accepted_neurons,cells_active_in_maze,cells_active_in_maze_ID] = Traces_ActivityMap_trainingSessions(Traces_CSV_File,props_Traces_CSV_File,indexes,smoothX,smoothY,SpeedOver1cm,ins_SynOutTTLs);
        [SpatialInfo,RateMap_bin_4cm] = traces_SpatialInfo_trainingSessions(Activity_bin_4cm,smooth_OccuTEST_4cm,n_accepted_neurons);
        [shuffled_SI] = traces_shuffleSI_newShuffle3(number_of_shuffles,smoothX,smoothY,SpeedOver1cm,indexes,deltaFoverF_valid,n_accepted_neurons,smooth_OccuTEST_4cm);
        [number_of_PC,PC_list,rateMap_PC] = traces_are_place_cells(shuffled_SI,SpatialInfo,number_of_shuffles,accepted_deltaFoverF_ID,RateMap_bin_4cm);
        file_to_save = append(session_folder,'/Allocentric_PCs.mat');
        save(file_to_save)
     
        %NOW, EGO
        smoothX=ego_smoothXY(:,1);
        smoothY=ego_smoothXY(:,2);
        [OccuTEST_4cm,smooth_OccuTEST_4cm,TotalOccu_4cm] = OccupancyMapSpeed1cms_trainingSessions(Borders,smoothX,smoothY,SpeedOver1cm);
        [Activity_bin_4cm,deltaFoverF_valid,accepted_deltaFoverF_ID,n_accepted_neurons,cells_active_in_maze,cells_active_in_maze_ID] = Traces_ActivityMap_trainingSessions(Traces_CSV_File,props_Traces_CSV_File,indexes,smoothX,smoothY,SpeedOver1cm,ins_SynOutTTLs);
        [SpatialInfo,RateMap_bin_4cm] = traces_SpatialInfo_trainingSessions(Activity_bin_4cm,smooth_OccuTEST_4cm,n_accepted_neurons);
        [shuffled_SI] = traces_shuffleSI_newShuffle3(number_of_shuffles,smoothX,smoothY,SpeedOver1cm,indexes,deltaFoverF_valid,n_accepted_neurons,smooth_OccuTEST_4cm);
        [number_of_PC,PC_list,rateMap_PC] = traces_are_place_cells(shuffled_SI,SpatialInfo,number_of_shuffles,accepted_deltaFoverF_ID,RateMap_bin_4cm);
        file_to_save = append(session_folder,'/Egocentric_PCs.mat');
        save(file_to_save)



    end
end

%% gets access to functions folder
clear;clc;
addpath('/Volumes/bucket/WickensU/Lorena/Scratch/PC_extraction/lorena_functions') %run in my desktop
fprintf('Added your functions folder to the path!\n')%% loads borders of the maze
cd '/Volumes/bucket/WickensU/Lorena/Scratch/PC_extraction'; %run in my desktop

load('maze_bin_mask.mat','roiMask')
number_of_shuffles=1000;

%% Go over everything and plot allo PCs and Non-PCs, ego PCs and NonPCs, occupancy allo ang ego, day2 disp of max PF
general_folder="/Volumes/bucket/WickensU/Lorena/Scratch/PC_extraction";
%list_of_animals = ["BL258";"BL259";"BL260";"BL263"];
%list_of_animals = ["BL256";"BL259";"BL260";"BL263"];

list_of_animals = ["BL260"];
list_of_sessions = ["StabResp2"];

%list_of_sessions = ["StabResp1";"StabResp2"];
%list_of_sessions = ["StabPlace1","StabPlace2"];

for i = 1:length(list_of_animals)
    animalID=list_of_animals(i);
    animal_folder=append(general_folder,'/',animalID);
    type_of_session=char(list_of_sessions(1));type_of_session(end)=[];
    PC_dot_mat_filename='Allocentric_PCs.mat';
    
    [allo_SI_day1,allo_zscoreSI_day1,allo_SI_day2,allo_zscoreSI_day2,allo_x_day1,allo_y_day1,allo_x_day2,allo_y_day2,allo_class_cell1,allo_class_cell2] = get_SpatInfo(animal_folder,type_of_session,PC_dot_mat_filename);
    
    for j = 1:length(list_of_sessions)
        session_folder=append(general_folder,"/",list_of_animals(i),"/",list_of_sessions(j)) %don't you dare semicolonning this
        cd(session_folder);
        session=list_of_sessions(j);
        load('Allocentric_PCs.mat','OccuTEST_4cm'); %loads data
        temp_session=char(list_of_sessions(j));
        if temp_session(end) == '1'
            class_cell = allo_class_cell1;
        elseif temp_session(end) == '2'
            class_cell = allo_class_cell2;
        end

        %plot Allocentric Occupancy
        plot_occupancy=OccuTEST_4cm;
        plot_occupancy(~roiMask) = NaN; %
        figure;pcolor(plot_occupancy);
        set(gcf, 'Color', 'w');
        colorbar;axis ij;
        title(append(animalID,' ',session,'- Allocentric Occupancy (4cmx4cm bins)'),'FontSize',16)
        %plot place cells
        plot_rateMaps(animalID,session,class_cell,'PC','Allocentric trajectories');
        plot_rateMaps(animalID,session,class_cell,'Non PC','Allocentric trajectories');
    end
    
   
    %NOW EGOCENTRIC TRAJECTORIES
    PC_dot_mat_filename='Egocentric_PCs.mat';
    
    [ego_SI_day1,ego_zscoreSI_day1,ego_SI_day2,ego_zscoreSI_day2,ego_x_day1,ego_y_day1,ego_x_day2,ego_y_day2,ego_class_cell1,ego_class_cell2] = get_SpatInfo(animal_folder,type_of_session,PC_dot_mat_filename);
    
    for j = 1:length(list_of_sessions)
        session_folder=append(general_folder,"/",list_of_animals(i),"/",list_of_sessions(j)) %don't you dare semicolonning this
        cd(session_folder);
        session=list_of_sessions(j);
        load('Egocentric_PCs.mat','OccuTEST_4cm'); %loads data
        temp_session=char(list_of_sessions(j));
        if temp_session(end) == '1'
            class_cell = ego_class_cell1;
        elseif temp_session(end) == '2'
            class_cell = ego_class_cell2;
        end
        %plot Egocentric Occupancy
        plot_occupancy=OccuTEST_4cm;
        plot_occupancy(~roiMask) = NaN; %
        figure;pcolor(plot_occupancy);
        set(gcf, 'Color', 'w');
        colorbar;axis ij;
        title(append(animalID,' ',session,'- Egocentric Occupancy (4cmx4cm bins)'),'FontSize',16)
        %plot place cells
        plot_rateMaps(animalID,session,class_cell,'PC','Egocentric trajectories');
        plot_rateMaps(animalID,session,class_cell,'Non PC','Egocentric trajectories');
    end
 
end


%%
clear;clc;
addpath('/Volumes/bucket/WickensU/Lorena/Scratch/PC_extraction/lorena_functions') %run in my desktop
fprintf('Added your functions folder to the path!\n')%% loads borders of the maze
cd '/Volumes/bucket/WickensU/Lorena/Scratch/PC_extraction'; %run in my desktop

load('arm_distribution.mat')


%% Now make a table with cell ID, its SI value for allo coordinates, SI for ego coordinates and if it was classified as a PC or NonPC in each
general_folder="/Volumes/bucket/WickensU/Lorena/Scratch/PC_extraction";
folder_path='/Volumes/bucket/WickensU/Lorena/Scratch/PC_extraction/';

%list_of_animals = ["BL258";"BL259";"BL260";"BL263"];
list_of_animals = ["BL256";"BL259";"BL260";"BL263"];
%list_of_sessions = ["StabResp1";"StabResp2"];
list_of_sessions = ["StabPlace1","StabPlace2"];

%list_of_animals = ["BL260"];
%list_of_sessions = ["StabResp2"];
strategy_type="Place learning";

animal_ID_table=[];
strategy=[];

allo_cell_ID=[];
allo_cell_class=[];
allo_Zscored_SI=[];
allo_x_PF=[];
allo_y_PF=[];
allo_PF_centre=[];

ego_cell_ID=[];
ego_cell_class=[];
ego_Zscored_SI=[];
ego_x_PF=[];
ego_y_PF=[];
ego_PF_centre=[];

for i = 1:length(list_of_animals)
    animalID=list_of_animals(i);
    animal_folder=append(general_folder,'/',animalID);
    type_of_session=char(list_of_sessions(1));type_of_session(end)=[];
    %Get allo trajectories data
    PC_dot_mat_filename='Allocentric_PCs.mat';
    [~,allo_zscoreSI_day1,~,allo_zscoreSI_day2,allo_x_day1,allo_y_day1,allo_x_day2,allo_y_day2,allo_class_cell1,allo_class_cell2] = get_SpatInfo(animal_folder,type_of_session,PC_dot_mat_filename);
    

    %Now get ego trajectories data
    PC_dot_mat_filename='Egocentric_PCs.mat';    
    [~,ego_zscoreSI_day1,~,ego_zscoreSI_day2,ego_x_day1,ego_y_day1,ego_x_day2,ego_y_day2,ego_class_cell1,ego_class_cell2] = get_SpatInfo(animal_folder,type_of_session,PC_dot_mat_filename);


    temp_allo_PF_centre1=zeros(length(allo_x_day1),1);
    temp_ego_PF_centre1=zeros(length(ego_x_day1),1);
    for j=1:length(allo_x_day1)
        temp_allo_PF_centre1(j,1)=arm_distribution(allo_y_day1(j),allo_x_day1(j));
        temp_ego_PF_centre1(j,1)=arm_distribution(ego_y_day1(j),ego_x_day1(j));
    end

    temp_allo_PF_centre2=zeros(length(allo_x_day2),1);
    temp_ego_PF_centre2=zeros(length(ego_x_day2),1);
    for j=1:length(allo_x_day2)
        temp_allo_PF_centre2(j,1)=arm_distribution(allo_y_day2(j),allo_x_day2(j));
        temp_ego_PF_centre2(j,1)=arm_distribution(ego_y_day2(j),ego_x_day2(j));
    end

    animal_ID_table_temp1=repmat(list_of_animals(i),[1 length(allo_zscoreSI_day1) ])';
    strategy_temp1=repmat(append(strategy_type," - Day 1"),[1 length(allo_zscoreSI_day1) ])';
    
    animal_ID_table_temp2=repmat(list_of_animals(i),[1 length(allo_zscoreSI_day2) ])';
    strategy_temp2=repmat(append(strategy_type," - Day 2"),[1 length(allo_zscoreSI_day2) ])';


    animal_ID_table=cat(1,animal_ID_table,animal_ID_table_temp1,animal_ID_table_temp2);
    strategy=cat(1,strategy,strategy_temp1,strategy_temp2);
    
    allo_cell_ID=cat(1,allo_cell_ID,allo_class_cell1(1,:)',allo_class_cell2(1,:)');
    allo_cell_class=cat(1,allo_cell_class,allo_class_cell1(2,:)',allo_class_cell2(2,:)');
    allo_Zscored_SI=cat(1,allo_Zscored_SI,allo_zscoreSI_day1',allo_zscoreSI_day2');
    allo_x_PF=cat(1,allo_x_PF,allo_x_day1',allo_x_day2');
    allo_y_PF=cat(1,allo_y_PF,allo_y_day1',allo_y_day2');
    allo_PF_centre=cat(1,allo_PF_centre,temp_allo_PF_centre1,temp_allo_PF_centre2);
    
    ego_cell_ID=cat(1,ego_cell_ID,ego_class_cell1(1,:)',ego_class_cell2(1,:)');
    ego_cell_class=cat(1,ego_cell_class,ego_class_cell1(2,:)',ego_class_cell2(2,:)');
    ego_Zscored_SI=cat(1,ego_Zscored_SI,ego_zscoreSI_day1',ego_zscoreSI_day2');
    ego_x_PF=cat(1,ego_x_PF,ego_x_day1',ego_x_day2');
    ego_y_PF=cat(1,ego_y_PF,ego_y_day1',ego_y_day2');
    ego_PF_centre=cat(1,ego_PF_centre,temp_ego_PF_centre1,temp_ego_PF_centre2);
    
   
 
end

T=table(animal_ID_table,strategy,allo_cell_ID,allo_cell_class,allo_Zscored_SI,...
    allo_x_PF,allo_y_PF,allo_PF_centre,ego_cell_ID,ego_cell_class,...
    ego_Zscored_SI,ego_x_PF,ego_y_PF,ego_PF_centre);
writetable(T,append(folder_path,'PLACE_STRATEGY_allo_ego_trajectoriesSI.csv'));

%%
PC_both=0;
for i=1:length(allo_cell_class)
    if strcmp(allo_cell_class{i}, ego_cell_class{i})
        PC_both=PC_both+1;
    end
end

PC_allo=0;
for i=1:length(allo_cell_class)
    if strcmp(allo_cell_class{i}, "PC")
        PC_allo=PC_allo+1;
    end
end

NonPC_allo=0;
for i=1:length(allo_cell_class)
    if strcmp(allo_cell_class{i}, "Non PC")
        NonPC_allo=NonPC_allo+1;
    end
end

PC_ego=0;
for i=1:length(ego_cell_class)
    if strcmp(ego_cell_class{i}, "PC")
        PC_ego=PC_ego+1;
    end
end

NonPC_ego=0;
for i=1:length(ego_cell_class)
    if strcmp(ego_cell_class{i}, "Non PC")
        NonPC_ego=NonPC_ego+1;
    end
end
%%
animal_folder,type_of_session,corresp_table_CSV_file,PC_dot_mat_filename
[r_PCs,pval_PCs,xdisp,ydisp,zscore_SI_d1,zscore_SI_d2] = corrSpatialMaps_PCs('NonPC',animal_folder,type_of_session,corresp_table_CSV_file,PC_dot_mat_filename);


%%
% %OccuTEST_4cm(OccuTEST_4cm==0)=NaN;
% figure;pcolor(OccuTEST_4cm);colorbar;
% Borders_4CM=round(Borders/40);
% %%
% test_matrix(~roiMask) = NaN; %
% figure;pcolor(test_matrix);
% set(gcf, 'Color', 'w');
% colorbar;axis ij;
% dim = [0.125 0.815 0.2 0.1]; % [x y w h] in normalized figure units
% str = 'My Annotation Text';f
% annotation('textbox', dim, 'String', str, ...
%     'BackgroundColor','white','FontSize',12, ...
%     'FitBoxToText', 'on'); 
% %%
% %because number of PC varies, need to calculate how many times it will plot
%     number_of_PCs1=sum(strcmp(class_cell1, 'PC'),'all');
%     number_of_non_PCs1=sum(strcmp(class_cell1, 'Non PC'),'all');
% 
%     total_fig=ceil(number_of_PCs1/35);
%     for num_fig=1:total_fig
%         %go over the PCs
%         figure;
%         set(gcf, 'Color', 'w');
%         %colorbar;axis ij;
%         t = tiledlayout(5,7);
%         t.TileSpacing = 'compact';
%         t.Padding = 'compact';
%         for num_plot=1:35
%             num_PC=num_plot*num_fig;
%             if num_PC<= number_of_PCs1
%                 nexttile
%                 pcolor(rateMap_PC{num_PC});colorbar
%                 title(PC_list{num_PC})
%             else
%                 continue
%             end
%         end
%         sgtitle(append(animalID,' ',session,'- Place Cells Rate Map'), 'FontSize', 20);
%     end