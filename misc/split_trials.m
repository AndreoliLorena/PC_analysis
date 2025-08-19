function [Split_Trials,indexes,smoothX,smoothY,SpeedOver1cm] = split_trials(Coordinates,ins_start_TTLs,ins_choice_TTLs,ins_end_TTLs,ins_SynOutTTLs)
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here
%%
number_original_trials=length(ins_start_TTLs); %number of trials that start with TTL )aka correct trials)
number_total_trials=0;

Split_Trials = cell(number_original_trials,5);
original_Split_Trials = cell(number_original_trials,3);
for i=1:number_original_trials
    [k]=find(ins_choice_TTLs>ins_start_TTLs(i) & ins_choice_TTLs<ins_end_TTLs(i));
    original_Split_Trials{i,1}=ins_start_TTLs(i);%first column gets start value
    original_Split_Trials{i,2}=ins_choice_TTLs(k);%second column gets all choice values between start and end
    original_Split_Trials{i,3}=ins_end_TTLs(i);%last column gets end value
end

%% find Syn Out indexes that are closer to

%% now get split the trials with errors and get coordinates from all trials
error_trials=0;
for i = 1:number_original_trials
    entries_in_arm=length(original_Split_Trials{i,2});%how many times sensor was activated in a trial
    if entries_in_arm==1 || entries_in_arm==2 %trials with 1 or 2 entries there was no mistake
        number_total_trials=number_total_trials+1;
        %get coord from start until end of arm
        [~,startIndex] = min(abs(ins_SynOutTTLs-original_Split_Trials{i,1})); %find index of closest value of start TTL in all SynOut timestamps
        [~,choiceIndex] = min(abs(ins_SynOutTTLs-original_Split_Trials{i,2}(end))); %find index of closest value of choice TTL in all SynOut timestamps
        [~,endIndex] = min(abs(ins_SynOutTTLs-original_Split_Trials{i,3})); %find index of closest value of end TTL in all SynOut timestamps
        
        original_Split_Trials{i,4}=startIndex:1:endIndex; %gets all INDEXES OF THE TRIAL from start to end
        original_Split_Trials{i,5}=Coordinates(startIndex:endIndex,:); %gets all coordinates from TTL start to TTL end
        
        %but I want it just from mouse is first in maze until mouse reaches end of arm so have to do this:
        %first let's find starting point (which is either x < 215 or x>1060
        temp_start_index = find(original_Split_Trials{i,5}(:,1)<215 |original_Split_Trials{i,5}(:,1)>1060,1); %finds first frame with animal in it in start arm
        temp_end_index = find(original_Split_Trials{i,5}(temp_start_index:end,2)<175 |original_Split_Trials{i,5}(temp_start_index:end,2)>855,1); %finds frame where animal reached the end of the arm (only in frames after start)
        temp_end_index=temp_end_index+temp_start_index; %because when I'm selecting just temp_start_index:end in the above line than if gives me the position in that vector so I have to add the start position
        
        maze_start_index=original_Split_Trials{i,4}(temp_start_index);%find in the index matrix what is the syn out index (and coordinate) of the start frame
        maze_end_index=original_Split_Trials{i,4}(temp_end_index);%find in the tem matrix what is the syn out index (and coordinate) of the start frame
        maze_trial_index=original_Split_Trials{i,4}(temp_start_index:temp_end_index);%maybe should get timestamps instead? 
        maze_trial_coord=Coordinates(maze_start_index:maze_end_index,:);
        
        %lin_interpolX=fillmissing(maze_trial_coord(1:length(maze_trial_coord),1),'linear',20);
        %lin_interpolY=fillmissing(maze_trial_coord(1:length(maze_trial_coord),2),'linear',20);
        %smoothX=smoothdata(lin_interpolX,'gaussian',20);
        %smoothY=smoothdata(lin_interpolY,'gaussian',20);



        Split_Trials{number_total_trials,1}=maze_start_index; %syn out index of beginning of trial (animal in maze)
        Split_Trials{number_total_trials,2}=choiceIndex;
        Split_Trials{number_total_trials,3}=maze_end_index; %syn out index of end of trial (animal reach reward place)
        Split_Trials{number_total_trials,4}=maze_trial_index; 
        Split_Trials{number_total_trials,5}=maze_trial_coord;
        
        %temp_Split_Trials{number_total_trials,5}(:,1)=smoothX;%leave this if you smooth before saving
        %temp_Split_Trials{number_total_trials,5}(:,2)=smoothY;%leave this if you smooth before saving

        
    elseif entries_in_arm>2 & (-1)^(entries_in_arm)==-1 %for trials with choice numbers higher than 1 and odd (3,5,7,...)
        number_total_trials=number_total_trials+1;
        error_trials=error_trials+1;
        
        sensor_triggered=length(original_Split_Trials{i,2});
        %errors = (length(original_Split_Trials{i,2})-1)/2; %number of wrong trials
        %number_trials=number_errors+1;
        current_trial=1;
        
        [~,startIndex] = min(abs(ins_SynOutTTLs-original_Split_Trials{i,1})); %find index of closest value of start TTL in all SynOut timestamps
        [~,choiceIndex] = min(abs(ins_SynOutTTLs-original_Split_Trials{i,2}(1))); %find index of closest value of choice TTL in all SynOut timestamps
        [~,endIndex] = min(abs(ins_SynOutTTLs-original_Split_Trials{i,3})); %find index of closest value of end TTL in all SynOut timestamps
        
        
        temp_coord_indexes=startIndex:1:endIndex; %gets all INDEXES OF THE TRIAL from start to end
        temp_coord=Coordinates(startIndex:endIndex,:); %gets all coordinates from TTL start to TTL end
        
        temp_start_index = find(temp_coord(:,1)<215 |temp_coord(:,1)>1060,1); %finds first frame with animal in it in start arm
        temp_end_index = find(temp_coord(temp_start_index:end,2)<175 |temp_coord(temp_start_index:end,2)>855,1); %finds frame where animal reached the end of the arm (only in frames after start)
        temp_end_index=temp_end_index+temp_start_index; %because when I'm selecting just temp_start_index:end in the above line than if gives me the position in that vector so I have to add the start position
                
        maze_start_index=temp_coord_indexes(temp_start_index);%find in the tem matrix what is the syn out index (and coordinate) of the start frame
        maze_choice_index=choiceIndex;
        maze_end_index=temp_coord_indexes(temp_end_index);%find in the tem matrix what is the syn out index (and coordinate) of the start frame
        maze_trial_index=temp_coord_indexes(temp_start_index:temp_end_index);%maybe should get timestamps instead? 
        maze_trial_coord=Coordinates(maze_start_index:maze_end_index,:);
        
        %lin_interpolX=fillmissing(maze_trial_coord(1:length(maze_trial_coord),1),'linear',20);
        %lin_interpolY=fillmissing(maze_trial_coord(1:length(maze_trial_coord),2),'linear',20);
        %smoothX=smoothdata(lin_interpolX,'gaussian',20);
        %smoothY=smoothdata(lin_interpolY,'gaussian',20);

        Split_Trials{number_total_trials,1}=maze_start_index; %syn out index of beginning of trial (animal in maze)
        Split_Trials{number_total_trials,2}=choiceIndex;
        Split_Trials{number_total_trials,3}=maze_end_index; %syn out index of end of trial (animal reach reward place)
        Split_Trials{number_total_trials,4}=maze_trial_index; 
        Split_Trials{number_total_trials,5}=maze_trial_coord;
        
        %temp_Split_Trials{number_total_trials,5}(:,1)=smoothX;%leave this if you smooth before saving
        %temp_Split_Trials{number_total_trials,5}(:,2)=smoothY;%leave this if you smooth before saving
    
        %figure;imshow(read(Vid,1),[]);hold on;plot(temp_Split_Trials{number_total_trials,5}(:,1),temp_Split_Trials{number_total_trials,5}(:,2),'r')

        current_trial=current_trial+1;
        
        %new_start_time=original_Split_Trials{i,2}(2)+3; %take time I picked up animal in maze and add 3 seconds to find new start time for next trial
        
        
        for j=3:2:sensor_triggered
            if j < sensor_triggered
                %got yo start(j) find until reach end, get those coordinates to temp(j)
                %go to choose (j+1) , add 1or 2 seconds, start(j+1)=that
                %start,end(j+1) receives same end and end(j)
                number_total_trials=number_total_trials+1;
                
                animal_pick_up_time=original_Split_Trials{i,2}(j-1);
                [~,pickupIndex] = min(abs(ins_SynOutTTLs-animal_pick_up_time)); %index in syn out now you have to find this in the temp_coord_indexes
                new_startIndex=pickupIndex+60; % new start trial will be 3 seconds (60 frames) after I picked up the animal (and triggered the sensor)
                
                [~,choiceIndex] = min(abs(ins_SynOutTTLs-original_Split_Trials{i,2}(j-2))); %find index of closest value of choice TTL in all SynOut timestamps (PREVIOUSLY I MADE A MISTAKE AND INSTEAD OF J-2 IT WAS JUST J, HAVE TO THINK ABOUT THAT)
        
                temp_coord_indexes=new_startIndex:endIndex;
                temp_coord=Coordinates(new_startIndex:endIndex,:);
        
                temp_start_index = find(temp_coord(:,1)<215 |temp_coord(:,1)>1060,1); %finds first frame with animal in it in start arm
                temp_end_index = find(temp_coord(temp_start_index:end,2)<175 |temp_coord(temp_start_index:end,2)>855,1); %finds frame where animal reached the end of the arm (only in frames after start)
                temp_end_index=temp_end_index+temp_start_index; %because when I'm selecting just temp_start_index:end in the above line than if gives me the position in that vector so I have to add the start position
        
                maze_start_index=temp_coord_indexes(temp_start_index);%find in the tem matrix what is the syn out index (and coordinate) of the start frame
                maze_choice_index=choiceIndex;
                maze_end_index=temp_coord_indexes(temp_end_index);%find in the tem matrix what is the syn out index (and coordinate) of the start frame
                maze_trial_index=temp_coord_indexes(temp_start_index:temp_end_index);%maybe should get timestamps instead? 
                maze_trial_coord=Coordinates(maze_start_index:maze_end_index,:);
        
                %lin_interpolX=fillmissing(maze_trial_coord(1:length(maze_trial_coord),1),'linear',20);
                %lin_interpolY=fillmissing(maze_trial_coord(1:length(maze_trial_coord),2),'linear',20);
                %smoothX=smoothdata(lin_interpolX,'gaussian',20);
                %smoothY=smoothdata(lin_interpolY,'gaussian',20);
        
        
        
                Split_Trials{number_total_trials,1}=maze_start_index; %syn out index of beginning of trial (animal in maze)
                Split_Trials{number_total_trials,2}=choiceIndex;
                Split_Trials{number_total_trials,3}=maze_end_index; %syn out index of end of trial (animal reach reward place)
                Split_Trials{number_total_trials,4}=maze_trial_index; 
                Split_Trials{number_total_trials,5}=maze_trial_coord;
                
                %temp_Split_Trials{number_total_trials,5}(:,1)=smoothX;%leave this if you smooth before saving
                %temp_Split_Trials{number_total_trials,5}(:,2)=smoothY;%leave this if you smooth before saving

                current_trial=current_trial+1;
        
        
            elseif j==sensor_triggered
                %go to start(j),find until end(j), get coord until reward
                number_total_trials=number_total_trials+1;
                
                animal_pick_up_time=original_Split_Trials{i,2}(j-1);
                [~,pickupIndex] = min(abs(ins_SynOutTTLs-animal_pick_up_time)); %index in syn out now you have to find this in the temp_coord_indexes
                new_startIndex=pickupIndex+60; % new start trial will be 3 seconds (60 frames) after I picked up the animal (and triggered the sensor)
                
                [~,choiceIndex] = min(abs(ins_SynOutTTLs-original_Split_Trials{i,2}(j))); %find index of closest value of choice TTL in all SynOut timestamps
        
                temp_coord_indexes=new_startIndex:endIndex;
                temp_coord=Coordinates(new_startIndex:endIndex,:);
        
                temp_start_index = find(temp_coord(:,1)<215 |temp_coord(:,1)>1060,1); %finds first frame with animal in it in start arm
                temp_end_index = find(temp_coord(temp_start_index:end,2)<175 |temp_coord(temp_start_index:end,2)>855,1); %finds frame where animal reached the end of the arm (only in frames after start)
                temp_end_index=temp_end_index+temp_start_index; %because when I'm selecting just temp_start_index:end in the above line than if gives me the position in that vector so I have to add the start position
        
                maze_start_index=temp_coord_indexes(temp_start_index);%find in the tem matrix what is the syn out index (and coordinate) of the start frame
                maze_choice_index=choiceIndex;
                maze_end_index=temp_coord_indexes(temp_end_index);%find in the tem matrix what is the syn out index (and coordinate) of the start frame
                maze_trial_index=temp_coord_indexes(temp_start_index:temp_end_index);%maybe should get timestamps instead? 
                maze_trial_coord=Coordinates(maze_start_index:maze_end_index,:);
        
                %lin_interpolX=fillmissing(maze_trial_coord(1:length(maze_trial_coord),1),'linear',20);
                %lin_interpolY=fillmissing(maze_trial_coord(1:length(maze_trial_coord),2),'linear',20);
                %smoothX=smoothdata(lin_interpolX,'gaussian',20);
                %smoothY=smoothdata(lin_interpolY,'gaussian',20);
        
        
        
                Split_Trials{number_total_trials,1}=maze_start_index; %syn out index of beginning of trial (animal in maze)
                Split_Trials{number_total_trials,2}=choiceIndex;
                Split_Trials{number_total_trials,3}=maze_end_index; %syn out index of end of trial (animal reach reward place)
                Split_Trials{number_total_trials,4}=maze_trial_index; 
                Split_Trials{number_total_trials,5}=maze_trial_coord;
                
                %temp_Split_Trials{number_total_trials,5}(:,1)=smoothX;%leave this if you smooth before saving
                %temp_Split_Trials{number_total_trials,5}(:,2)=smoothY;%leave this if you smooth before saving
        
                current_trial=current_trial+1;
            end
        end    
    else
        %flag that there's a problem in X trial
        %fprintf('something is wrong')

    end


end

%% First do everything in each trial and than combine all trials in one vector
number_of_trials=length(Split_Trials);
%all_trials_coord=[];
%all_trials_index=[];
smoothX=[];
smoothY=[];
SpeedOver1cm=[];
indexes=[];
for i=1:number_of_trials
    temp_coord=Split_Trials{i,5};
    temp_indexes=Split_Trials{i,4};

    lin_interpolX=fillmissing(temp_coord(1:length(temp_coord),1),'linear',20);
    lin_interpolY=fillmissing(temp_coord(1:length(temp_coord),2),'linear',20);
    temp_smoothX=smoothdata(lin_interpolX,'gaussian',20);
    temp_smoothY=smoothdata(lin_interpolY,'gaussian',20);
    Xcm = temp_smoothX/10; %using 10 because each ~10 pix is 1 cm (but should turn to cm now or after euclidean dist?
    Ycm = temp_smoothY/10;
    CoordCM = [Xcm,Ycm];
    
    figure;imshow(read(Vid,1),[]);
    hold on;plot(temp_smoothX,temp_smoothY)
     
    EucDist = zeros(length(CoordCM),1);
    for j = 1:length(CoordCM)-1
        EucDist(j)=norm(CoordCM(j+1,:)-CoordCM(j,:));
    end
    TotalTravel = sum(EucDist,'omitnan'); %in cm
    InstSpeed = EucDist/0.050;%0.050 because now I am using only the frames with SynOut
    temp_SpeedOver1cm= InstSpeed>=1; %maybe downsample or smooth it later

    smoothX=cat(1,smoothX,temp_smoothX);
    smoothY=cat(1,smoothY,temp_smoothY);
    SpeedOver1cm=cat(1,SpeedOver1cm,temp_SpeedOver1cm);
    indexes=cat(2,indexes,temp_indexes);



end

end