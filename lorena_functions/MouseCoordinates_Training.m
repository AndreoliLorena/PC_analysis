
function [Split_Trials,original_Split_Trials, Borders, video_frames,SynOutTSNeura,smoothX,smoothY,indexes,SpeedOver1cm] = MouseCoordinates_Training(videofile,TTL_insco2neuraUnix,NeuralynxStart,bordersPIX,central_mask,ins_start_TTLs,ins_choice_TTLs,ins_end_TTLs,ins_SynOutTTLs)
%This function goes through a video file, extracting the coordinates of
%mouse in each frame that was closest in time with frames of calcium
%imaging. 
%   This function receives as inputs the name of the video file, the TTLs
%   of Syn Out and start time recorded by neuralynx (python code), and the
%   borders of the maze

%% Step 1 open video and extract video information
tic
Vid = VideoReader(videofile);
%Vid = VideoReader('VT1.mp4');
video_frames = Vid.NumFrames;
fs=40;%for now leave fs as 40Hz, but if other people want to use this code, probably include this value as an input
ts=1/fs;
init_frame = read(Vid,1);
Borders = bordersPIX;

%% Step 2 select frames that are closer to when calcium img was acquired through syn out TTLs
%Get behav video frames closer to when calcium was acquired
vid_TimeStamps=linspace(NeuralynxStart,NeuralynxStart+(video_frames*ts),video_frames);%creates timestamp for each behaviour using unix time based on start time recording extracted from python code (Events.nev)
CalcicumBehavSynTS=zeros(1,length(TTL_insco2neuraUnix));
vid_TimeStampsCalciumIndex=zeros(1,length(TTL_insco2neuraUnix));
for i = 1:length(TTL_insco2neuraUnix)
    [~,j] = min(abs(vid_TimeStamps-TTL_insco2neuraUnix(i))); %find index of closest value of TTL_insco2neuraUnix(i) in vid_TimeStams
    CalcicumBehavSynTS(i)=vid_TimeStamps(j);
    vid_TimeStampsCalciumIndex(i)=j; %indexes of when in video there was a syn out TTL
end

SynOutTSNeura=CalcicumBehavSynTS;%timestamp of behaviour frames closest to syn out ts

%Coordinates = NaN(length(vid_TimeStampsCalciumIndex),2);%I recently changed this, check with next video if number of coordinates is correct
%double check if the timestamps are correct by plotting them

%% Split the trials with start, choice, end, syn out indexes

number_original_trials=length(ins_start_TTLs); %number of trials that start with TTL )aka correct trials)

Split_Trials = cell(number_original_trials,5);
original_Split_Trials = cell(number_original_trials,5);
for i=1:number_original_trials
    [k]=find(ins_choice_TTLs>ins_start_TTLs(i) & ins_choice_TTLs<ins_end_TTLs(i));
    original_Split_Trials{i,1}=ins_start_TTLs(i);%first column gets start value
    original_Split_Trials{i,2}=ins_choice_TTLs(k);%second column gets all choice values between start and end
    original_Split_Trials{i,3}=ins_end_TTLs(i);%last column gets end value

    %Would it be better to have it saved in indexes rather than in timestamps? If yes, neet to save this startIndex instead:
    %[~,startIndex] = min(abs(ins_SynOutTTLs-original_Split_Trials{i,1})); %find index of closest value of start TTL in all SynOut timestamps
    %[~,choiceIndex] = min(abs(ins_SynOutTTLs-original_Split_Trials{i,2}(end))); %find index of closest value of choice TTL in all SynOut timestamps
    %[~,endIndex] = min(abs(ins_SynOutTTLs-original_Split_Trials{i,3})); %find index of closest value of end TTL in all SynOut timestamps

    %original_Split_Trials{i,4}=startIndex:1:endIndex; %gets all INDEXES (in syn out) OF THE TRIAL from start to end
    %original_Split_Trials{i,5}=Coordinates(startIndex:endIndex,:); %gets all coordinates from TTL start to TTL end
end



%% Step 3 get ROI and background of maze - Non-Interactive version

%backgroundImg = init_frame;

%% Now have to go throw all the trials and gett the coordinates from each trial (and after that have to separate like the split code  
%YOU STOPPED HERE!!!!
number_total_trials=0;
error_trials=0;

arm1_start_pixel=240;
arm5_start_pixel=1055;
arm3_end_pixel=855;
arm7_end_pixel=185;

h1=figure;
for i=1:number_original_trials
    entries_in_arm=length(original_Split_Trials{i,2});%how many times sensor was activated in a trial
    
    number_total_trials=number_total_trials+1;
    [~,startIndex] = min(abs(ins_SynOutTTLs-original_Split_Trials{i,1})); %find index of closest value of start TTL in all SynOut timestamps
    [~,endIndex] = min(abs(ins_SynOutTTLs-original_Split_Trials{i,3})); %find index of closest value of end TTL in all SynOut timestamps

    if entries_in_arm<=2 %check if matlab <= or =<
        [~,choiceIndex] = min(abs(ins_SynOutTTLs-original_Split_Trials{i,2}(end))); %find index of closest value of choice TTL in all SynOut timestamps
    else
        [~,choiceIndex] = min(abs(ins_SynOutTTLs-original_Split_Trials{i,2}(1))); %find index of closest value of choice TTL in all SynOut timestamps
%talvez mudar isso
    end
    
    
    %[~,choiceIndex] = min(abs(ins_SynOutTTLs-original_Split_Trials{i,2}(1))); %find index of closest value of choice TTL in all SynOut timestamps
       
    startIndex=startIndex+40;%I add 40 frames to wait for door to open/close, otherwise it finds door as an object when subtracting
    backgroundImg = read(Vid,vid_TimeStampsCalciumIndex(startIndex)); %I add 40 frames to wait for door to open/close, otherwise it finds door as an object when subtracting
    maskedBackground = MaskImage(backgroundImg, Borders);
    number_of_frames=length(startIndex:endIndex); %talvez isso ta errado tbm pq tem 40 frames a memps qie original_split{i,4}
    temp_Coordinates=NaN(number_of_frames,2);
    
    frame_counter=0;
    for k=startIndex:endIndex
        frame_counter=frame_counter+1;
        %Vid_baground_index=find(vid_TimeStampsCalciumIndex==startIndex);
        %get all the indexes and coordinates into origina_Split_Trials{i,4} and {i,5} 
        video_index=vid_TimeStampsCalciumIndex(k);
        maskedFrame = MaskImage(read(Vid,video_index), Borders);
        subtracted = SubtractBackground(maskedFrame,maskedBackground,central_mask);
        [temp_Coordinates(frame_counter,1), temp_Coordinates(frame_counter,2)] = GetMouse(subtracted);
        figure(h1);
        subplot(2,1,1);
        imshow(maskedFrame,[]);
        hold on;
        plot(temp_Coordinates(frame_counter,1), temp_Coordinates(frame_counter,2), 'r+', 'LineWidth', 2, 'MarkerSize', 10)
        hold off
        title(['Trial number ',num2str(i),'  Frame number ',num2str(k),' (in inscopix Syn Out)'])
        subplot(2,1,2);
        imshow(subtracted,[]);
        hold on;
        plot(temp_Coordinates(frame_counter,1), temp_Coordinates(frame_counter,2), 'r+', 'LineWidth', 2, 'MarkerSize', 10)
        hold off
        title(k)
        drawnow;
    end
    original_Split_Trials{i,4}=startIndex:1:endIndex;
    original_Split_Trials{i,5}=temp_Coordinates;
    %then get only the start of arm to end of arm
    temp_start_index = find(original_Split_Trials{i,5}(:,1)<arm1_start_pixel | original_Split_Trials{i,5}(:,1)>arm5_start_pixel,1); %finds first frame with animal in it in start arm
    temp_end_index = find(original_Split_Trials{i,5}(temp_start_index:end,2)<arm7_end_pixel |original_Split_Trials{i,5}(temp_start_index:end,2)>arm3_end_pixel,1); %finds frame where animal reached the end of the arm (only in frames after start)
    temp_end_index=temp_end_index+temp_start_index; %because when I'm selecting just temp_start_index:end in the above line than if gives me the position in that vector so I have to add the start position
    
    Split_Trials{number_total_trials,1}=original_Split_Trials{i,4}(temp_start_index); %syn out index of beginning of trial (animal in maze)
    Split_Trials{number_total_trials,2}=choiceIndex;
    Split_Trials{number_total_trials,3}=original_Split_Trials{i,4}(temp_end_index); %syn out index of end of trial (animal reach reward place)
    Split_Trials{number_total_trials,4}=original_Split_Trials{i,4}(temp_start_index:temp_end_index);%maybe should get timestamps instead? 
    Split_Trials{number_total_trials,5}=original_Split_Trials{i,5}(temp_start_index:temp_end_index,:);

    if entries_in_arm>2 & (-1)^(entries_in_arm)==-1 %for trials with choice numbers higher than 1 and odd (3,5,7,...)
        %number_total_trials=number_total_trials+1;
        error_trials=error_trials+1;
        sensor_triggered=length(original_Split_Trials{i,2});
        %current_trial=2; %this might need to change location and become 1 if I put outside of if statement

        for j=3:2:sensor_triggered
            % if j < sensor_triggered
                %got yo start(j) find until reach end, get those coordinates to temp(j)
                %go to choose (j+1) , add 1or 2 seconds, start(j+1)=that
                %start,end(j+1) receives same end and end(j)
                number_total_trials=number_total_trials+1;
                
                animal_pick_up_time=original_Split_Trials{i,2}(j-1);%the TTL for when I picked up the animal is always j-1
                [~,pickupIndex] = min(abs(ins_SynOutTTLs-animal_pick_up_time)); %index in syn out now you have to find this in the temp_coord_indexes
                new_startIndex=pickupIndex+60; % new start trial will be 3 seconds (60 frames) after I picked up the animal (and triggered the sensor)
                temp_new_start=find(original_Split_Trials{i,4}==new_startIndex);
                
                if j==sensor_triggered
                    [~,choiceIndex] = min(abs(ins_SynOutTTLs-original_Split_Trials{i,2}(end))); %find index of closest value of choice TTL in all SynOut timestamps
                else
                    [~,choiceIndex] = min(abs(ins_SynOutTTLs-original_Split_Trials{i,2}(j-2))); %find index of closest value of choice TTL in all SynOut timestamps


                end
                
                
                
                temp_coord_indexes_error_trials=original_Split_Trials{i,4}(temp_new_start:end); %this slices the original indexes (syn out) of all the coordinates of the trial for a temporary vector before I remove moments where animal is not in the maze
                temp_coord_error_trials=original_Split_Trials{i,5}(temp_new_start:end,:); 

                temp_start_index = find(temp_coord_error_trials(:,1)<arm1_start_pixel |temp_coord_error_trials(:,1)>arm5_start_pixel,1);  %finds first frame with animal in it in start arm
                maze_start_index=temp_coord_indexes_error_trials(temp_start_index);        

                temp_end_index = find(temp_coord_error_trials(temp_start_index:end,2)<arm7_end_pixel |temp_coord_error_trials(temp_start_index:end,2)>arm3_end_pixel,1); %finds frame where animal reached the end of the arm (only in frames after start)
                temp_end_index=temp_end_index+temp_start_index; %because when I'm selecting just temp_start_index:end in the above line than if gives me the position in that vector so I have to add the start position
                maze_end_index=temp_coord_indexes_error_trials(temp_end_index);


                maze_trial_index=temp_coord_indexes_error_trials(temp_start_index:temp_end_index);%maybe should get timestamps instead? 
                maze_trial_coord=temp_coord_error_trials(temp_start_index:temp_end_index,:);
           
                % %temp_coord_indexes_error_trials=original_Split_Trials{i,4}(new_startIndex:endIndex,:);%syn out indexes of all the coordinates between new start and end
                % %temp_coord_error_trials=original_Split_Trials{i,5}(new_startIndex:endIndex,:);%coordinates of new start until end
                % 
                % temp_start_index = find(temp_coord_error_trials(:,1)<arm1_start_pixel |temp_coord_error_trials(:,1)>arm5_start_pixel,1);  %finds first frame with animal in it in start arm
                % temp_end_index = find(temp_coord_error_trials(temp_start_index:end,2)<arm7_end_pixel |temp_coord_error_trials(temp_start_index:end,2)>arm3_end_pixel,1); %finds frame where animal reached the end of the arm (only in frames after start)
                % temp_end_index=temp_end_index+temp_start_index; %because when I'm selecting just temp_start_index:end in the above line than if gives me the position in that vector so I have to add the start position
                % 
                % maze_start_index=temp_coord_indexes_error_trials(temp_start_index);%find in the tem matrix what is the syn out index (and coordinate) of the start frame
                % maze_choice_index=choiceIndex;
                % maze_end_index=temp_coord_indexes_error_trials(temp_end_index);%find in the tem matrix what is the syn out index (and coordinate) of the start frame
                % maze_trial_index=temp_coord_indexes_error_trials(temp_start_index:temp_end_index);%maybe should get timestamps instead? 
                % maze_trial_coord=temp_coord_error_trials(temp_start_index:temp_end_index,:);
                % 
                Split_Trials{number_total_trials,1}=maze_start_index; %syn out index of beginning of trial (animal in maze)
                Split_Trials{number_total_trials,2}=choiceIndex;
                Split_Trials{number_total_trials,3}=maze_end_index; %syn out index of end of trial (animal reach reward place)
                Split_Trials{number_total_trials,4}=maze_trial_index; 
                Split_Trials{number_total_trials,5}=maze_trial_coord;
                
                %temp_Split_Trials{number_total_trials,5}(:,1)=smoothX;%leave this if you smooth before saving
                %temp_Split_Trials{number_total_trials,5}(:,2)=smoothY;%leave this if you smooth before saving

                %current_trial=current_trial+1;
        
        
            % elseif j==sensor_triggered
            %     %go to start(j),find until end(j), get coord until reward
            %     number_total_trials=number_total_trials+1;
            % 
            %     animal_pick_up_time=original_Split_Trials{i,2}(j-1);
            %     [~,pickupIndex] = min(abs(ins_SynOutTTLs-animal_pick_up_time)); %index in syn out now you have to find this in the temp_coord_indexes
            %     new_startIndex=pickupIndex+60; % new start trial will be 3 seconds (60 frames) after I picked up the animal (and triggered the sensor)
            % 
            %     [~,choiceIndex] = min(abs(ins_SynOutTTLs-original_Split_Trials{i,2}(j))); %find index of closest value of choice TTL in all SynOut timestamps
            % 
            %     temp_coord_indexes_error_trials=new_startIndex:endIndex; %indnex IN THE TEMP VECTOR, not in syn out
            %     temp_coord_error_trials=Coordinates(new_startIndex:endIndex,:);%indnex IN THE TEMP VECTOR, not in syn out
            % 
            %     temp_start_index = find(temp_coord_error_trials(:,1)<215 |temp_coord_error_trials(:,1)>1060,1); %finds first frame with animal in it in start arm
            %     temp_end_index = find(temp_coord_error_trials(temp_start_index:end,2)<175 |temp_coord_error_trials(temp_start_index:end,2)>855,1); %finds frame where animal reached the end of the arm (only in frames after start)
            %     temp_end_index=temp_end_index+temp_start_index; %because when I'm selecting just temp_start_index:end in the above line than if gives me the position in that vector so I have to add the start position
            % 
            %     maze_start_index=temp_coord_indexes_error_trials(temp_start_index);%find in the tem matrix what is the syn out index (and coordinate) of the start frame
            %     maze_choice_index=choiceIndex;
            %     maze_end_index=temp_coord_indexes_error_trials(temp_end_index);%find in the tem matrix what is the syn out index (and coordinate) of the start frame
            %     maze_trial_index=temp_coord_indexes_error_trials(temp_start_index:temp_end_index);%maybe should get timestamps instead? 
            %     maze_trial_coord=Coordinates(maze_start_index:maze_end_index,:);
            % 
            %     %lin_interpolX=fillmissing(maze_trial_coord(1:length(maze_trial_coord),1),'linear',20);
            %     %lin_interpolY=fillmissing(maze_trial_coord(1:length(maze_trial_coord),2),'linear',20);
            %     %smoothX=smoothdata(lin_interpolX,'gaussian',20);
            %     %smoothY=smoothdata(lin_interpolY,'gaussian',20);
            % 
            % 
            % 
            %     Split_Trials{number_total_trials,1}=maze_start_index; %syn out index of beginning of trial (animal in maze)
            %     Split_Trials{number_total_trials,2}=choiceIndex;
            %     Split_Trials{number_total_trials,3}=maze_end_index; %syn out index of end of trial (animal reach reward place)
            %     Split_Trials{number_total_trials,4}=maze_trial_index; 
            %     Split_Trials{number_total_trials,5}=maze_trial_coord;
            % 
            %     %temp_Split_Trials{number_total_trials,5}(:,1)=smoothX;%leave this if you smooth before saving
            %     %temp_Split_Trials{number_total_trials,5}(:,2)=smoothY;%leave this if you smooth before saving
            % 
            %     current_trial=current_trial+1;
            % end
        end






    
    end



    
end



%% now complete NaNs, smooth ans save smoothX,smoothY,SpeedOver1cm and indexes
%First do everything in each trial and than combine all trials in one vector
number_of_trials=length(Split_Trials);
%all_trials_coord=[];
%all_trials_index=[];
%first get rid of big jumps in the tracking by replacing whenever there's a
%big jump by the same last value -TRICKY, don't know if I should do that
smoothed_SplitTrials=cell(number_of_trials,2);

smoothX=[];
smoothY=[];
SpeedOver1cm=[];
indexes=[];
for i=1:number_of_trials
    temp_coord=Split_Trials{i,5};
    temp_indexes=Split_Trials{i,4};
    for j=2:1:length(temp_coord)
        diffX=temp_coord(j-1,1)-temp_coord(j,1);
        diffY=temp_coord(j-1,2)-temp_coord(j,2);
        if abs(diffX) >200 || abs(diffY)>200 %this value was based on a few recordings, so might need to change this! 
            temp_coord(j,1)=temp_coord(j-1,1);
            temp_coord(j,2)=temp_coord(j-1,2);
        end
    end

    lin_interpolX=fillmissing(temp_coord(1:length(temp_coord),1),'linear',20);
    lin_interpolY=fillmissing(temp_coord(1:length(temp_coord),2),'linear',20);
    temp_smoothX=smoothdata(lin_interpolX,'gaussian',20);
    temp_smoothY=smoothdata(lin_interpolY,'gaussian',20);
    Xcm = temp_smoothX/10; %using 10 because each ~10 pix is 1 cm (but should turn to cm now or after euclidean dist?
    Ycm = temp_smoothY/10;
    CoordCM = [Xcm,Ycm];

    %figure;%imshow(read(Vid,1),[]);
    %hold on;plot(temp_smoothX,temp_smoothY)

    EucDist = zeros(length(CoordCM),1);
    for k = 1:length(CoordCM)-1
        EucDist(k)=norm(CoordCM(k+1,:)-CoordCM(k,:));
    end
    TotalTravel = sum(EucDist,'omitnan'); %in cm
    InstSpeed = EucDist/0.050;%0.050 because now I am using only the frames with SynOut
    temp_SpeedOver1cm= InstSpeed>=1; %maybe downsample or smooth it later

 
    smoothed_SplitTrials{i,1}=temp_smoothX;
    smoothed_SplitTrials{i,2}=temp_smoothY;
    
    smoothX=cat(1,smoothX,temp_smoothX);
    smoothY=cat(1,smoothY,temp_smoothY);
    SpeedOver1cm=cat(1,SpeedOver1cm,temp_SpeedOver1cm);
    indexes=cat(2,indexes,temp_indexes);



end







