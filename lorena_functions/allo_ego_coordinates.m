function [behaviour_summary2,indexes,allo_smoothXY,ego_smoothXY,speedOver1cm] = allo_ego_coordinates(behaviour_summary,headers)
%Function calculates egocentric coordinates for all trials for later PC calculation
%   This function takes behaviour_summary which contains information about
%   animals coordinates and type of training, and returns a allocentric and
%   egocentric (tide to the trajectory, normalising for arm 1 in all trials) 
%   coordinates for later PC calculation. indexes has to be a line vector, 
%   smoothXY has to be two column vector concatenated and speedOver1cm a column vector
%%
%go over behaviour summary, check if it is Place or Response training, then
%save both allocentric and egocentric coordinates
number_of_trials=height(behaviour_summary);

%get an average starting coordinate for arm 1 (I'll normalise all coordinates to arm 1 in the rest of the code
%I should use headers to find eache variable!!! 
%logical_indices = cellfun(@(x) x == 1, behaviour_summary(:,4));

temp_logical_indices=behaviour_summary(:,4);
idx = cellfun('isempty', temp_logical_indices); 
temp_logical_indices(idx) = {NaN}; % Note the use of {} to assign into a cell
temp_logical_indices= cell2mat(temp_logical_indices);

logical_indices = temp_logical_indices == 1;
arm1_idx = find(logical_indices);
%there's a smarter way of doing this but brain cannot function
firstValues=[];
for i = 1:number_of_trials
    if behaviour_summary{i,4} == 1
        firstValues=[firstValues,behaviour_summary{i,8}(1,1)];
    end
end

average1start = mean(firstValues,"omitnan");
correct_trial_conter=1;
headers{1,11}="Egocentric coordinates";


if contains(behaviour_summary{1, 1} ,"Plac") 
    %do stuff for place
    for trial=1:number_of_trials
        if isempty(behaviour_summary{trial,7})
            continue
        elseif ~isempty(behaviour_summary{trial,7})
            
            if behaviour_summary{trial,7} == "Correct" 
                if behaviour_summary{trial,4} == 1
                    %keep as it is and save name coordinates
                    behaviour_summary{trial,11}=behaviour_summary{trial,8};
                elseif behaviour_summary{trial,4} ==5
                    %make coordinate transformation to normalise to start arm 1
                    temp_x=average1start;
                    for i = 2:length(behaviour_summary{trial,8})
                        diffX=behaviour_summary{trial,8}(i,1)-behaviour_summary{trial,8}(i-1,1);
                        newX=temp_x(end)-diffX;
                        temp_x = [temp_x;newX];
                    end
                    behaviour_summary{trial,11}(:,1)=temp_x;
                    behaviour_summary{trial,11}(:,2)=behaviour_summary{trial,8}(:,2); %because for place I don't need to mirror Y axis
                    
                end
            elseif behaviour_summary{trial,7} == "Inorrect" 
                continue
            end
        
        end
    end


elseif contains(behaviour_summary{1, 1} ,"Resp")
    %do stuff for resp
    for trial=1:number_of_trials
        if isempty(behaviour_summary{trial,7})
            continue
        elseif ~isempty(behaviour_summary{trial,7})

            if behaviour_summary{trial,7} == "Correct" 
                if behaviour_summary{trial,4} == 1
                    %keep as it is and save name coordinates
                    behaviour_summary{trial,11}=behaviour_summary{trial,8};
                elseif behaviour_summary{trial,4} ==5
                    %make coordinate transformation to normalise to start arm 1
                    temp_x=average1start;
                    temp_y=behaviour_summary{1, 8}(trial,2);
                    for i = 2:length(behaviour_summary{trial,8})
                        diffX=behaviour_summary{trial,8}(i,1)-behaviour_summary{trial,8}(i-1,1);
                        newX=temp_x(end)-diffX;
                        temp_x = [temp_x;newX];
    
                        diffY=behaviour_summary{trial,8}(i,2)-behaviour_summary{trial,8}(i-1,2);
                        newY=temp_y(end)-diffY;
                        temp_y = [temp_y;newY];
                        %I could just use diff and then wouldn't need a loop, I know I know
                    end
                    behaviour_summary{trial,11}(:,1)=temp_x;
                    behaviour_summary{trial,11}(:,2)=temp_y;
                    %behaviour_summary{trial,8}(:,2)=behaviour_summary{trial,3}(:,2);
                    
                end
            elseif behaviour_summary{trial,7} == "Inorrect" 
                continue
            end
        end
    end
end
behaviour_summary2=behaviour_summary;
%% Ok, now get all the correct trajectories and make a big vector with all of them (smoothXY)
%indexes has to be a line vector, smoothXY has to be two column vector concatenated and speedOver1cm a column vector
indexes=[];
allo_smoothXY=[];
ego_smoothXY=[];
speedOver1cm=[];

for trial=1:number_of_trials
    if strcmp(behaviour_summary{trial,7},"Correct")
        indexes=[indexes,behaviour_summary{trial,2}];
        allo_smoothXY=[allo_smoothXY;behaviour_summary{trial,8}];
        ego_smoothXY=[ego_smoothXY;behaviour_summary{trial,11}];
        speedOver1cm=[speedOver1cm;behaviour_summary{trial,10}];
        
    end

end




end