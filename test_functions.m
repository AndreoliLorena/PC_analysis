%  This example code goes through all necesarry steps to classify a cell as
% a place cell, as well as some analysis we can do to it

%% First get access to functions folders and load common files
clear;clc;
git_folder = "/Users/lorena-andreoli/Documents/GitHub/PC_analysis"; % that's on my desktop, change if laptop or other computer
addpath(genpath(git_folder)); % add folders and subfolders to path
data_folder = append(git_folder,'/sample_data');
cd (data_folder); %goes to folder with data

number_of_shuffles=1000; %use later for PC analysis
load('bordersPIX.mat');  %used for video processing. Usually is in a general folder because is the same for all animals
load('central_mask.mat'); %used for video processing. Usually is in a general folder because is the same for all animals

%% Now do basic processing (e.g, check if there are missing frames, read csv files, open TTLs etc etc) and get place cells for each session
list_of_animals = ["BL259"]; %animal in sample_data
list_of_sessions = ["StabPlace1";"StabPlace2"]; %session in sample_data

%the following is just a loop because I copied from my original batch script

for i = 1:length(list_of_animals)
    %animal_folder = append('/Volumes/bucket/KazuU/Scratch/Lorena/PC_extraction/',list_of_animals(i)); %runs in my laptop
    animal_folder = append(data_folder,'/',list_of_animals(i)); %runs in my desktop 
    cd(animal_folder)
    txt_name = append(list_of_animals(i),'training_PCs','.txt');
    fopen(txt_name,'wt');

    for j=1:length(list_of_sessions)
        session_folder=append(animal_folder,'/',list_of_sessions(j)) %don't you dare semicolonning this
        cd(session_folder);
        txt_file_path = append(data_folder,txt_name);
        session_text=append('This is animal ',list_of_animals(i),', session ',list_of_sessions (j));
        writelines(session_text,txt_file_path,WriteMode="append")
        
        %load TTLs
        load('synOut.mat'); %loads the neuralynx ttls from Events.nev open with python scritp (should I clear this variable?)
        load('GPIO_TTLs.mat');%loads the start,end and choice sensor TTLs
        
        %get name of all csv files in the folder
        CSV_Events_File=ls('*events.csv*');
        CSV_Events_File(end)=[]; %I don't know what but it has one extra character when using ls and this fixes it
        GPIO_CSV_File=ls('*GPIO.csv*');
        GPIO_CSV_File(end)=[]; %I don't know what but it has one extra character when using ls and this fixes it
        Traces_CSV_File=ls('*traces.csv*');
        Traces_CSV_File(end)=[]; %I don't know what but it has one extra character when using ls and this fixes it
        props_Traces_CSV_File=ls('*traces-props.csv*');
        props_Traces_CSV_File(end)=[]; %I don't know what but it has one extra character when using ls and this fixes it
 

        %run a little sanity check to see if the TTLs in inscopix and neuralynx are the same. A -1 to 1 difference in number of frames is ok and expected
        [ins_SynOutTTLs,ins_DoricONINITTL,diff_ts_synOut] = get_GPIO(GPIO_CSV_File,Traces_CSV_File);
        GPIO_text=append("The difference between initial timestamp for Ca2+ recording and first Syn Out TTL is ",num2str(diff_ts_synOut));
        writelines(GPIO_text,txt_file_path,WriteMode="append")
        
        synOut_lengths = length(TTL_insco2neuraUnix) - length(ins_SynOutTTLs);%checks if SynOut in inscopix and neuralynx have same size
        Doric_lengths = length(TTL_doric2neuraUnix) - length(ins_DoricONINITTL); % Checks if SynOut in Doric and neuralynx have same number of samples
        SynOuts_text=append("There is a difference of ",num2str(synOut_lengths),' between Neuralynx Syn Out TTLs and Inscopix Syn Out TTLs, check that if higher than 0');
        doric_text=append("There is a difference of ",num2str(Doric_lengths),' between Neuralynx Doric TTLs and Inscopix Doric TTLs, check that if higher than 0');
        writelines(SynOuts_text,txt_file_path,WriteMode="append")
        writelines(doric_text,txt_file_path,WriteMode="append")
        
        if synOut_lengths == 0
            % then run all the funcitions  
        elseif synOut_lengths == 1 %meaning neuralynx syn out TTL has one more frame than inscopix
            % then remove one frame in neuralyx and then run the functions
            TTL_insco2neuraUnix(1)=[];  
        elseif synOut_lengths == -1 %meaning inscopix syn out TTL has one more frame than neuralynx
            % then remove one frame in inscopix and then run the functions
            ins_SynOutTTLs(1)=[];
        else
            %write in txt file that something went wrong with TTLs
            TTL_error_text=append("Since there is a difference of ",num2str(synOut_lengths),' between Neuralynx Syn Out TTLs and Inscopix Syn Out TTLs, it did not run NeandermonCode for this session');
            writelines(TTL_error_text,txt_file_path,WriteMode="append")
        end

        [Split_Trials,original_Split_Trials,Borders, video_frames,SynOutTSNeura,smoothX,smoothY,indexes,SpeedOver1cm] = MouseCoordinates_Training('VT1.mp4',TTL_insco2neuraUnix,NeuralynxStart,bordersPIX,central_mask,ins_start_TTLs,ins_choice_TTLs,ins_end_TTLs,ins_SynOutTTLs);
        [OccuTEST_4cm,smooth_OccuTEST_4cm,TotalOccu_4cm] = OccupancyMapSpeed1cms_trainingSessions(Borders,smoothX,smoothY,SpeedOver1cm);
        [Activity_bin_4cm,deltaFoverF_valid,accepted_deltaFoverF_ID,n_accepted_neurons,cells_active_in_maze] = Traces_ActivityMap_trainingSessions(Traces_CSV_File,props_Traces_CSV_File,indexes,smoothX,smoothY,SpeedOver1cm,ins_SynOutTTLs);
        [SpatialInfo,RateMap_bin_4cm] = traces_SpatialInfo_trainingSessions(Activity_bin_4cm,smooth_OccuTEST_4cm,n_accepted_neurons);
        [shuffled_SI] = traces_shuffleSI_newShuffle3(number_of_shuffles,smoothX,smoothY,SpeedOver1cm,indexes,deltaFoverF_valid,n_accepted_neurons,smooth_OccuTEST_4cm);
        [number_of_PC,PC_list,rateMap_PC] = traces_are_place_cells(shuffled_SI,SpatialInfo,number_of_shuffles,accepted_deltaFoverF_ID,RateMap_bin_4cm);

        PC_text = append('The number of place cells is ',num2str(number_of_PC));
        writelines(PC_text,txt_file_path,WriteMode="append")

        file_to_save = append(session_folder,'/NeandermonSpit_TransientShuffle.mat');
        save(file_to_save)
            


    end
    fclose('all');
end


%% Now stability analysis between sessions - not finalised yet
% clear;clc;
% git_folder = '/Users/lorena-andreoli/Documents/GitHub/PC_analysis'; % that's on my desktop, change if laptop or other computer
% addpath(genpath(git_folder)); % add folders and subfolders to path
% data_folder = append(git_folder,'/sample_data');
% cd 'data_folder'; %goes to folder with data
% 
% folder_path=data_folder;
% PC_dot_mat_filename='NeandermonSpit_TransientShuffle.mat';
% %r_p_xdisp_ydisp_table={};
% animal_ID=[];
% strategy=[];
% corr_coef=[];   
% p_value=[];
% x_disp=[];
% y_disp=[];
% Zscored_SI_day1=[];
% Zscored_SI_day2=[];
% class_cell=[];
% day=[];
% 
% %place
% animal_list= ["BL259"];
% type_of_session="StabPlace";
% number_of_sessions=2;
% strategy_type="Allocentric";
% cell_type=["PC";"NonPC"]
% for i=1:length(animal_list)
%     animal_folder=append(folder_path,animal_list(i));
%     cd(animal_folder)
%     corresp_table_CSV_file=append(animal_list(i),'_',type_of_session,'12_long-reg.csv');
%     for j=1:number_of_sessions
%         [r_PCs,pval_PCs,xdisp,ydisp,zscore_SI_d1,zscore_SI_d2] = corrSpatialMaps(cell_type(j),animal_folder,type_of_session,corresp_table_CSV_file,PC_dot_mat_filename);
%         animalID_temp=repmat(animal_list(i),[1 length(r_PCs) ])';
%         strategy_temp=repmat(strategy_type,[1 length(r_PCs) ])';
% 
%         animal_ID=cat(1,animal_ID,animalID_temp);
%         strategy=cat(1,strategy,strategy_temp);
%         corr_coef=cat(1,corr_coef,r_PCs);
%         p_value=cat(1,p_value,pval_PCs);
%         x_disp=cat(1,x_disp,xdisp);
%         y_disp=cat(1,y_disp,ydisp);
%         Zscored_SI_day1=cat(1,Zscored_SI_day1,zscore_SI_d1);
%         Zscored_SI_day2=cat(1,Zscored_SI_day2,zscore_SI_d2);
% 
%     end
% end
% 
% T=table(animal_ID,strategy,Zscored_SI_day1,Zscored_SI_day2,corr_coef,p_value,x_disp,y_disp);
% writetable(T,append(folder_path,'stab_measusements_PCs.csv')); %save table with spatial information in session 1 and 2, as well as correlation coefficient and x/y displacement of place field between sessions













