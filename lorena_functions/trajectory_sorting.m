function [behaviour_summary,headers] = trajectory_sorting(general_folder,animalID,session,correct_choice)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
animal_session=append(animalID,'/',session);
session_folder = append(general_folder,'/',animal_session); 
cd(session_folder)
load('trajectories.mat','Split_Trials');
%use values I used when cutting the videos to say what was the beginning
%and end of the maze
arm1_start_pixel=240; %in X
arm5_start_pixel=1055;%in X
arm3_end_pixel=855; %in Y
arm7_end_pixel=185; %in Y

headers={animal_session,"Trial indexes","Raw coordinates","Start arm","End arm","Turn","Correct/Incorrect","Smoothed allocentric coordinate","Allocentric coordinates in cm","Speed above 1cm/s"};
%% now complete NaNs, smooth ans save smoothX,smoothY,SpeedOver1cm and indexes
%First do everything in each trial and than combine all trials in one vector
number_of_trials=length(Split_Trials);
smoothed_SplitTrials=cell(number_of_trials,2);
behaviour_summary=cell(number_of_trials,length(headers));
%find error trials and skip them in the loop

for trial=1:number_of_trials
    if isempty(Split_Trials{trial,5})
        continue
    elseif ~isempty(Split_Trials{trial,5})
        %run code
        temp_coord=Split_Trials{trial,5};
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
        smoothed_SplitTrials{trial,1}=temp_smoothX;
        smoothed_SplitTrials{trial,2}=temp_smoothY;
    
        temp_indexes=Split_Trials{trial,4};
        start_arm_Xpixel=Split_Trials{trial,5}(1,1);
        end_arm_Y=Split_Trials{trial,5}(end,2);
        %add here an if to find if it was left/right and correct/incorrect
        if start_arm_Xpixel<300 %i am giving some wiggling room for the start/end arms
            temp_start_arm=1;
            if end_arm_Y >750
                temp_end_arm=3;
                temp_turn="right";
            elseif end_arm_Y < 250
                temp_end_arm=7;
                temp_turn="left";
            end
        elseif start_arm_Xpixel>850
            temp_start_arm=5;
            if end_arm_Y >750
                temp_end_arm=3;
                temp_turn="left";
            elseif end_arm_Y < 250
                temp_end_arm=7;
                temp_turn="right";
            end
        end
    
    
        if contains(session,"Plac")
            %then get the final arm and compare to the input of this function
            if temp_end_arm==correct_choice
                temp_corrIncorr="Correct";
            else
                temp_corrIncorr="Incorrect/Error";
            end
        elseif contains(session,"Resp")
            if matches(correct_choice,temp_turn)
                temp_corrIncorr="Correct";
            else
                temp_corrIncorr="Incorrect/Error";
            end
            %then get the turn and compare to the input of this function
        
        end
        
        %now smooth the coordinates and fix missing values
        temp_coord=Split_Trials{trial,5};
        for j=2:1:length(temp_coord)
            diffX=temp_coord(j-1,1)-temp_coord(j,1);
            diffY=temp_coord(j-1,2)-temp_coord(j,2);
            if abs(diffX) >200 || abs(diffY)>200 %this value was based on a few recordings, so might need to change this! 
                temp_coord(j,1)=temp_coord(j-1,1);
                temp_coord(j,2)=temp_coord(j-1,2);
            end
        end
        
        lin_interpolX=fillmissing(temp_coord(1:length(temp_coord),1),'linear');
        lin_interpolY=fillmissing(temp_coord(1:length(temp_coord),2),'linear');
        temp_smoothX=smoothdata(lin_interpolX,'gaussian',20);
        temp_smoothY=smoothdata(lin_interpolY,'gaussian',20);
        Xcm = temp_smoothX/10; %using 10 because each ~10 pix is 1 cm (but should turn to cm now or after euclidean dist?
        Ycm = temp_smoothY/10;
        CoordCM = [Xcm,Ycm];
    
        EucDist = zeros(length(CoordCM),1);
        for k = 1:length(CoordCM)-1
            EucDist(k)=norm(CoordCM(k+1,:)-CoordCM(k,:));
        end
        %TotalTravel = sum(EucDist,'omitnan'); %in cm
        InstSpeed = EucDist/0.050;%0.050 because now I am using only the frames with SynOut
        temp_SpeedOver1cm= InstSpeed>=1; %maybe downsample or smooth it later

        
        behaviour_summary{trial,1}=animal_session;%animal and session
        behaviour_summary{trial,2}=temp_indexes;%indexes
        behaviour_summary{trial,3}=Split_Trials{trial,5};%raw x and ys
        behaviour_summary{trial,4}=temp_start_arm;%start arm
        behaviour_summary{trial,5}=temp_end_arm;%end arm
        behaviour_summary{trial,6}=temp_turn;%lef/right
        behaviour_summary{trial,7}=temp_corrIncorr;%correct or incorrect
        behaviour_summary{trial,8}(:,1)=temp_smoothX;%smoother allocentric coordinates in pixels
        behaviour_summary{trial,8}(:,2)=temp_smoothY;%smoother allocentric coordinates in pixels
        behaviour_summary{trial,9}=CoordCM;
        behaviour_summary{trial,10}=temp_SpeedOver1cm;
        

    end


end

%% This could've been in the previous loop but I am a lazy person
smoothed_SplitTrials=cell(number_of_trials,2);

for i=1:number_of_trials
    temp_coord=Split_Trials{i,5};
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

    EucDist = zeros(length(CoordCM),1);
    for k = 1:length(CoordCM)-1
        EucDist(k)=norm(CoordCM(k+1,:)-CoordCM(k,:));
    end
    %TotalTravel = sum(EucDist,'omitnan'); %in cm
    InstSpeed = EucDist/0.050;%0.050 because now I am using only the frames with SynOut
    temp_SpeedOver1cm= InstSpeed>=1; %maybe downsample or smooth it later


    smoothed_SplitTrials{i,1}=temp_smoothX;
    smoothed_SplitTrials{i,2}=temp_smoothY;
end


end